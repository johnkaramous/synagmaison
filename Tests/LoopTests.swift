import AVFoundation
import XCTest
@testable import SYNAGMAison

final class LoopTests: XCTestCase {
    func testEveryNoteAndBaseIsInsideTheAppAndLoopsWithoutAClick() throws {
        let library = try LoopLibrary()
        XCTAssertEqual(library.names.count, 110)
        for base in Base.range {
            for note in Note.all {
                let name = clipName(note, base)
                let buffer = try library.loop(name)
                let count = Int(buffer.frameLength), x = buffer.floatChannelData![0]
                XCTAssertGreaterThan(count, 14 * 44_100, name)
                var normal: Float = 0, peak: Float = 0
                for i in 1..<count { normal = max(normal, abs(x[i] - x[i - 1])); peak = max(peak, abs(x[i])) }
                XCTAssertGreaterThan(peak, 0.1, name)
                XCTAssertLessThanOrEqual(abs(x[0] - x[count - 1]), normal * 1.02, "\(name): click at the seam")
            }
        }
    }

    func testLabels() {
        XCTAssertEqual(Base.range.map(Base.label), ["-2,5", "-2", "-1,5", "-1", "-0,5", "0", "+0,5", "+1", "+1,5", "+2", "+2,5"])
    }

    @MainActor func testPlayChangeBaseAndStop() {
        let player = IsonPlayer()
        player.play(Note.all[5])
        XCTAssertEqual(player.note?.id, "pa"); XCTAssertNil(player.problem)
        player.setBase(player.base == 5 ? 4 : 5)
        XCTAssertEqual(player.note?.id, "pa"); XCTAssertNil(player.problem)
        player.stop()
        XCTAssertNil(player.note)
    }
}
