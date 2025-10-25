//
//  StatsView.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct StatsView: View {
    @EnvironmentObject var gameData: GameData
    @Environment(\.presentationMode) var presentationMode
    @State private var showResetAlert = false
    @State private var animateStats = false
    
    var body: some View {
        ZStack {
            // Background
            Color.backgroundGradient
                .ignoresSafeArea()
            
            // Floating particles
            ForEach(0..<6, id: \.self) { _ in
                FloatingMenuParticle()
            }
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.textPrimary)
                                .background(
                                    Circle()
                                        .fill(Color.primaryBackground.opacity(0.8))
                                        .frame(width: 40, height: 40)
                                )
                        }
                        
                        Spacer()
                        
                        Text("Your Progress")
                            .font(.title.weight(.bold))
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        // Placeholder for symmetry
                        Color.clear
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Stats cards
                    VStack(spacing: 20) {
                        StatCard(
                            title: "Lava Crystals",
                            value: "\(gameData.lavaCrystals)",
                            icon: "diamond.fill",
                            color: .moltenGold,
                            animateStats: animateStats
                        )
                        
                        StatCard(
                            title: "Puzzles Completed",
                            value: "\(gameData.puzzlesCompleted)",
                            icon: "checkmark.circle.fill",
                            color: .accentLava,
                            animateStats: animateStats
                        )
                        
                        StatCard(
                            title: "Longest Streak",
                            value: "\(gameData.longestStreak)",
                            icon: "flame.fill",
                            color: .moltenGold.opacity(0.8),
                            animateStats: animateStats
                        )
                        
                        StatCard(
                            title: "Current Streak",
                            value: "\(gameData.currentStreak)",
                            icon: "bolt.fill",
                            color: .accentLava.opacity(0.8),
                            animateStats: animateStats
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Achievement section
                    VStack(spacing: 20) {
                        Text("Achievements")
                            .font(.title2.weight(.bold))
                            .foregroundColor(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 16) {
                            AchievementCard(
                                title: "First Steps",
                                description: "Complete your first puzzle",
                                isUnlocked: gameData.puzzlesCompleted >= 1,
                                icon: "star.fill"
                            )
                            
                            AchievementCard(
                                title: "Puzzle Master",
                                description: "Complete 10 puzzles",
                                isUnlocked: gameData.puzzlesCompleted >= 10,
                                icon: "crown.fill"
                            )
                            
                            AchievementCard(
                                title: "Crystal Collector",
                                description: "Collect 25 Lava Crystals",
                                isUnlocked: gameData.lavaCrystals >= 25,
                                icon: "diamond.fill"
                            )
                            
                            AchievementCard(
                                title: "Streak Legend",
                                description: "Achieve a 15 puzzle streak",
                                isUnlocked: gameData.longestStreak >= 15,
                                icon: "bolt.fill"
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Settings section
                    VStack(spacing: 20) {
                        Text("Settings")
                            .font(.title2.weight(.bold))
                            .foregroundColor(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                        
                        Button(action: {
                            showResetAlert = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.accentLava)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Reset Progress")
                                        .font(.headline.weight(.semibold))
                                        .foregroundColor(.textPrimary)
                                    
                                    Text("Clear all statistics and achievements")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundColor(.textPrimary.opacity(0.7))
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.headline)
                                    .foregroundColor(.accentLava)
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.primaryBackground.opacity(0.8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.accentLava.opacity(0.3), lineWidth: 1.5)
                                    )
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    gameData.resetProgress()
                    animateStats = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        animateStats = true
                    }
                }
            }
        } message: {
            Text("This will permanently delete all your progress, including Lava Crystals, completed puzzles, and achievements. This action cannot be undone.")
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) {
                animateStats = true
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let animateStats: Bool
    
    @State private var animateValue = false
    
    var body: some View {
        HStack(spacing: 20) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 40, weight: .medium))
                .foregroundColor(color)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(color.opacity(0.2))
                        .overlay(
                            Circle()
                                .stroke(color.opacity(0.5), lineWidth: 2)
                        )
                )
                .shadow(color: color.opacity(0.6), radius: 8, x: 0, y: 0)
                .scaleEffect(animateStats ? 1.0 : 0.5)
                .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1), value: animateStats)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary.opacity(0.8))
                
                Text(value)
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(.textPrimary)
                    .scaleEffect(animateValue ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.3), value: animateValue)
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.primaryBackground.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [color.opacity(0.5), color.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
        )
        .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 5)
        .opacity(animateStats ? 1.0 : 0.0)
        .offset(x: animateStats ? 0 : -50)
        .animation(.easeOut(duration: 0.8).delay(Double.random(in: 0.1...0.5)), value: animateStats)
        .onChange(of: value) { _ in
            animateValue = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                animateValue = false
            }
        }
    }
}

struct AchievementCard: View {
    let title: String
    let description: String
    let isUnlocked: Bool
    let icon: String
    
    @State private var glowIntensity: Double = 0.3
    
    var body: some View {
        HStack(spacing: 16) {
            // Achievement icon
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(isUnlocked ? .moltenGold : .textPrimary.opacity(0.4))
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(isUnlocked ? Color.moltenGold.opacity(0.2) : Color.primaryBackground.opacity(0.5))
                        .overlay(
                            Circle()
                                .stroke(isUnlocked ? Color.moltenGold.opacity(0.5) : Color.textPrimary.opacity(0.2), lineWidth: 2)
                        )
                )
                .shadow(color: isUnlocked ? .moltenGold.opacity(glowIntensity) : .clear, radius: 8, x: 0, y: 0)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(isUnlocked ? .textPrimary : .textPrimary.opacity(0.6))
                
                Text(description)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(isUnlocked ? .textPrimary.opacity(0.8) : .textPrimary.opacity(0.4))
            }
            
            Spacer()
            
            if isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.moltenGold)
            } else {
                Image(systemName: "lock.circle.fill")
                    .font(.title3)
                    .foregroundColor(.textPrimary.opacity(0.3))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.primaryBackground.opacity(isUnlocked ? 0.8 : 0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isUnlocked ? Color.moltenGold.opacity(0.3) : Color.textPrimary.opacity(0.1),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: isUnlocked ? .moltenGold.opacity(0.2) : .clear, radius: 5, x: 0, y: 2)
        .onAppear {
            if isUnlocked {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    glowIntensity = 0.8
                }
            }
        }
    }
}

#Preview {
    StatsView()
        .environmentObject(GameData())
}
