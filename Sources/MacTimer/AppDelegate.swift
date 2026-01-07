import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var timerModel = TimerModel()
    private var flashService = ScreenFlashService()
    private var hotkeyManager = GlobalHotkeyManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "Timer")
            button.action = #selector(togglePopover)
            button.target = self
        }

        popover = NSPopover()
        popover?.contentSize = NSSize(width: 200, height: 150)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: MenuBarView(timerModel: timerModel))

        timerModel.onCompletion = { [weak self] in
            Task { @MainActor in
                self?.flashService.showFlash()
            }
        }

        hotkeyManager.registerHotkey { [weak self] in
            self?.timerModel.resetTimer()
        }
    }

    @MainActor @objc func togglePopover() {
        guard let button = statusItem?.button else { return }

        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotkeyManager.unregisterHotkey()
    }
}
