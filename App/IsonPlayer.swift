import AVFoundation
import MediaPlayer
import UIKit

@MainActor
final class IsonPlayer: ObservableObject {
    @Published private(set) var note: Note?
    @Published private(set) var base: Int
    @Published var problem: String?

    private let engine = AVAudioEngine()
    private var library: LoopLibrary?
    private var voice: AVAudioPlayerNode?
    private var last = Note.all[6]
    private var resumeAfterInterruption = false
    private let fade = 0.18

    init() {
        let saved = UserDefaults.standard.integer(forKey: "base")
        base = Base.range.contains(saved) ? saved : 0
        do { library = try LoopLibrary() } catch { problem = "Λείπουν οι ήχοι της εφαρμογής." }
        observeSystem()
        addLockScreenControls()
    }

    func play(_ wanted: Note) {
        if wanted == note, voice?.isPlaying == true { return }
        start(wanted)
    }

    func setBase(_ step: Int) {
        guard step != base else { return }
        base = step
        UserDefaults.standard.set(step, forKey: "base")
        if let note { start(note) }
    }

    func stop() {
        resumeAfterInterruption = false
        fadeOut(voice)
        voice = nil
        note = nil
        UIApplication.shared.isIdleTimerDisabled = false
        updateLockScreen()
    }

    private func start(_ wanted: Note) {
        guard let library else { return }
        do {
            let buffer = try library.loop(clipName(wanted, base))
            // .playback: sounds with the silent switch on and with the screen locked
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: buffer.format)
            if !engine.isRunning { try engine.start() }
            node.volume = 0
            node.scheduleBuffer(buffer, at: nil, options: .loops)
            node.play()
            fadeOut(voice)
            ramp(node, to: 1)
            voice = node
            note = wanted
            last = wanted
            problem = nil
            UIApplication.shared.isIdleTimerDisabled = true
            updateLockScreen()
        } catch {
            stop()
            problem = "Δεν έπαιξε ο ήχος. Ξαναπάτησε τον φθόγγο."
        }
    }

    private func ramp(_ node: AVAudioPlayerNode, to target: Float, then finish: (() -> Void)? = nil) {
        let from = node.volume, steps = 18
        Task { @MainActor in
            for step in 1...steps {
                try? await Task.sleep(nanoseconds: UInt64(fade / Double(steps) * 1_000_000_000))
                if target > 0, voice !== node { return }        // replaced meanwhile: its own fade-out is running
                node.volume = from + (target - from) * Float(step) / Float(steps)
            }
            finish?()
        }
    }

    private func fadeOut(_ node: AVAudioPlayerNode?) {
        guard let node else { return }
        ramp(node, to: 0) { [weak self] in
            node.stop()
            self?.engine.detach(node)
            if self?.voice == nil { self?.engine.pause() }
        }
    }

    // MARK: Calls, headphones, lock screen

    private func observeSystem() {
        let center = NotificationCenter.default
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] message in
            let type = (message.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt).flatMap(AVAudioSession.InterruptionType.init)
            let options = AVAudioSession.InterruptionOptions(rawValue: message.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            MainActor.assumeIsolatedCompat { self?.interruption(type, resume: options.contains(.shouldResume)) }
        }
        center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] message in
            let reason = (message.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt).flatMap(AVAudioSession.RouteChangeReason.init)
            // headphones or speaker unplugged: do not suddenly sound from the phone
            if reason == .oldDeviceUnavailable { MainActor.assumeIsolatedCompat { self?.stop() } }
        }
        center.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            MainActor.assumeIsolatedCompat { if let self, let note = self.note { self.start(note) } }
        }
    }

    private func interruption(_ type: AVAudioSession.InterruptionType?, resume: Bool) {
        if type == .began {
            let wasPlaying = note != nil
            stop()
            resumeAfterInterruption = wasPlaying
        } else if type == .ended, resumeAfterInterruption, resume {
            resumeAfterInterruption = false
            start(last)
        }
    }

    private func addLockScreenControls() {
        let remote = MPRemoteCommandCenter.shared()
        for command in [remote.stopCommand, remote.pauseCommand] {
            command.addTarget { [weak self] _ in Task { @MainActor in self?.stop() }; return .success }
        }
        remote.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in if let self { self.play(self.last) } }
            return .success
        }
        remote.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in if let self { if self.note == nil { self.play(self.last) } else { self.stop() } } }
            return .success
        }
    }

    private func updateLockScreen() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: "\(last.spoken), βάση \(Base.label(base))",
            MPMediaItemPropertyArtist: "SYNAGMAison",
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: note == nil ? 0.0 : 1.0,
        ]
    }
}

extension MainActor {
    /// `assumeIsolated` for iOS 16; these observers are delivered on the main queue.
    static func assumeIsolatedCompat(_ work: @escaping @MainActor () -> Void) {
        Task { @MainActor in work() }
    }
}
