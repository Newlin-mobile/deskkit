//
//  TrackpadDetector.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import Foundation
import AppKit

@MainActor
class TrackpadDetector: ObservableObject {
    private var localMonitor: Any?
    private var globalMonitor: Any?
    
    var onTap: ((DrumSound, Float) -> Void)?
    
    @Published var isRunning = false
    
    func start() {
        guard !isRunning else { return }
        
        // Local monitor (when app has focus)
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown]) { [weak self] event in
            self?.handleEvent(event)
            return event
        }
        
        // Global monitor (works even when app is in background)
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown]) { [weak self] event in
            self?.handleEvent(event)
        }
        
        isRunning = true
    }
    
    func stop() {
        guard isRunning else { return }
        
        if let localMonitor = localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
        
        if let globalMonitor = globalMonitor {
            NSEvent.removeMonitor(globalMonitor)
            self.globalMonitor = nil
        }
        
        isRunning = false
    }
    
    private func handleEvent(_ event: NSEvent) {
        // Get pressure (0.0-1.0) - Force Touch trackpads support this
        let pressure = event.pressure
        
        // Count fingers using touches
        var fingerCount = 1 // Default to 1 if touches not available
        
        if let touches = event.allTouches() as? Set<NSTouch> {
            fingerCount = touches.count
        }
        
        // Determine drum sound based on pressure and finger count
        let drumSound: DrumSound
        
        if fingerCount >= 2 {
            // 2+ fingers = tom
            drumSound = .tom
        } else {
            // 1 finger - use pressure
            if pressure < 0.3 {
                // Soft tap = hihat
                drumSound = .hihat
            } else if pressure < 0.6 {
                // Medium tap = snare
                drumSound = .snare
            } else {
                // Hard tap = kick
                drumSound = .kick
            }
        }
        
        // Normalize intensity (pressure is already 0.0-1.0)
        let intensity = max(0.3, min(1.0, pressure))
        
        onTap?(drumSound, Float(intensity))
    }
    
    deinit {
        stop()
    }
}
