import AVFoundation
import XCTest
@testable import LunaCommunity

@MainActor
final class CaptureProbe: XCTestCase {
    func testCaptureAfterADeviceChange() async throws {
        let audio = CommunityAudio()
        let (chunks, continuation) = AsyncThrowingStream<Data, Error>.makeStream(bufferingPolicy: .bufferingOldest(4000))
        var count = 0
        let reader = Task { @MainActor in for try await _ in chunks { count += 1 } }
        do { try audio.start(capture: continuation) } catch { print("capture: start failed \(error)"); return }
        try await Task.sleep(for: .seconds(1))
        print("capture: \(count) chunks before")
        audio.engine.stop()
        try await Task.sleep(for: .milliseconds(200))
        let stopped = count
        NotificationCenter.default.post(name: .AVAudioEngineConfigurationChange, object: audio.engine)
        try await Task.sleep(for: .seconds(1))
        print("capture: \(count - stopped) chunks after, running \(audio.engine.isRunning)")
        audio.stopCapture()
        audio.close()
        continuation.finish()
        _ = try? await reader.value
    }
}
