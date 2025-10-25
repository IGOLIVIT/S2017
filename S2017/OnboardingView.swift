//
//  OnboardingView.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var gameData = GameData()
    @State private var currentPage = 0
    @State private var showMainApp = false
    
    let onboardingPages = [
        OnboardingPage(
            title: "Ignite your logic.",
            subtitle: "Dive into the depths of molten puzzles where every move matters.",
            systemImage: "flame.fill"
        ),
        OnboardingPage(
            title: "Challenge your mind in the heat of molten lava.",
            subtitle: "Navigate through molten paths and unlock the secrets of the lava flow.",
            systemImage: "brain.head.profile"
        ),
        OnboardingPage(
            title: "Each puzzle brings you closer to mastery.",
            subtitle: "Collect Lava Crystals and become the ultimate puzzle master.",
            systemImage: "diamond.fill"
        )
    ]
    
    var body: some View {
        if showMainApp {
            MainMenuView()
                .environmentObject(gameData)
        } else {
            ZStack {
                // Animated background
                AnimatedLavaBackground()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Page content
                    TabView(selection: $currentPage) {
                        ForEach(0..<onboardingPages.count, id: \.self) { index in
                            OnboardingPageView(page: onboardingPages[index])
                                .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .frame(height: 400)
                    
                    Spacer()
                    
                    // Navigation controls
                    VStack(spacing: 30) {
                        // Page indicators
                        HStack(spacing: 12) {
                            ForEach(0..<onboardingPages.count, id: \.self) { index in
                                Circle()
                                    .fill(currentPage == index ? Color.moltenGold : Color.white.opacity(0.3))
                                    .frame(width: 10, height: 10)
                                    .scaleEffect(currentPage == index ? 1.2 : 1.0)
                                    .animation(.easeInOut(duration: 0.3), value: currentPage)
                            }
                        }
                        
                        // Action button
                        if currentPage == onboardingPages.count - 1 {
                            GlowingButton(title: "Start the Challenge", action: {
                                withAnimation(.easeInOut(duration: 0.8)) {
                                    gameData.completeOnboarding()
                                    showMainApp = true
                                }
                            })
                            .transition(.scale.combined(with: .opacity))
                        } else {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    currentPage += 1
                                }
                            }) {
                                HStack {
                                    Text("Continue")
                                        .font(.title3.weight(.semibold))
                                    Image(systemName: "arrow.right")
                                }
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.moltenGradient)
                                        .shadow(color: .moltenGold.opacity(0.5), radius: 10, x: 0, y: 5)
                                )
                            }
                            .scaleEffect(1.0)
                            .animation(.easeInOut(duration: 0.2), value: currentPage)
                        }
                    }
                    .padding(.bottom, 50)
                }
            }
            .ignoresSafeArea()
        }
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let systemImage: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var animateContent = false
    
    var body: some View {
        VStack(spacing: 30) {
            // Icon
            Image(systemName: page.systemImage)
                .font(.system(size: 80, weight: .light))
                .foregroundColor(.moltenGold)
                .shadow(color: .moltenGold.opacity(0.8), radius: 20, x: 0, y: 0)
                .scaleEffect(animateContent ? 1.0 : 0.5)
                .opacity(animateContent ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.8).delay(0.2), value: animateContent)
            
            VStack(spacing: 16) {
                // Title
                Text(page.title)
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                    .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.4), value: animateContent)
                
                // Subtitle
                Text(page.subtitle)
                    .font(.title3.weight(.medium))
                    .foregroundColor(.textPrimary.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.6), value: animateContent)
            }
            .padding(.horizontal, 40)
        }
        .onAppear {
            animateContent = true
        }
        .onDisappear {
            animateContent = false
        }
    }
}

struct AnimatedLavaBackground: View {
    @State private var animateGradient = false
    
    var body: some View {
        ZStack {
            // Base background
            Color.primaryBackground
            
            // Animated lava flow
            LinearGradient(
                colors: [
                    Color.primaryBackground,
                    Color.accentLava.opacity(0.3),
                    Color.moltenGold.opacity(0.2),
                    Color.primaryBackground
                ],
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
            .opacity(0.6)
            .animation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: animateGradient)
            
            // Floating particles
            ForEach(0..<15, id: \.self) { _ in
                FloatingParticle()
            }
        }
        .onAppear {
            animateGradient = true
        }
    }
}

struct FloatingParticle: View {
    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.5
    
    private let randomX = CGFloat.random(in: 0...UIScreen.main.bounds.width)
    private let randomDelay = Double.random(in: 0...3)
    private let randomDuration = Double.random(in: 3...6)
    
    var body: some View {
        Circle()
            .fill(Color.moltenGold.opacity(0.6))
            .frame(width: 4, height: 4)
            .scaleEffect(scale)
            .opacity(opacity)
            .position(x: randomX, y: UIScreen.main.bounds.height + yOffset)
            .onAppear {
                withAnimation(.easeInOut(duration: randomDuration).delay(randomDelay).repeatForever(autoreverses: false)) {
                    yOffset = -UIScreen.main.bounds.height - 100
                }
                withAnimation(.easeInOut(duration: 1.0).delay(randomDelay)) {
                    opacity = 1.0
                    scale = 1.0
                }
            }
    }
}

struct GlowingButton: View {
    let title: String
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
                .padding(.horizontal, 50)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.moltenGradient)
                        .shadow(color: .moltenGold.opacity(0.8), radius: isPressed ? 5 : 15, x: 0, y: isPressed ? 2 : 8)
                )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

#Preview {
    OnboardingView()
}
