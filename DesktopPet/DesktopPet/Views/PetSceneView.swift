import SwiftUI
import SceneKit

struct PetSceneView: View {
    @ObservedObject var petModel: PetModel
    @StateObject private var sceneViewModel = PetViewModel()
    @State private var isDragging = false
    @State private var dragLocation: CGPoint = .zero
    
    var body: some View {
        SceneView(
            scene: sceneViewModel.scene,
            pointOfView: nil,
            options: [.allowsCameraControl, .autoenablesDefaultLighting],
            preferredFramesPerSecond: 60
        )
        .background(Color.clear)
        .onAppear {
            sceneViewModel.updateBehavior(petModel.behavior)
            sceneViewModel.updateAppearance(
                color: petModel.bodyColor,
                scale: petModel.scale,
                earAngle: petModel.earAngle
            )
        }
        .onChange(of: petModel.behavior) { _, newBehavior in
            sceneViewModel.updateBehavior(newBehavior)
        }
        .onChange(of: petModel.bodyColor) { _, newColor in
            sceneViewModel.updateAppearance(
                color: newColor,
                scale: petModel.scale,
                earAngle: petModel.earAngle
            )
        }
        .onChange(of: petModel.scale) { _, newScale in
            sceneViewModel.updateAppearance(
                color: petModel.bodyColor,
                scale: newScale,
                earAngle: petModel.earAngle
            )
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if !isDragging {
                        isDragging = true
                        petModel.pet()
                    }
                    dragLocation = value.location
                }
                .onEnded { _ in
                    isDragging = false
                }
        )
        .contextMenu {
            Button(action: {
                petModel.feed()
            }) {
                Label("喂食 🍖", systemImage: "fork.knife")
            }
            
            Button(action: {
                petModel.pet()
            }) {
                Label("抚摸 🤚", systemImage: "hand.wave")
            }
            
            Divider()
            
            if petModel.behavior == .sleeping {
                Button(action: {
                    petModel.wakeUp()
                }) {
                    Label("叫醒 ⏰", systemImage: "alarm.waves.left.and.right")
                }
            } else {
                Button(action: {
                    petModel.sleep()
                }) {
                    Label("让它睡觉 💤", systemImage: "moon.zzz")
                }
            }
        }
    }
}
