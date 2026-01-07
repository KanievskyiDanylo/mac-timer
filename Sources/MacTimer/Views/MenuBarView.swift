import SwiftUI

struct MenuBarView: View {
    @ObservedObject var timerModel: TimerModel

    var body: some View {
        VStack(spacing: 16) {
            Text(timerModel.timeFormatted)
                .font(.system(size: 48, weight: .bold, design: .monospaced))
                .padding()

            HStack(spacing: 12) {
                if timerModel.isRunning {
                    Button("Stop") {
                        timerModel.stopTimer()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Button("Start") {
                        timerModel.startTimer()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
            }
        }
        .padding()
        .frame(width: 200)
    }
}
