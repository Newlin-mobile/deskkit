//
//  DrumEngine.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import Foundation
import SwiftUI

@MainActor
class DrumEngine: ObservableObject {
    let tapDetector = TapDetector()
    let trackpadDetector = TrackpadDetector()
    let soundGenerator = SoundGenerator()
    
    @Published var isMicEnabled = true {
        didSet {
            if isMicEnabled {
                try? tapDetector.start()
            } else {
                tapDetector.stop()
            }
        }
    }
    
    @Published var isTrackpadEnabled = true {
        didSet {
            if isTrackpadEnabled {
                trackpadDetector.start()
            } else {
                trackpadDetector.stop()
            }
        }
    }
    
    @Published var lastHit: DrumSound?
    @Published var beatCount: Int = 0
    @Published var sensitivity: Float = 0.18 {
        didSet {
            tapDetector.threshold = sensitivity
        }
    }
    
    init() {
        setupCallbacks()
    }
    
    private func setupCallbacks() {
        // Wire tap detector to sound generator
        tapDetector.onTap = { [weak self] sound, intensity in
            guard let self = self, self.isMicEnabled else { return }
            self.handleHit(sound: sound, intensity: intensity, source: "mic")
        }
        
        // Wire trackpad detector to sound generator
        trackpadDetector.onTap = { [weak self] sound, intensity in
            guard let self = self, self.isTrackpadEnabled else { return }
            self.handleHit(sound: sound, intensity: intensity, source: "trackpad")
        }
    }
    
    private func handleHit(sound: DrumSound, intensity: Float, source: String) {
        lastHit = sound
        beatCount += 1
        soundGenerator.play(sound: sound, intensity: intensity)
    }
    
    func start() {
        if isMicEnabled {
            try? tapDetector.start()
        }
        
        if isTrackpadEnabled {
            trackpadDetector.start()
        }
    }
    
    func stop() {
        tapDetector.stop()
        trackpadDetector.stop()
    }
}
