//
//  S2017App.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

@main
struct S2017App: App {
    @StateObject private var gameData = GameData()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(gameData)
                .preferredColorScheme(.dark)
        }
    }
}
