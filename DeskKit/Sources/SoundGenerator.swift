//
//  SoundGenerator.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import Foundation
import AVFoundation

class SoundGenerator {
    private let audioEngine = AVAudioEngine()
    private let mixer: AVAudioMixerNode
    private let sampleRate: Double = 44100
    
    init() {
        mixer = audioEngine.mainMixerNode
        audioEngine.prepare()
        try? audioEngine.start()
    }
    
    func play(sound: DrumSound, intensity: Float) {
        let buffer: AVAudioPCMBuffer
        
        switch sound {
        case .kick:
            buffer = generateKick()
        case .snare:
            buffer = generateSnare()
        case .hihat:
            buffer = generateHihat()
        case .snareRoll:
            playSnareRoll(intensity: intensity)
            return
        case .tom:
            buffer = generateTom()
        }
        
        playBuffer(buffer, volume: intensity)
    }
    
    private func playBuffer(_ buffer: AVAudioPCMBuffer, volume: Float) {
        let playerNode = AVAudioPlayerNode()
        audioEngine.attach(playerNode)
        audioEngine.connect(playerNode, to: mixer, format: buffer.format)
        
        playerNode.volume = min(volume * 2.0, 1.0)
        playerNode.scheduleBuffer(buffer) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.audioEngine.detach(playerNode)
            }
        }
        
        playerNode.play()
    }
    
    private func playSnareRoll(intensity: Float) {
        let buffer = generateSnare()
        
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.08) {
                self.playBuffer(buffer, volume: intensity)
            }
        }
    }
    
    func generateKick() -> AVAudioPCMBuffer {
        let duration: Double = 0.3
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: standardFormat, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData else {
            fatalError("Could not create buffer")
        }
        
        buffer.frameLength = frameCount
        
        // Kick: frequency sweep from 80Hz to 40Hz
        for frame in 0..<Int(frameCount) {
            let progress = Float(frame) / Float(frameCount)
            let frequency = 80.0 - (40.0 * Double(progress))
            let phase = 2.0 * .pi * frequency * Double(frame) / sampleRate
            
            let envelope = expDecay(progress: progress, speed: 3.0)
            let sample = Float(sin(phase)) * envelope
            
            channelData[0][frame] = sample
            if buffer.format.channelCount == 2 {
                channelData[1][frame] = sample
            }
        }
        
        return buffer
    }
    
    func generateSnare() -> AVAudioPCMBuffer {
        let duration: Double = 0.15
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: standardFormat, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData else {
            fatalError("Could not create buffer")
        }
        
        buffer.frameLength = frameCount
        
        // Snare: white noise + 200Hz sine
        for frame in 0..<Int(frameCount) {
            let progress = Float(frame) / Float(frameCount)
            
            // White noise component
            let noise = Float.random(in: -1...1) * 0.7
            
            // Sine component at 200Hz
            let phase = 2.0 * .pi * 200.0 * Double(frame) / sampleRate
            let sine = Float(sin(phase)) * 0.3
            
            let envelope = expDecay(progress: progress, speed: 5.0)
            let sample = (noise + sine) * envelope
            
            channelData[0][frame] = sample
            if buffer.format.channelCount == 2 {
                channelData[1][frame] = sample
            }
        }
        
        return buffer
    }
    
    func generateHihat() -> AVAudioPCMBuffer {
        let duration: Double = 0.08
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: standardFormat, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData else {
            fatalError("Could not create buffer")
        }
        
        buffer.frameLength = frameCount
        
        // Hi-hat: filtered white noise (high frequency)
        for frame in 0..<Int(frameCount) {
            let progress = Float(frame) / Float(frameCount)
            
            // White noise
            let noise = Float.random(in: -1...1)
            
            // Simple high-pass filter (multiply by high-frequency sine)
            let phase = 2.0 * .pi * 10000.0 * Double(frame) / sampleRate
            let filter = abs(Float(sin(phase)))
            
            let envelope = expDecay(progress: progress, speed: 8.0)
            let sample = noise * filter * envelope * 0.5
            
            channelData[0][frame] = sample
            if buffer.format.channelCount == 2 {
                channelData[1][frame] = sample
            }
        }
        
        return buffer
    }
    
    func generateTom() -> AVAudioPCMBuffer {
        let duration: Double = 0.25
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: standardFormat, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData else {
            fatalError("Could not create buffer")
        }
        
        buffer.frameLength = frameCount
        
        // Tom: sine wave at 120Hz
        for frame in 0..<Int(frameCount) {
            let progress = Float(frame) / Float(frameCount)
            let phase = 2.0 * .pi * 120.0 * Double(frame) / sampleRate
            
            let envelope = expDecay(progress: progress, speed: 4.0)
            let sample = Float(sin(phase)) * envelope
            
            channelData[0][frame] = sample
            if buffer.format.channelCount == 2 {
                channelData[1][frame] = sample
            }
        }
        
        return buffer
    }
    
    // Helper: exponential decay envelope
    private func expDecay(progress: Float, speed: Float) -> Float {
        return exp(-speed * progress)
    }
    
    private var standardFormat: AVAudioFormat {
        return AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
    }
}
