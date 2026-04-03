//
//  DeskKitApp.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import SwiftUI

@main
struct DeskKitApp: App {
    @StateObject private var drumEngine = DrumEngine()
    
    var body: some Scene {
        MenuBarExtra("🥁", systemImage: "") {
            MenuBarView(drumEngine: drumEngine)
        }
        .menuBarExtraStyle(.window)
    }
}
