import AppKit
import SwiftUI

class ScreenFlashWindow: NSWindow {
    init(for screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        self.level = .screenSaver
        self.backgroundColor = .clear
        self.isOpaque = false
        self.ignoresMouseEvents = true
        self.hasShadow = false
        self.collectionBehavior = [.canJoinAllSpaces, .stationary]
        self.setFrame(screen.frame, display: true)

        let borderView = BorderView()
        let hostingView = NSHostingView(rootView: borderView)
        hostingView.frame = self.contentView!.bounds
        hostingView.autoresizingMask = [.width, .height]
        self.contentView?.addSubview(hostingView)
    }
}

struct BorderView: View {
    @State private var flashColor: Color = .red
    @State private var opacity: Double = 1.0
    @State private var currentIndex = 0

    var body: some View {
        Rectangle()
            .stroke(flashColor, lineWidth: 10)
            .opacity(opacity)
            .task {
                await startAnimation()
            }
    }

    private func startAnimation() async {
        let colors: [Color] = [.red, .orange, .yellow]

        for _ in 0..<(colors.count * 11) {
            withAnimation(.easeInOut(duration: 0.2)) {
                flashColor = colors[currentIndex % colors.count]
                opacity = opacity == 1.0 ? 0.7 : 1.0
            }
            currentIndex += 1

            try? await Task.sleep(nanoseconds: 300_000_000)
        }
    }
}
