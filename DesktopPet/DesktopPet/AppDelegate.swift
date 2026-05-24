import Foundation
import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarController: StatusBarController!
    var floatingWindowView: FloatingWindowView!
    private var hostingWindow: NSWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        statusBarController = StatusBarController()
        
        floatingWindowView = FloatingWindowView()
        
        setupObservers()
    }
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(
            forName: .togglePetVisibility,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.togglePetVisibility()
        }
    }
    
    private func togglePetVisibility() {
        if let window = NSApp.windows.first(where: { $0 is FloatingPanel }) {
            if window.isVisible {
                window.orderOut(nil)
            } else {
                window.makeKeyAndOrderFront(nil)
            }
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
    }
}
