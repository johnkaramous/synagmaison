import AVFoundation

enum LoopError: Error { case missing(String), tooShort(String) }

/// Reads the recordings that ship inside the app and cuts each to its seamless loop.
final class LoopLibrary {
    /// Every file repeats 0.3 s of the loop at both ends, so a decoder's start delay cannot cause a gap.
    static let padding: AVAudioFramePosition = 13_230

    private let lengths: [String: Int]
    private let bundle: Bundle

    init(bundle: Bundle = .main) throws {
        self.bundle = bundle
        guard let url = bundle.url(forResource: "loops", withExtension: "json") else { throw LoopError.missing("loops.json") }
        lengths = try JSONDecoder().decode([String: Int].self, from: Data(contentsOf: url))
    }

    var names: [String] { lengths.keys.sorted() }

    func loop(_ name: String) throws -> AVAudioPCMBuffer {
        guard let frames = lengths[name],
              let url = bundle.url(forResource: name, withExtension: "mp3", subdirectory: "Audio")
        else { throw LoopError.missing(name) }
        let file = try AVAudioFile(forReading: url)
        file.framePosition = Self.padding
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(frames)),
              let out = buffer.floatChannelData else { throw LoopError.missing(name) }
        // A single read may return fewer frames than asked for.
        guard let part = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 65_536) else { throw LoopError.missing(name) }
        var done = 0
        while done < frames {
            try file.read(into: part, frameCount: AVAudioFrameCount(min(65_536, frames - done)))
            let got = Int(part.frameLength)
            guard got > 0, let source = part.floatChannelData else { throw LoopError.tooShort(name) }
            for channel in 0..<Int(file.processingFormat.channelCount) {
                (out[channel] + done).update(from: source[channel], count: got)
            }
            done += got
        }
        buffer.frameLength = AVAudioFrameCount(frames)
        return buffer
    }
}
