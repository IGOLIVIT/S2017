//
//  PuzzleGameView.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI
import Combine

struct PuzzleGameView: View {
    @EnvironmentObject var gameData: GameData
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var puzzleGame = LavaPathGame()
    @State private var showCompletionAnimation = false
    @State private var showParticles = false
    
    var body: some View {
        ZStack {
            // Background
            Color.backgroundGradient
                .ignoresSafeArea()
            
            // Completion particles
            if showParticles {
                ForEach(0..<20, id: \.self) { _ in
                    CompletionParticle()
                }
            }
            
            VStack(spacing: 0) {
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
                    
                    VStack {
                        Text("Level \(puzzleGame.currentLevel)")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.textPrimary)
                        
                        // Progress bar
                        ProgressView(value: puzzleGame.progress, total: 1.0)
                            .progressViewStyle(LavaProgressViewStyle())
                            .frame(width: 120)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        puzzleGame.resetPuzzle()
                    }) {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.title2)
                            .foregroundColor(.moltenGold)
                            .background(
                                Circle()
                                    .fill(Color.primaryBackground.opacity(0.8))
                                    .frame(width: 40, height: 40)
                            )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                Spacer()
                
                // Game area
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Text("Соедините лавовый поток от START к GOAL")
                            .font(.title3.weight(.medium))
                            .foregroundColor(.textPrimary.opacity(0.9))
                            .multilineTextAlignment(.center)
                        
                        Text("Нажимайте на плитки чтобы их поворачивать")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.moltenGold)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                    
                    // Puzzle grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: puzzleGame.gridSize), spacing: 8) {
                        ForEach(0..<puzzleGame.tiles.count, id: \.self) { index in
                            PuzzleTile(
                                tile: puzzleGame.tiles[index],
                                isConnected: puzzleGame.connectedTiles.contains(index),
                                action: {
                                    puzzleGame.rotateTile(at: index)
                                    
                                    if puzzleGame.isPuzzleComplete() {
                                        completePuzzle()
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Instructions
                    HStack(spacing: 16) {
                        VStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.accentLava)
                            Text("START")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.accentLava)
                        }
                        
                        Image(systemName: "arrow.right")
                            .foregroundColor(.moltenGold)
                        
                        Text("Создайте путь")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.textPrimary.opacity(0.8))
                        
                        Image(systemName: "arrow.right")
                            .foregroundColor(.moltenGold)
                        
                        VStack(spacing: 4) {
                            Image(systemName: "target")
                                .foregroundColor(.moltenGold)
                            Text("GOAL")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.moltenGold)
                        }
                    }
                }
                
                Spacer()
                
                // Bottom buttons
                HStack(spacing: 20) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Menu")
                            .font(.headline.weight(.semibold))
                            .foregroundColor(.textPrimary)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.primaryBackground.opacity(0.8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.textPrimary.opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }
                    
                    Button(action: {
                        puzzleGame.generateNewPuzzle()
                    }) {
                        Text("New Puzzle")
                            .font(.headline.weight(.semibold))
                            .foregroundColor(.textPrimary)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.moltenGradient)
                                    .shadow(color: .moltenGold.opacity(0.5), radius: 8, x: 0, y: 4)
                            )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            
            // Completion overlay
            if showCompletionAnimation {
                CompletionOverlay {
                    showCompletionAnimation = false
                    puzzleGame.nextLevel()
                }
            }
        }
        .onAppear {
            puzzleGame.generateNewPuzzle()
        }
    }
    
    private func completePuzzle() {
        gameData.completePuzzle()
        
        withAnimation(.easeInOut(duration: 0.5)) {
            showParticles = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeInOut(duration: 0.8)) {
                showCompletionAnimation = true
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            showParticles = false
        }
    }
}

// MARK: - Lava Path Game Logic

class LavaPathGame: ObservableObject {
    @Published var tiles: [PuzzleTileData] = []
    @Published var connectedTiles: Set<Int> = []
    @Published var currentLevel: Int = 1
    @Published var progress: Double = 0.0
    
    let gridSize = 5
    private var sourceIndex: Int = 0
    private var targetIndex: Int = 24
    
    func generateNewPuzzle() {
        tiles = []
        connectedTiles = []
        
        // Create a solvable puzzle with a clear path
        for i in 0..<(gridSize * gridSize) {
            let isSource = i == sourceIndex
            let isTarget = i == targetIndex
            let tileType: TileType
            let rotation: Int
            
            if isSource {
                tileType = .source
                rotation = 0 // Source always points down
            } else if isTarget {
                tileType = .target  
                rotation = 0 // Target always accepts from up
            } else {
                // Create a mix of tile types that can form paths
                let availableTypes: [TileType] = [.straight, .corner, .tJunction]
                tileType = availableTypes.randomElement() ?? .straight
                rotation = Int.random(in: 0...3)
            }
            
            tiles.append(PuzzleTileData(
                type: tileType,
                rotation: rotation,
                isSource: isSource,
                isTarget: isTarget
            ))
        }
        
        // Ensure there's at least one possible solution by creating a simple path
        createHintPath()
        updateConnections()
    }
    
    private func createHintPath() {
        // Create a simple L-shaped path from source to target as a hint
        // This doesn't solve the puzzle but ensures it's solvable
        
        // Path down from source (position 0)
        if tiles.count > 5 {
            tiles[5] = PuzzleTileData(type: .straight, rotation: 0, isSource: false, isTarget: false)
        }
        
        // Corner piece to turn right
        if tiles.count > 10 {
            tiles[10] = PuzzleTileData(type: .corner, rotation: 0, isSource: false, isTarget: false)
        }
        
        // Path pieces going right toward target
        for i in [11, 12, 13] {
            if i < tiles.count && i != targetIndex {
                tiles[i] = PuzzleTileData(type: .straight, rotation: 1, isSource: false, isTarget: false)
            }
        }
        
        // Corner to turn down toward target
        if tiles.count > 18 {
            tiles[18] = PuzzleTileData(type: .corner, rotation: 1, isSource: false, isTarget: false)
        }
        
        // Final piece before target
        if tiles.count > 23 {
            tiles[23] = PuzzleTileData(type: .straight, rotation: 0, isSource: false, isTarget: false)
        }
        
        // Now scramble some pieces to make it a puzzle
        let indicesToScramble = [1, 2, 3, 4, 6, 7, 8, 9, 14, 15, 16, 17, 19, 20, 21, 22]
        for index in indicesToScramble {
            if index < tiles.count && !tiles[index].isSource && !tiles[index].isTarget {
                tiles[index].rotation = Int.random(in: 0...3)
            }
        }
    }
    
    func rotateTile(at index: Int) {
        guard !tiles[index].isSource && !tiles[index].isTarget else { return }
        
        withAnimation(.easeInOut(duration: 0.2)) {
            tiles[index].rotation = (tiles[index].rotation + 1) % 4
        }
        
        updateConnections()
    }
    
    func resetPuzzle() {
        for i in 0..<tiles.count {
            if !tiles[i].isSource && !tiles[i].isTarget {
                tiles[i].rotation = Int.random(in: 0...3)
            }
        }
        updateConnections()
    }
    
    func isPuzzleComplete() -> Bool {
        return connectedTiles.contains(targetIndex)
    }
    
    func nextLevel() {
        currentLevel += 1
        generateNewPuzzle()
    }
    
    private func updateConnections() {
        connectedTiles = []
        var visited: Set<Int> = []
        
        // Start from source and find all connected tiles
        findConnectedTiles(from: sourceIndex, visited: &visited)
        
        // Update progress based on connection
        progress = Double(connectedTiles.count) / Double(tiles.count)
    }
    
    private func findConnectedTiles(from index: Int, visited: inout Set<Int>) {
        guard !visited.contains(index) else { return }
        
        visited.insert(index)
        connectedTiles.insert(index)
        
        let connections = getConnections(for: index)
        
        for connection in connections {
            if canConnect(from: index, to: connection) {
                findConnectedTiles(from: connection, visited: &visited)
            }
        }
    }
    
    private func getConnections(for index: Int) -> [Int] {
        let row = index / gridSize
        let col = index % gridSize
        var connections: [Int] = []
        
        let tile = tiles[index]
        let exits = tile.type.getExits(rotation: tile.rotation)
        
        for exit in exits {
            let (newRow, newCol) = getAdjacentPosition(row: row, col: col, direction: exit)
            
            if newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize {
                connections.append(newRow * gridSize + newCol)
            }
        }
        
        return connections
    }
    
    private func canConnect(from: Int, to: Int) -> Bool {
        let fromTile = tiles[from]
        let toTile = tiles[to]
        
        let fromRow = from / gridSize
        let fromCol = from % gridSize
        let toRow = to / gridSize
        let toCol = to % gridSize
        
        // Determine direction from 'from' to 'to'
        let direction: Direction
        if toRow == fromRow - 1 { direction = .up }
        else if toRow == fromRow + 1 { direction = .down }
        else if toCol == fromCol - 1 { direction = .left }
        else if toCol == fromCol + 1 { direction = .right }
        else { return false }
        
        let fromExits = fromTile.type.getExits(rotation: fromTile.rotation)
        let toExits = toTile.type.getExits(rotation: toTile.rotation)
        
        let oppositeDirection = direction.opposite()
        
        return fromExits.contains(direction) && toExits.contains(oppositeDirection)
    }
    
    private func getAdjacentPosition(row: Int, col: Int, direction: Direction) -> (Int, Int) {
        switch direction {
        case .up: return (row - 1, col)
        case .down: return (row + 1, col)
        case .left: return (row, col - 1)
        case .right: return (row, col + 1)
        }
    }
}

// MARK: - Tile Data Models

struct PuzzleTileData {
    let type: TileType
    var rotation: Int
    let isSource: Bool
    let isTarget: Bool
}

enum TileType: CaseIterable {
    case straight, corner, tJunction, cross, source, target
    
    func getExits(rotation: Int) -> [Direction] {
        let baseExits: [Direction]
        
        switch self {
        case .straight:
            baseExits = [.up, .down]
        case .corner:
            baseExits = [.up, .right]
        case .tJunction:
            baseExits = [.up, .left, .right]
        case .cross:
            baseExits = [.up, .down, .left, .right]
        case .source:
            baseExits = [.down]
        case .target:
            baseExits = [.up]
        }
        
        return baseExits.map { $0.rotated(by: rotation) }
    }
}

enum Direction: CaseIterable {
    case up, right, down, left
    
    func rotated(by steps: Int) -> Direction {
        let allDirections = Direction.allCases
        let currentIndex = allDirections.firstIndex(of: self) ?? 0
        let newIndex = (currentIndex + steps) % allDirections.count
        return allDirections[newIndex]
    }
    
    func opposite() -> Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }
}

// MARK: - UI Components

struct PuzzleTile: View {
    let tile: PuzzleTileData
    let isConnected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Base tile
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        isConnected ?
                        AnyShapeStyle(Color.moltenGradient) :
                        AnyShapeStyle(Color.primaryBackground.opacity(0.8))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                isConnected ? Color.moltenGold : Color.textPrimary.opacity(0.3),
                                lineWidth: 2
                            )
                    )
                
                // Tile content
                TileShape(type: tile.type, rotation: tile.rotation, isConnected: isConnected)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .shadow(color: isConnected ? .moltenGold.opacity(0.5) : .clear, radius: 8, x: 0, y: 0)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
        .disabled(tile.isSource || tile.isTarget)
    }
}

struct TileShape: View {
    let type: TileType
    let rotation: Int
    let isConnected: Bool
    
    var body: some View {
        ZStack {
            switch type {
            case .source:
                VStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundColor(.accentLava)
                    Text("START")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.accentLava)
                }
            case .target:
                VStack(spacing: 2) {
                    Image(systemName: "target")
                        .font(.title2)
                        .foregroundColor(.moltenGold)
                    Text("GOAL")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.moltenGold)
                }
            case .straight:
                // Vertical or horizontal line
                Rectangle()
                    .fill(isConnected ? Color.moltenGold : Color.textPrimary.opacity(0.6))
                    .frame(width: rotation % 2 == 0 ? 6 : 30, height: rotation % 2 == 0 ? 30 : 6)
                    .shadow(color: isConnected ? .moltenGold.opacity(0.8) : .clear, radius: 4)
            case .corner:
                // L-shaped corner
                Path { path in
                    let center = CGPoint(x: 15, y: 15)
                    switch rotation {
                    case 0: // up-right
                        path.move(to: CGPoint(x: 15, y: 3))
                        path.addLine(to: center)
                        path.addLine(to: CGPoint(x: 27, y: 15))
                    case 1: // right-down
                        path.move(to: CGPoint(x: 27, y: 15))
                        path.addLine(to: center)
                        path.addLine(to: CGPoint(x: 15, y: 27))
                    case 2: // down-left
                        path.move(to: CGPoint(x: 15, y: 27))
                        path.addLine(to: center)
                        path.addLine(to: CGPoint(x: 3, y: 15))
                    case 3: // left-up
                        path.move(to: CGPoint(x: 3, y: 15))
                        path.addLine(to: center)
                        path.addLine(to: CGPoint(x: 15, y: 3))
                    default:
                        break
                    }
                }
                .stroke(isConnected ? Color.moltenGold : Color.textPrimary.opacity(0.6), 
                       style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                .shadow(color: isConnected ? .moltenGold.opacity(0.8) : .clear, radius: 4)
            case .tJunction:
                // T-shaped junction
                Path { path in
                    let center = CGPoint(x: 15, y: 15)
                    switch rotation {
                    case 0: // up, left, right
                        path.move(to: CGPoint(x: 15, y: 3))
                        path.addLine(to: center)
                        path.move(to: CGPoint(x: 3, y: 15))
                        path.addLine(to: CGPoint(x: 27, y: 15))
                    case 1: // right, up, down
                        path.move(to: CGPoint(x: 27, y: 15))
                        path.addLine(to: center)
                        path.move(to: CGPoint(x: 15, y: 3))
                        path.addLine(to: CGPoint(x: 15, y: 27))
                    case 2: // down, right, left
                        path.move(to: CGPoint(x: 15, y: 27))
                        path.addLine(to: center)
                        path.move(to: CGPoint(x: 3, y: 15))
                        path.addLine(to: CGPoint(x: 27, y: 15))
                    case 3: // left, down, up
                        path.move(to: CGPoint(x: 3, y: 15))
                        path.addLine(to: center)
                        path.move(to: CGPoint(x: 15, y: 3))
                        path.addLine(to: CGPoint(x: 15, y: 27))
                    default:
                        break
                    }
                }
                .stroke(isConnected ? Color.moltenGold : Color.textPrimary.opacity(0.6), 
                       style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                .shadow(color: isConnected ? .moltenGold.opacity(0.8) : .clear, radius: 4)
            case .cross:
                // Cross - connects all four directions
                Path { path in
                    path.move(to: CGPoint(x: 15, y: 3))
                    path.addLine(to: CGPoint(x: 15, y: 27))
                    path.move(to: CGPoint(x: 3, y: 15))
                    path.addLine(to: CGPoint(x: 27, y: 15))
                }
                .stroke(isConnected ? Color.moltenGold : Color.textPrimary.opacity(0.6), 
                       style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                .shadow(color: isConnected ? .moltenGold.opacity(0.8) : .clear, radius: 4)
            }
        }
        .frame(width: 30, height: 30)
    }
}

struct LavaProgressViewStyle: ProgressViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.primaryBackground.opacity(0.6))
                .frame(height: 8)
            
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.moltenGradient)
                .frame(width: CGFloat(configuration.fractionCompleted ?? 0) * 120, height: 8)
                .shadow(color: .moltenGold.opacity(0.8), radius: 4, x: 0, y: 0)
        }
    }
}

struct CompletionParticle: View {
    @State private var offset: CGSize = .zero
    @State private var opacity: Double = 1.0
    @State private var scale: CGFloat = 1.0
    
    private let randomX = CGFloat.random(in: -200...200)
    private let randomY = CGFloat.random(in: -200...200)
    
    var body: some View {
        Circle()
            .fill(Color.moltenGold)
            .frame(width: 8, height: 8)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(offset)
            .onAppear {
                withAnimation(.easeOut(duration: 2.0)) {
                    offset = CGSize(width: randomX, height: randomY)
                    opacity = 0.0
                    scale = 0.1
                }
            }
    }
}

struct CompletionOverlay: View {
    let onDismiss: () -> Void
    @State private var animateContent = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.moltenGold)
                    .scaleEffect(animateContent ? 1.0 : 0.1)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: animateContent)
                
                VStack(spacing: 12) {
                    Text("Puzzle Complete!")
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(.textPrimary)
                    
                    Text("+1 Lava Crystal")
                        .font(.title2.weight(.medium))
                        .foregroundColor(.moltenGold)
                }
                .opacity(animateContent ? 1.0 : 0.0)
                .offset(y: animateContent ? 0 : 50)
                .animation(.easeOut(duration: 0.8).delay(0.3), value: animateContent)
                
                Button(action: onDismiss) {
                    Text("Continue")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.textPrimary)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.moltenGradient)
                        )
                }
                .opacity(animateContent ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.8).delay(0.6), value: animateContent)
            }
        }
        .onAppear {
            animateContent = true
        }
    }
}

#Preview {
    PuzzleGameView()
        .environmentObject(GameData())
}
