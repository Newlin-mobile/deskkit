//
//  DeskKitApp.swift
//  DeskKit
//
//  Created by DeskKit on 2026-04-03.
//

import SwiftUI

@main
struct DeskKitApp: App {
    var body: some Scene {
        MenuBarExtra("🥁", systemImage: "") {
            MenuBarView()
        }
        .menuBarExtraStyle(.window)
    }
}
