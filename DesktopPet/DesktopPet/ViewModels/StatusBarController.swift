import AppKit
import SwiftUI

class StatusBarController: NSObject {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    
    override init() {
        super.init()
        setupStatusBar()
    }
    
    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "pawprint.fill", accessibilityDescription: "Desktop Pet")
            button.imagePosition = .imageLeading
            button.action = #selector(togglePopover)
            button.target = self
        }
        
        popover = NSPopover()
        popover.contentSize = NSSize(width: 200, height: 150)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: StatusMenuView())
    }
    
    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }
}

struct StatusMenuView: View {
    @State private var isPetVisible = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🐱 桌面宠物")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .center)
            
            Divider()
            
            Button(action: {
                NotificationCenter.default.post(name: .togglePetVisibility, object: nil)
                isPetVisible.toggle()
            }) {
                Label(isPetVisible ? "隐藏宠物" : "显示宠物", systemImage: isPetVisible ? "eye.slash" : "eye")
            }
            .buttonStyle(.plain)
            
            Button(action: {
                NotificationCenter.default.post(name: .feedPet, object: nil)
            }) {
                Label("喂食 🍖", systemImage: "fork.knife")
            }
            .buttonStyle(.plain)
            
            Button(action: {
                NotificationCenter.default.post(name: .petPet, object: nil)
            }) {
                Label("抚摸 🤚", systemImage: "hand.wave")
            }
            .buttonStyle(.plain)
            
            Divider()
            
            Button(action: {
                NSApplication.shared.terminate(nil)
            }) {
                Label("退出", systemImage: "power")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(width: 200)
    }
}

extension Notification.Name {
    static let togglePetVisibility = Notification.Name("togglePetVisibility")
    static let feedPet = Notification.Name("feedPet")
    static let petPet = Notification.Name("petPet")
}
