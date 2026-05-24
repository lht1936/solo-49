import Foundation
import SwiftUI
import SceneKit

enum PetBehavior: String, CaseIterable {
    case idle
    case walking
    case sleeping
    case eating
    case seekingAttention
    case beingPet
    case happy
}

enum PetMood: String, CaseIterable {
    case neutral
    case happy
    case sad
    case sleepy
    case hungry
}

struct PetStats {
    var affection: Double
    var hunger: Double
    var energy: Double
    var happiness: Double
    
    static let `default` = PetStats(affection: 50, hunger: 50, energy: 80, happiness: 50)
}

class PetModel: ObservableObject {
    @Published var behavior: PetBehavior = .idle
    @Published var mood: PetMood = .neutral
    @Published var stats: PetStats = .default
    @Published var position: CGPoint = .zero
    @Published var isMoving = false
    @Published var scale: CGFloat = 1.0
    @Published var bodyColor: NSColor = .orange
    @Published var earAngle: CGFloat = 0
    
    private var lastUpdate = Date()
    private var behaviorTimer: Timer?
    
    init() {
        startStatsDecay()
        startBehaviorCycle()
    }
    
    private func startStatsDecay() {
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.stats.hunger = max(0, self.stats.hunger - 2)
                self.stats.energy = max(0, self.stats.energy - 1)
                self.stats.happiness = max(0, self.stats.happiness - 1)
                self.updateMood()
                self.updateAppearance()
            }
        }
    }
    
    private func startBehaviorCycle() {
        Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.decideNextBehavior()
            }
        }
    }
    
    private func decideNextBehavior() {
        guard behavior != .beingPet && behavior != .eating else { return }
        
        let behaviors: [PetBehavior]
        
        if stats.hunger < 20 {
            behaviors = [.seekingAttention, .idle]
        } else if stats.energy < 20 {
            behaviors = [.sleeping, .idle]
        } else if stats.happiness < 30 {
            behaviors = [.seekingAttention, .walking, .idle]
        } else {
            behaviors = [.idle, .walking, .idle, .walking, .idle]
        }
        
        behavior = behaviors.randomElement() ?? .idle
        
        if behavior == .sleeping {
            isMoving = false
        }
    }
    
    private func updateMood() {
        if stats.energy < 20 {
            mood = .sleepy
        } else if stats.hunger < 25 {
            mood = .hungry
        } else if stats.happiness > 70 && stats.affection > 70 {
            mood = .happy
        } else if stats.happiness < 30 {
            mood = .sad
        } else {
            mood = .neutral
        }
    }
    
    private func updateAppearance() {
        withAnimation(.easeInOut(duration: 0.5)) {
            if stats.affection > 80 {
                scale = 1.1
                bodyColor = .systemYellow
            } else if stats.affection > 50 {
                scale = 1.05
                bodyColor = .orange
            } else {
                scale = 1.0
                bodyColor = .systemOrange
            }
            
            earAngle = mood == .happy ? 0.3 : (mood == .sad ? -0.3 : 0)
        }
    }
    
    func pet() {
        guard behavior != .sleeping else { return }
        
        behavior = .beingPet
        stats.happiness = min(100, stats.happiness + 10)
        stats.affection = min(100, stats.affection + 3)
        updateMood()
        updateAppearance()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.behavior = .happy
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self?.decideNextBehavior()
            }
        }
    }
    
    func feed() {
        behavior = .eating
        stats.hunger = min(100, stats.hunger + 30)
        stats.happiness = min(100, stats.happiness + 5)
        stats.affection = min(100, stats.affection + 2)
        updateMood()
        updateAppearance()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.decideNextBehavior()
        }
    }
    
    func sleep() {
        behavior = .sleeping
        stats.energy = min(100, stats.energy + 20)
        updateMood()
    }
    
    func wakeUp() {
        decideNextBehavior()
    }
}
