import Foundation
import Combine

class TimerModel: ObservableObject {
    @Published var timeRemaining: TimeInterval = 10.0
    @Published var isRunning: Bool = false

    private var startTime: Date?
    private var timerCancellable: AnyCancellable?
    private let timerDuration: TimeInterval = 10.0

    var onCompletion: (() -> Void)?

    func startTimer() {
        guard !isRunning else { return }

        isRunning = true
        startTime = Date()
        timeRemaining = timerDuration

        timerCancellable = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateTimer()
            }
    }

    func stopTimer() {
        isRunning = false
        timerCancellable?.cancel()
        timerCancellable = nil
        startTime = nil
        timeRemaining = timerDuration
    }

    func resetTimer() {
        stopTimer()
        timeRemaining = timerDuration
    }

    private func updateTimer() {
        guard let startTime = startTime else {
            stopTimer()
            return
        }

        let elapsed = Date().timeIntervalSince(startTime)
        timeRemaining = max(0, timerDuration - elapsed)

        if timeRemaining <= 0 {
            isRunning = false
            timerCancellable?.cancel()
            timerCancellable = nil
            onCompletion?()
        }
    }

    var timeFormatted: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
