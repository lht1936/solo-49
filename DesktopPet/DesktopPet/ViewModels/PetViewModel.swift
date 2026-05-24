import Foundation
import SceneKit
import SwiftUI

class PetViewModel: ObservableObject {
    @Published var scene: SCNScene
    @Published var petNode: SCNNode
    @Published var bodyNode: SCNNode
    @Published var headNode: SCNNode
    @Published var leftEarNode: SCNNode
    @Published var rightEarNode: SCNNode
    @Published var tailNode: SCNNode
    @Published var leftEyeNode: SCNNode
    @Published var rightEyeNode: SCNNode
    
    private var animationTimer: Timer?
    private var walkTimer: Timer?
    
    private let piOver3: CGFloat = .pi / 3
    private let piOver4: CGFloat = .pi / 4
    private let piOver6: CGFloat = .pi / 6
    
    init() {
        scene = SCNScene()
        
        petNode = SCNNode()
        bodyNode = SCNNode()
        headNode = SCNNode()
        leftEarNode = SCNNode()
        rightEarNode = SCNNode()
        tailNode = SCNNode()
        leftEyeNode = SCNNode()
        rightEyeNode = SCNNode()
        
        setupScene()
        setupPet()
        setupLights()
        setupCamera()
        startIdleAnimation()
    }
    
    private func setupScene() {
        scene.background.contents = NSColor.clear
    }
    
    private func setupLights() {
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.color = NSColor(white: 0.7, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLight)
        
        let directionalLight = SCNNode()
        directionalLight.light = SCNLight()
        directionalLight.light?.type = .directional
        directionalLight.light?.color = NSColor(white: 0.9, alpha: 1.0)
        directionalLight.position = SCNVector3(x: 5, y: 5, z: 5)
        directionalLight.eulerAngles = SCNVector3(x: -piOver4, y: piOver4, z: 0)
        scene.rootNode.addChildNode(directionalLight)
    }
    
    private func setupCamera() {
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.usesOrthographicProjection = true
        cameraNode.camera?.orthographicScale = 3.0
        cameraNode.position = SCNVector3(x: 0, y: 0, z: 10)
        scene.rootNode.addChildNode(cameraNode)
    }
    
    private func setupPet() {
        let bodyGeometry = SCNSphere(radius: 1.0)
        bodyGeometry.materials.first?.diffuse.contents = NSColor.systemOrange
        bodyNode.geometry = bodyGeometry
        bodyNode.position = SCNVector3(x: 0, y: 0, z: 0)
        petNode.addChildNode(bodyNode)
        
        let headGeometry = SCNSphere(radius: 0.65)
        headGeometry.materials.first?.diffuse.contents = NSColor.systemOrange
        headNode.geometry = headGeometry
        headNode.position = SCNVector3(x: 0, y: 1.2, z: 0)
        petNode.addChildNode(headNode)
        
        let earGeometry = SCNPyramid(width: 0.3, height: 0.5, length: 0.3)
        earGeometry.materials.first?.diffuse.contents = NSColor.systemOrange
        
        leftEarNode.geometry = earGeometry
        leftEarNode.position = SCNVector3(x: -0.4, y: 1.7, z: 0)
        leftEarNode.eulerAngles = SCNVector3(x: 0, y: 0, z: -piOver6)
        petNode.addChildNode(leftEarNode)
        
        rightEarNode.geometry = earGeometry.copy() as? SCNGeometry
        rightEarNode.geometry?.materials.first?.diffuse.contents = NSColor.systemOrange
        rightEarNode.position = SCNVector3(x: 0.4, y: 1.7, z: 0)
        rightEarNode.eulerAngles = SCNVector3(x: 0, y: 0, z: piOver6)
        petNode.addChildNode(rightEarNode)
        
        let eyeGeometry = SCNSphere(radius: 0.1)
        eyeGeometry.materials.first?.diffuse.contents = NSColor.black
        
        leftEyeNode.geometry = eyeGeometry
        leftEyeNode.position = SCNVector3(x: -0.25, y: 1.3, z: 0.55)
        petNode.addChildNode(leftEyeNode)
        
        rightEyeNode.geometry = eyeGeometry.copy() as? SCNGeometry
        rightEyeNode.geometry?.materials.first?.diffuse.contents = NSColor.black
        rightEyeNode.position = SCNVector3(x: 0.25, y: 1.3, z: 0.55)
        petNode.addChildNode(rightEyeNode)
        
        let noseGeometry = SCNSphere(radius: 0.08)
        noseGeometry.materials.first?.diffuse.contents = NSColor.systemPink
        let noseNode = SCNNode(geometry: noseGeometry)
        noseNode.position = SCNVector3(x: 0, y: 1.05, z: 0.6)
        petNode.addChildNode(noseNode)
        
        let tailGeometry = SCNCylinder(radius: 0.1, height: 0.8)
        tailGeometry.materials.first?.diffuse.contents = NSColor.systemOrange
        tailNode.geometry = tailGeometry
        tailNode.position = SCNVector3(x: 0, y: -0.3, z: -0.9)
        tailNode.eulerAngles = SCNVector3(x: piOver3, y: 0, z: 0)
        petNode.addChildNode(tailNode)
        
        let pawGeometry = SCNSphere(radius: 0.2)
        pawGeometry.materials.first?.diffuse.contents = NSColor.systemOrange
        
        let frontLeftPaw = SCNNode(geometry: pawGeometry)
        frontLeftPaw.position = SCNVector3(x: -0.5, y: -0.8, z: 0.5)
        petNode.addChildNode(frontLeftPaw)
        
        let frontRightPaw = SCNNode(geometry: pawGeometry.copy() as? SCNGeometry)
        frontRightPaw.geometry?.materials.first?.diffuse.contents = NSColor.systemOrange
        frontRightPaw.position = SCNVector3(x: 0.5, y: -0.8, z: 0.5)
        petNode.addChildNode(frontRightPaw)
        
        let backLeftPaw = SCNNode(geometry: pawGeometry.copy() as? SCNGeometry)
        backLeftPaw.geometry?.materials.first?.diffuse.contents = NSColor.systemOrange
        backLeftPaw.position = SCNVector3(x: -0.5, y: -0.8, z: -0.5)
        petNode.addChildNode(backLeftPaw)
        
        let backRightPaw = SCNNode(geometry: pawGeometry.copy() as? SCNGeometry)
        backRightPaw.geometry?.materials.first?.diffuse.contents = NSColor.systemOrange
        backRightPaw.position = SCNVector3(x: 0.5, y: -0.8, z: -0.5)
        petNode.addChildNode(backRightPaw)
        
        scene.rootNode.addChildNode(petNode)
    }
    
    private func startIdleAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateIdleAnimation()
        }
    }
    
    private func updateIdleAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        let breathe = sin(cgTime * 2) * 0.05 + 1.0
        bodyNode.scale = SCNVector3(x: 1.0, y: breathe, z: 1.0)
        
        let tailAngle = piOver3 + sin(cgTime * 3) * 0.2
        tailNode.eulerAngles.x = tailAngle
        
        let headAngle = sin(cgTime * 0.8) * 0.1
        headNode.eulerAngles.y = headAngle
    }
    
    func updateBehavior(_ behavior: PetBehavior) {
        stopAllAnimations()
        
        switch behavior {
        case .idle:
            startIdleAnimation()
            resetEyes()
        case .walking:
            startWalkAnimation()
        case .sleeping:
            startSleepAnimation()
        case .eating:
            startEatAnimation()
        case .seekingAttention:
            startSeekAttentionAnimation()
        case .beingPet:
            startBeingPetAnimation()
        case .happy:
            startHappyAnimation()
        }
    }
    
    private func stopAllAnimations() {
        petNode.removeAllAnimations()
        bodyNode.removeAllAnimations()
        headNode.removeAllAnimations()
        tailNode.removeAllAnimations()
    }
    
    private func startWalkAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.5
        
        bodyNode.position.y = sin(cgTime * 8) * 0.1
        headNode.eulerAngles.x = -0.1
        
        SCNTransaction.commit()
        
        let tailAngle = piOver4 + sin(cgTime * 6) * 0.3
        tailNode.eulerAngles.x = tailAngle
    }
    
    private func startSleepAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 1.0
        
        petNode.position.y = -0.3
        petNode.eulerAngles.x = -piOver6
        
        SCNTransaction.commit()
        
        let breathe = sin(cgTime * 1.5) * 0.08 + 1.0
        bodyNode.scale = SCNVector3(x: 1.0, y: breathe, z: 1.0)
        
        closeEyes()
    }
    
    private func startEatAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        headNode.eulerAngles.x = sin(cgTime * 10) * 0.2 - 0.3
        bodyNode.scale.y = sin(cgTime * 5) * 0.05 + 1.0
    }
    
    private func startSeekAttentionAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        petNode.position.y = sin(cgTime * 4) * 0.2
        headNode.eulerAngles.y = sin(cgTime * 3) * 0.3
        
        let tailAngle = piOver3 + sin(cgTime * 8) * 0.4
        tailNode.eulerAngles.x = tailAngle
    }
    
    private func startBeingPetAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        petNode.position.y = sin(cgTime * 3) * 0.15
        headNode.eulerAngles.z = sin(cgTime * 2) * 0.2
        
        let tailAngle = piOver3 + sin(cgTime * 6) * 0.5
        tailNode.eulerAngles.x = tailAngle
        
        blinkEyes()
    }
    
    private func startHappyAnimation() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        
        petNode.position.y = sin(cgTime * 5) * 0.3
        
        let tailAngle = piOver3 + sin(cgTime * 10) * 0.5
        tailNode.eulerAngles.x = tailAngle
        
        headNode.eulerAngles.y = sin(cgTime * 4) * 0.2
    }
    
    private func closeEyes() {
        leftEyeNode.scale = SCNVector3(x: 1.0, y: 0.1, z: 1.0)
        rightEyeNode.scale = SCNVector3(x: 1.0, y: 0.1, z: 1.0)
    }
    
    private func resetEyes() {
        leftEyeNode.scale = SCNVector3(x: 1.0, y: 1.0, z: 1.0)
        rightEyeNode.scale = SCNVector3(x: 1.0, y: 1.0, z: 1.0)
    }
    
    private func blinkEyes() {
        let time = Date().timeIntervalSinceReferenceDate
        let cgTime = CGFloat(time)
        let blink: CGFloat = sin(cgTime * 8) > 0.95 ? 0.1 : 1.0
        leftEyeNode.scale.y = blink
        rightEyeNode.scale.y = blink
    }
    
    func updateAppearance(color: NSColor, scale: CGFloat, earAngle: CGFloat) {
        bodyNode.geometry?.materials.first?.diffuse.contents = color
        headNode.geometry?.materials.first?.diffuse.contents = color
        
        petNode.scale = SCNVector3(x: scale, y: scale, z: scale)
        
        leftEarNode.eulerAngles.z = -piOver6 + earAngle
        rightEarNode.eulerAngles.z = piOver6 - earAngle
    }
    
    deinit {
        animationTimer?.invalidate()
        walkTimer?.invalidate()
    }
}
