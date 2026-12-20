// NarosmaApp.swift
// Entry point. One window that shows the self-check (Resources/Web/index.html) in a web view.

import SwiftUI

@main
struct NarosmaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Window("Narosma", id: "main") {
            WebContainer()
                .frame(minWidth: 720, minHeight: 600)
        }
        .defaultSize(width: 1100, height: 820)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .printItem) {
                Button("Plan drucken oder als PDF sichern …") { WebController.shared.printPlan() }
                    .keyboardShortcut("p")
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
