import AppKit

@MainActor
class ScreenFlashService {
    private var flashWindows: [ScreenFlashWindow] = []

    func showFlash() {
        guard flashWindows.isEmpty else { return }

        for screen in NSScreen.screens {
            let flashWindow = ScreenFlashWindow(for: screen)
            flashWindow.orderFrontRegardless()
            flashWindows.append(flashWindow)
        }

        Task {
            try? await Task.sleep(nanoseconds: 10_000_000_000)
            hideFlash()
        }
    }

    private func hideFlash() {
        for window in flashWindows {
            window.close()
        }
        flashWindows.removeAll()
    }
}
