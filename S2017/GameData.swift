//
//  GameData.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI
import Combine

class GameData: ObservableObject {
    @Published var lavaCrystals: Int = 0
    @Published var puzzlesCompleted: Int = 0
    @Published var longestStreak: Int = 0
    @Published var currentStreak: Int = 0
    @Published var hasCompletedOnboarding: Bool = false
    
    init() {
        loadData()
    }
    
    func completePuzzle() {
        puzzlesCompleted += 1
        lavaCrystals += 1
        currentStreak += 1
        
        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }
        
        saveData()
    }
    
    func resetProgress() {
        lavaCrystals = 0
        puzzlesCompleted = 0
        longestStreak = 0
        currentStreak = 0
        saveData()
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        saveData()
    }
    
    private func saveData() {
        UserDefaults.standard.set(lavaCrystals, forKey: "lavaCrystals")
        UserDefaults.standard.set(puzzlesCompleted, forKey: "puzzlesCompleted")
        UserDefaults.standard.set(longestStreak, forKey: "longestStreak")
        UserDefaults.standard.set(currentStreak, forKey: "currentStreak")
        UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
    }
    
    private func loadData() {
        lavaCrystals = UserDefaults.standard.integer(forKey: "lavaCrystals")
        puzzlesCompleted = UserDefaults.standard.integer(forKey: "puzzlesCompleted")
        longestStreak = UserDefaults.standard.integer(forKey: "longestStreak")
        currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
}
