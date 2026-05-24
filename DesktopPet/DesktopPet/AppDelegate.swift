import Foundation
import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarController: StatusBarController!
    var floatingPanel: FloatingPanel!
    var petViewModel: PetModel!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        petViewModel = PetModel()
        statusBarController = StatusBarController()
        
        setupFloatingWindow()
        setupObservers()
    }
    
    private func setupFloatingWindow() {
        let screenSize = NSScreen.main?.frame.size ?? NSSize(width: 1920, height: 1080)
        let windowSize = NSSize(width: 180, height: 180)
        let initialX = (screenSize.width - windowSize.width) / 2
        let initialY: CGFloat = 80
        
        floatingPanel = FloatingPanel(
            contentRect: NSRect(
                x: initialX,
                y: initialY,
                width: windowSize.width,
                height: windowSize.height
            )
        )
        
        let contentView = PetContentView(petModel: petViewModel, window: floatingPanel)
        let hostingView = NSHostingView(rootView: contentView)
        floatingPanel.contentView = hostingView
        
        floatingPanel.makeKeyAndOrderFront(nil as NSApplication?)
        floatingPanel.orderFrontRegardless()
    }
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(
            forName: .togglePetVisibility,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.togglePetVisibility()
        }
        
        NotificationCenter.default.addObserver(
            forName: .feedPet,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.petViewModel.feed()
        }
        
        NotificationCenter.default.addObserver(
            forName: .petPet,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.petViewModel.pet()
        }
    }
    
    private func togglePetVisibility() {
        if floatingPanel.isVisible {
            floatingPanel.orderOut(nil)
        } else {
            floatingPanel.makeKeyAndOrderFront(nil as NSApplication?)
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
    }
}
