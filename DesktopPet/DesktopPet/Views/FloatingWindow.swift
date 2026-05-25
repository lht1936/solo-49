import SwiftUI
import AppKit

class FloatingPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        
        self.isFloatingPanel = true
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.ignoresMouseEvents = false
        self.isMovableByWindowBackground = true
    }
    
    override var canBecomeKey: Bool {
        return true
    }
    
    override var canBecomeMain: Bool {
        return true
    }
}

struct PetContentView: View {
    @ObservedObject var petModel: PetModel
    let window: FloatingPanel
    @State private var currentPosition: NSPoint = .zero
    @State private var targetPosition: NSPoint = .zero
    @State private var isWalking = false
    
    var body: some View {
        PetSceneView(petModel: petModel)
            .frame(width: 180, height: 180)
            .onAppear {
                setupInitialPosition()
                startWalkingBehavior()
            }
            .overlay(alignment: .topTrailing) {
                VStack(alignment: .trailing, spacing: 4) {
                    StatusBadge(icon: "❤️", value: Int(petModel.stats.affection))
                    StatusBadge(icon: "🍖", value: Int(petModel.stats.hunger))
                    StatusBadge(icon: "⚡", value: Int(petModel.stats.energy))
                    StatusBadge(icon: "😊", value: Int(petModel.stats.happiness))
                }
                .padding(8)
            }
            .overlay(alignment: .bottom) {
                Text(moodEmoji)
                    .font(.title2)
                    .padding(.bottom, 8)
            }
    }
    
    private var moodEmoji: String {
        switch petModel.mood {
        case .happy: return "😸"
        case .sad: return "😿"
        case .sleepy: return "😴"
        case .hungry: return "😋"
        case .neutral: return "🐱"
        }
    }
    
    private func setupInitialPosition() {
        let frame = window.frame
        currentPosition = NSPoint(x: frame.origin.x, y: frame.origin.y)
        targetPosition = currentPosition
    }
    
    private func startWalkingBehavior() {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            DispatchQueue.main.async {
                updatePosition()
            }
        }
        
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            DispatchQueue.main.async {
                decideNextTarget()
            }
        }
    }
    
    private func updatePosition() {
        guard isWalking else { return }
        
        let dx = targetPosition.x - currentPosition.x
        let dy = targetPosition.y - currentPosition.y
        let distance = sqrt(dx * dx + dy * dy)
        
        if distance < 3 {
            isWalking = false
            petModel.behavior = .idle
            return
        }
        
        let speed: CGFloat = 2.0
        let moveX = (dx / distance) * speed
        let moveY = (dy / distance) * speed
        
        currentPosition.x += moveX
        currentPosition.y += moveY
        
        window.setFrameOrigin(currentPosition)
    }
    
    private func decideNextTarget() {
        guard petModel.behavior == .idle || petModel.behavior == .walking else { return }
        guard petModel.behavior != .sleeping && petModel.behavior != .eating else { return }
        
        let shouldWalk = Bool.random()
        
        if shouldWalk {
            petModel.behavior = .walking
            isWalking = true
            
            let screenSize = NSScreen.main?.frame.size ?? NSSize(width: 1920, height: 1080)
            let windowSize: CGFloat = 180
            let dockHeight: CGFloat = 80
            
            let random = Int.random(in: 0...10)
            
            switch random {
            case 0...7:
                targetPosition = NSPoint(
                    x: CGFloat.random(in: 0...screenSize.width - windowSize),
                    y: dockHeight
                )
            case 8:
                targetPosition = NSPoint(
                    x: 10,
                    y: CGFloat.random(in: dockHeight...dockHeight + 100)
                )
            case 9:
                targetPosition = NSPoint(
                    x: screenSize.width - windowSize - 10,
                    y: CGFloat.random(in: dockHeight...dockHeight + 100)
                )
            default:
                targetPosition = NSPoint(
                    x: CGFloat.random(in: 0...screenSize.width - windowSize),
                    y: screenSize.height - windowSize - 10
                )
            }
        }
    }
}

struct StatusBadge: View {
    let icon: String
    let value: Int
    
    var body: some View {
        HStack(spacing: 2) {
            Text(icon)
                .font(.system(size: 10))
            Text("\(value)")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color.black.opacity(0.5))
        .cornerRadius(8)
    }
}
