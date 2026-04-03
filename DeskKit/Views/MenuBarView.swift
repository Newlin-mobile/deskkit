//
//  MenuBarView.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        scanner.currentIndex = hex.hasPrefix("#") ? hex.index(after: hex.startIndex) : hex.startIndex
        
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double((rgb & 0x0000FF)) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}

enum DrumKit: String, CaseIterable {
    case rock = "Rock"
    case jazz = "Jazz"
    case electronic = "Electronic"
}

struct MenuBarView: View {
    @StateObject private var tapDetector = TapDetector()
    @State private var soundGenerator = SoundGenerator()
    
    @State private var beatCount = 0
    @State private var showFlash = false
    @State private var sensitivity: Double = 1.0 // 0=Low, 1=Medium, 2=High
    @State private var selectedKit: DrumKit = .rock
    @State private var showPermissionAlert = false
    @State private var permissionError: String?
    
    private let backgroundColor = Color(hex: "1a1a2e")
    
    var body: some View {
        VStack(spacing: 20) {
            // Animated drum emoji with flash overlay
            ZStack {
                Text("🥁")
                    .font(.system(size: 64))
                
                if showFlash {
                    Circle()
                        .fill(Color.white.opacity(0.6))
                        .frame(width: 100, height: 100)
                        .scaleEffect(showFlash ? 1.5 : 0.5)
                        .opacity(showFlash ? 0 : 1)
                }
            }
            .frame(height: 100)
            
            // Status text
            Text(tapDetector.isRunning ? "Tap your desk! 🥁" : "Paused")
                .font(.headline)
                .foregroundColor(.white)
            
            // Beat counter
            Text("\(beatCount) beats")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            
            Divider()
                .background(Color.white.opacity(0.2))
            
            // Sensitivity slider
            VStack(alignment: .leading, spacing: 8) {
                Text("Sensitivity")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                HStack {
                    Text("Low")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Slider(value: $sensitivity, in: 0...2, step: 1)
                        .onChange(of: sensitivity) { _, newValue in
                            updateThreshold(newValue)
                        }
                    
                    Text("High")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            // Kit picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Kit")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                Picker("Kit", selection: $selectedKit) {
                    ForEach(DrumKit.allCases, id: \.self) { kit in
                        Text(kit.rawValue).tag(kit)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            Divider()
                .background(Color.white.opacity(0.2))
            
            // Toggle button
            Button(action: toggleListening) {
                HStack {
                    Image(systemName: tapDetector.isRunning ? "stop.circle.fill" : "play.circle.fill")
                    Text(tapDetector.isRunning ? "Stop" : "Start Listening")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(tapDetector.isRunning ? Color.red : Color.green)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            
            // Quit button
            Button(action: quit) {
                Text("Quit DeskKit")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .foregroundColor(.white.opacity(0.6))
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(width: 280)
        .background(backgroundColor)
        .onAppear {
            setupTapDetector()
            updateThreshold(sensitivity)
        }
        .alert("Microphone Permission Needed", isPresented: $showPermissionAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(permissionError ?? "DeskKit needs microphone access to detect taps. Please grant permission in System Settings.")
        }
    }
    
    private func setupTapDetector() {
        tapDetector.onTap = { sound, intensity in
            handleTap(sound: sound, intensity: intensity)
        }
    }
    
    private func handleTap(sound: DrumSound, intensity: Float) {
        beatCount += 1
        soundGenerator.play(sound: sound, intensity: intensity)
        
        // Flash animation
        showFlash = true
        withAnimation(.spring(response: 0.1, dampingFraction: 0.5)) {
            showFlash = false
        }
    }
    
    private func toggleListening() {
        if tapDetector.isRunning {
            tapDetector.stop()
        } else {
            do {
                try tapDetector.start()
            } catch {
                permissionError = error.localizedDescription
                showPermissionAlert = true
            }
        }
    }
    
    private func updateThreshold(_ value: Double) {
        switch value {
        case 0:
            tapDetector.threshold = 0.25 // Low sensitivity
        case 1:
            tapDetector.threshold = 0.18 // Medium
        default:
            tapDetector.threshold = 0.10 // High sensitivity
        }
    }
    
    private func quit() {
        NSApplication.shared.terminate(nil)
    }
}

#Preview {
    MenuBarView()
}
