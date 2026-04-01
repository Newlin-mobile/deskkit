import AVFoundation
import Combine

/// Listens to the microphone and detects percussive taps via onset detection.
class TapDetector: ObservableObject {

    private let engine = AVAudioEngine()
    private var lastTriggerTime: Date = .distantPast
    private let cooldown: TimeInterval = 0.10 // 100ms between triggers

    /// Sensitivity threshold (0.0 – 1.0). Lower = more sensitive.
    var threshold: Float = 0.18

    /// Called on main thread with impact intensity (0.0 – 1.0)
    var onTap: ((Float) -> Void)?

    func start() throws {
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)

        input.installTap(onBus: 0, bufferSize: 512, format: format) { [weak self] buffer, _ in
            guard let self else { return }
            let rms = buffer.rms()
            guard rms > self.threshold else { return }

            // Onset check: must be quick attack (not sustained noise)
            let now = Date()
            guard now.timeIntervalSince(self.lastTriggerTime) > self.cooldown else { return }
            self.lastTriggerTime = now

            // Normalize intensity relative to threshold
            let intensity = min((rms - self.threshold) / (1.0 - self.threshold), 1.0)

            DispatchQueue.main.async {
                self.onTap?(intensity)
            }
        }

        try engine.start()
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
    }
}

// MARK: - AVAudioPCMBuffer RMS helper

private extension AVAudioPCMBuffer {
    func rms() -> Float {
        guard let channelData = floatChannelData?[0] else { return 0 }
        let frameCount = Int(frameLength)
        var sum: Float = 0
        for i in 0..<frameCount {
            sum += channelData[i] * channelData[i]
        }
        return sqrt(sum / Float(frameCount))
    }
}
