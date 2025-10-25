//
//  MainMenuView.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct MainMenuView: View {
    @EnvironmentObject var gameData: GameData
    @State private var showPuzzleGame = false
    @State private var showStats = false
    @State private var showAbout = false
    @State private var animateBackground = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                Color.backgroundGradient
                    .ignoresSafeArea()
                
                // Animated particles
                ForEach(0..<8, id: \.self) { _ in
                    FloatingMenuParticle()
                }
                
                ScrollView {
                    VStack(spacing: 40) {
                        Spacer(minLength: 60)
                        
                        // Title area with crystals display
                        VStack(spacing: 20) {
                            // Lava crystals display
                            HStack {
                                Image(systemName: "diamond.fill")
                                    .foregroundColor(.moltenGold)
                                    .font(.title2)
                                Text("\(gameData.lavaCrystals)")
                                    .font(.title.weight(.bold))
                                    .foregroundColor(.textPrimary)
                                Text("Lava Crystals")
                                    .font(.headline.weight(.medium))
                                    .foregroundColor(.textPrimary.opacity(0.8))
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.primaryBackground.opacity(0.8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.moltenGold.opacity(0.3), lineWidth: 1)
                                    )
                            )
                            .shadow(color: .moltenGold.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        
                        // Main menu buttons
                        VStack(spacing: 24) {
                            MenuButton(
                                title: "Play Puzzles",
                                subtitle: "Challenge your mind",
                                icon: "flame.fill",
                                primaryColor: .accentLava,
                                action: {
                                    showPuzzleGame = true
                                }
                            )
                            
                            MenuButton(
                                title: "Your Progress",
                                subtitle: "Track your achievements",
                                icon: "chart.line.uptrend.xyaxis",
                                primaryColor: .moltenGold,
                                action: {
                                    showStats = true
                                }
                            )
                            
                            MenuButton(
                                title: "Settings",
                                subtitle: "Customize your experience",
                                icon: "gearshape.fill",
                                primaryColor: .accentLava.opacity(0.8),
                                action: {
                                    showStats = true // Same as stats for now
                                }
                            )
                            
                            MenuButton(
                                title: "About Logic Challenges",
                                subtitle: "Learn the rules",
                                icon: "info.circle.fill",
                                primaryColor: .moltenGold.opacity(0.8),
                                action: {
                                    showAbout = true
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showPuzzleGame) {
            PuzzleGameView()
                .environmentObject(gameData)
        }
        .fullScreenCover(isPresented: $showStats) {
            StatsView()
                .environmentObject(gameData)
        }
        .fullScreenCover(isPresented: $showAbout) {
            AboutView()
                .environmentObject(gameData)
        }
    }
}

struct MenuButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let primaryColor: Color
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var glowIntensity: Double = 0.5
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(primaryColor)
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(primaryColor.opacity(0.2))
                            .overlay(
                                Circle()
                                    .stroke(primaryColor.opacity(0.5), lineWidth: 2)
                            )
                    )
                    .shadow(color: primaryColor.opacity(glowIntensity), radius: 8, x: 0, y: 0)
                
                // Text content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title2.weight(.bold))
                        .foregroundColor(.textPrimary)
                    
                    Text(subtitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.textPrimary.opacity(0.7))
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundColor(primaryColor)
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
                                    colors: [primaryColor.opacity(0.5), primaryColor.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
            .shadow(color: primaryColor.opacity(0.3), radius: isPressed ? 5 : 12, x: 0, y: isPressed ? 2 : 6)
        }
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                glowIntensity = 1.0
            }
        }
    }
}

struct FloatingMenuParticle: View {
    @State private var yOffset: CGFloat = 0
    @State private var xOffset: CGFloat = 0
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.5
    
    private let randomX = CGFloat.random(in: 50...UIScreen.main.bounds.width - 50)
    private let randomY = CGFloat.random(in: 100...UIScreen.main.bounds.height - 100)
    private let randomDelay = Double.random(in: 0...4)
    private let randomDuration = Double.random(in: 4...8)
    
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.moltenGold.opacity(0.8), Color.accentLava.opacity(0.4), Color.clear],
                    center: .center,
                    startRadius: 1,
                    endRadius: 8
                )
            )
            .frame(width: 6, height: 6)
            .scaleEffect(scale)
            .opacity(opacity)
            .position(x: randomX + xOffset, y: randomY + yOffset)
            .onAppear {
                withAnimation(.easeInOut(duration: randomDuration).delay(randomDelay).repeatForever(autoreverses: true)) {
                    yOffset = CGFloat.random(in: -30...30)
                    xOffset = CGFloat.random(in: -20...20)
                }
                withAnimation(.easeInOut(duration: 2.0).delay(randomDelay).repeatForever(autoreverses: true)) {
                    opacity = Double.random(in: 0.3...0.8)
                    scale = CGFloat.random(in: 0.8...1.5)
                }
            }
    }
}

#Preview {
    MainMenuView()
        .environmentObject(GameData())
}
