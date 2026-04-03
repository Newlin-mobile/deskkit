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
    @ObservedObject var drumEngine: DrumEngine
    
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
            VStack(spacing: 4) {
                if drumEngine.isMicEnabled || drumEngine.isTrackpadEnabled {
                    if drumEngine.isMicEnabled {
                        Text("Tap your desk! 🥁")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    if drumEngine.isTrackpadEnabled {
                        Text("Tap trackpad! 🖱")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                } else {
                    Text("All inputs disabled")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            
            // Beat counter
            Text("\(drumEngine.beatCount) beats")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            
            Divider()
                .background(Color.white.opacity(0.2))
            
            // Input toggles
            VStack(alignment: .leading, spacing: 8) {
                Text("Input")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                HStack(spacing: 12) {
                    // Mic toggle
                    VStack(spacing: 4) {
                        Toggle(isOn: $drumEngine.isMicEnabled) {
                            Text("🎤 Mic")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .toggleStyle(.switch)
                        .tint(.green)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(drumEngine.isMicEnabled ? Color.green.opacity(0.2) : Color.white.opacity(0.05))
                    .cornerRadius(8)
                    
                    // Trackpad toggle
                    VStack(spacing: 4) {
                        Toggle(isOn: $drumEngine.isTrackpadEnabled) {
                            Text("🖱 Trackpad")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .toggleStyle(.switch)
                        .tint(.blue)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(drumEngine.isTrackpadEnabled ? Color.blue.opacity(0.2) : Color.white.opacity(0.05))
                    .cornerRadius(8)
                }
            }
            
            // Sensitivity slider (for mic only)
            if drumEngine.isMicEnabled {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Mic Sensitivity")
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
            updateThreshold(sensitivity)
        }
        .onChange(of: drumEngine.lastHit) { _, _ in
            // Flash animation on any hit from either input
            showFlash = true
            withAnimation(.spring(response: 0.1, dampingFraction: 0.5)) {
                showFlash = false
            }
        }
        .alert("Microphone Permission Needed", isPresented: $showPermissionAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(permissionError ?? "DeskKit needs microphone access to detect taps. Please grant permission in System Settings.")
        }
    }
    
    private func updateThreshold(_ value: Double) {
        switch value {
        case 0:
            drumEngine.sensitivity = 0.25 // Low sensitivity
        case 1:
            drumEngine.sensitivity = 0.18 // Medium
        default:
            drumEngine.sensitivity = 0.10 // High sensitivity
        }
    }
    
    private func quit() {
        NSApplication.shared.terminate(nil)
    }
}

#Preview {
    MenuBarView(drumEngine: DrumEngine())
}
