//
//  TapDetector.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import Foundation
import AVFoundation

@MainActor
class TapDetector: ObservableObject {
    private let audioEngine = AVAudioEngine()
    private let inputNode: AVAudioInputNode
    
    // Configuration
    var threshold: Float = 0.18 // Medium sensitivity by default
    var onTap: ((DrumSound, Float) -> Void)?
    
    // Pattern recognition state
    private var recentTaps: [(timestamp: TimeInterval, intensity: Float)] = []
    private var lastTriggerTime: TimeInterval = 0
    private let cooldownDuration: TimeInterval = 0.1 // 100ms cooldown
    
    @Published var isRunning = false
    
    init() {
        inputNode = audioEngine.inputNode
    }
    
    func start() throws {
        guard !isRunning else { return }
        
        let inputFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
            Task { @MainActor [weak self] in
                self?.processAudioBuffer(buffer)
            }
        }
        
        try audioEngine.start()
        isRunning = true
    }
    
    func stop() {
        guard isRunning else { return }
        
        inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        isRunning = false
        recentTaps.removeAll()
    }
    
    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }
        
        let channelDataValue = channelData.pointee
        let frameLength = Int(buffer.frameLength)
        
        // Calculate RMS amplitude
        var sum: Float = 0
        for i in 0..<frameLength {
            let sample = channelDataValue[i]
            sum += sample * sample
        }
        let rms = sqrt(sum / Float(frameLength))
        
        // Check if above threshold
        if rms > threshold {
            detectPattern(intensity: rms)
        }
    }
    
    private func detectPattern(intensity: Float) {
        let now = Date().timeIntervalSinceReferenceDate
        
        // Apply cooldown
        guard now - lastTriggerTime >= cooldownDuration else { return }
        
        // Add to recent taps
        recentTaps.append((timestamp: now, intensity: intensity))
        
        // Remove old taps (older than 300ms)
        recentTaps.removeAll { now - $0.timestamp > 0.3 }
        
        // Pattern recognition
        let tapCount = recentTaps.count
        let drumSound: DrumSound
        
        if tapCount >= 3 {
            // 3+ taps within 300ms = snare roll
            drumSound = .snareRoll
            recentTaps.removeAll() // Clear after detecting pattern
        } else if tapCount == 2 {
            // 2 taps within 250ms = snare
            let timeDiff = now - recentTaps.first!.timestamp
            if timeDiff <= 0.25 {
                drumSound = .snare
                recentTaps.removeAll()
            } else {
                // Single tap logic
                drumSound = intensity < 0.6 ? .hihat : .kick
            }
        } else {
            // Single tap
            drumSound = intensity < 0.6 ? .hihat : .kick
        }
        
        lastTriggerTime = now
        onTap?(drumSound, intensity)
    }
}
