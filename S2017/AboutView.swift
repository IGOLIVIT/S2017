//
//  AboutView.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var animateContent = false
    
    var body: some View {
        ZStack {
            // Background
            Color.backgroundGradient
                .ignoresSafeArea()
            
            // Floating particles
            ForEach(0..<4, id: \.self) { _ in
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
                        
                        Text("Logic Challenges")
                            .font(.title.weight(.bold))
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        // Placeholder for symmetry
                        Color.clear
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Main content
                    VStack(spacing: 25) {
                        // Hero section
                        VStack(spacing: 20) {
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 80, weight: .light))
                                .foregroundColor(.moltenGold)
                                .shadow(color: .moltenGold.opacity(0.8), radius: 20, x: 0, y: 0)
                                .scaleEffect(animateContent ? 1.0 : 0.5)
                                .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2), value: animateContent)
                            
                            VStack(spacing: 12) {
                                Text("Master the Lava Flow")
                                    .font(.largeTitle.weight(.bold))
                                    .foregroundColor(.textPrimary)
                                    .multilineTextAlignment(.center)
                                
                                Text("Challenge your logic and spatial reasoning with molten puzzle adventures")
                                    .font(.title3.weight(.medium))
                                    .foregroundColor(.textPrimary.opacity(0.8))
                                    .multilineTextAlignment(.center)
                                    .lineLimit(nil)
                            }
                            .opacity(animateContent ? 1.0 : 0.0)
                            .offset(y: animateContent ? 0 : 30)
                            .animation(.easeOut(duration: 0.8).delay(0.4), value: animateContent)
                        }
                        .padding(.horizontal, 30)
                        
                        // How to play section
                        InfoSection(
                            title: "How to Play",
                            icon: "gamecontroller.fill",
                            color: .accentLava,
                            content: [
                                InfoItem(
                                    icon: "hand.tap.fill",
                                    title: "Tap to Rotate",
                                    description: "Touch any tile to rotate it and change the lava flow direction"
                                ),
                                InfoItem(
                                    icon: "arrow.triangle.branch",
                                    title: "Connect the Path",
                                    description: "Create a continuous lava flow from the source to the destination"
                                ),
                                InfoItem(
                                    icon: "diamond.fill",
                                    title: "Earn Crystals",
                                    description: "Complete puzzles to collect Lava Crystals and unlock achievements"
                                )
                            ],
                            animateContent: animateContent
                        )
                        
                        // Tile types section
                        InfoSection(
                            title: "Tile Types",
                            icon: "square.grid.3x3.fill",
                            color: .moltenGold,
                            content: [
                                InfoItem(
                                    icon: "flame.fill",
                                    title: "Source",
                                    description: "The starting point where lava begins its journey"
                                ),
                                InfoItem(
                                    icon: "target",
                                    title: "Destination",
                                    description: "The target where lava must flow to complete the puzzle"
                                ),
                                InfoItem(
                                    icon: "rectangle.fill",
                                    title: "Path Tiles",
                                    description: "Straight, corner, T-junction, and cross tiles to guide the flow"
                                )
                            ],
                            animateContent: animateContent
                        )
                        
                        // Tips section
                        InfoSection(
                            title: "Pro Tips",
                            icon: "lightbulb.fill",
                            color: .accentLava.opacity(0.8),
                            content: [
                                InfoItem(
                                    icon: "eye.fill",
                                    title: "Plan Ahead",
                                    description: "Study the puzzle layout before making your first move"
                                ),
                                InfoItem(
                                    icon: "arrow.clockwise",
                                    title: "Use Reset",
                                    description: "Don't hesitate to reset and try a different approach"
                                ),
                                InfoItem(
                                    icon: "bolt.fill",
                                    title: "Build Streaks",
                                    description: "Complete puzzles consecutively to build impressive streaks"
                                )
                            ],
                            animateContent: animateContent
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                animateContent = true
            }
        }
    }
}

struct InfoSection: View {
    let title: String
    let icon: String
    let color: Color
    let content: [InfoItem]
    let animateContent: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            // Section header
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(color.opacity(0.2))
                            .overlay(
                                Circle()
                                    .stroke(color.opacity(0.5), lineWidth: 2)
                            )
                    )
                
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            .opacity(animateContent ? 1.0 : 0.0)
            .offset(x: animateContent ? 0 : -30)
            .animation(.easeOut(duration: 0.6).delay(0.6), value: animateContent)
            
            // Content items
            VStack(spacing: 16) {
                ForEach(Array(content.enumerated()), id: \.offset) { index, item in
                    InfoItemView(item: item, color: color)
                        .opacity(animateContent ? 1.0 : 0.0)
                        .offset(y: animateContent ? 0 : 20)
                        .animation(.easeOut(duration: 0.6).delay(0.8 + Double(index) * 0.1), value: animateContent)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.primaryBackground.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

struct InfoItem {
    let icon: String
    let title: String
    let description: String
}

struct InfoItemView: View {
    let item: InfoItem
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: item.icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                
                Text(item.description)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.textPrimary.opacity(0.8))
                    .lineLimit(nil)
            }
            
            Spacer()
        }
    }
}

#Preview {
    AboutView()
}
