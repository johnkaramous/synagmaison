import AVFoundation

enum LoopError: Error { case missing(String), tooShort(String) }

/// Reads the recordings that ship inside the app and cuts each to its seamless loop.
final class LoopLibrary {
    /// Every file repeats 0.3 s of the loop at both ends, so a decoder's start delay cannot cause a gap.
    static let padding: AVAudioFramePosition = 13_230
    private static let blend = 441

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
        let format = file.processingFormat, skip = Int(Self.padding), total = skip + frames + Self.blend
        // Decoded from the very start: jumping into the middle of an mp3 distorts the first moments after the jump.
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames)),
              let part = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 65_536),
              let out = buffer.floatChannelData else { throw LoopError.missing(name) }
        let channels = Int(format.channelCount)
        var all = [[Float]](repeating: [], count: channels)
        for channel in 0..<channels { all[channel].reserveCapacity(total) }
        while all[0].count < total {
            try file.read(into: part, frameCount: AVAudioFrameCount(min(65_536, total - all[0].count)))
            let got = Int(part.frameLength)
            guard got > 0, let source = part.floatChannelData else { throw LoopError.tooShort(name) }
            for channel in 0..<channels { all[channel].append(contentsOf: UnsafeBufferPointer(start: source[channel], count: got)) }
        }
        for channel in 0..<channels {
            all[channel].withUnsafeBufferPointer { x in
                out[channel].update(from: x.baseAddress! + skip, count: frames)
                // The loop's first 10 ms grow out of what follows its end, so the join is continuous to the sample.
                for i in 0..<Self.blend {
                    let f = Float(i) / Float(Self.blend)
                    out[channel][i] = x[skip + i] * f + x[skip + frames + i] * (1 - f)
                }
            }
        }
        buffer.frameLength = AVAudioFrameCount(frames)
        return buffer
    }
}
