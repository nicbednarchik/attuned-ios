import SwiftUI

enum Phase: String {
    case idle = "READY"
    case focus = "FOCUS"
    case rest = "BREAK"
}

class TimerVM: ObservableObject {
    @Published var mode: StudyMode = .recall
    @Published var focusMin: Int = 25
    @Published var breakMin: Int = 5
    @Published var phase: Phase = .idle
    @Published var secs: Int = 0
    @Published var cycle: Int = 0
    @Published var paused = false
    @Published var showFeedback = false
    @Published var planSteps: [String] = []
    @Published var planIdx: Int = 0

    private var timer: Timer?

    // MARK: - Computed Properties

    var totalSecs: Int {
        (phase == .rest ? breakMin : focusMin) * 60
    }

    var progress: Double {
        totalSecs > 0 ? 1.0 - Double(secs) / Double(totalSecs) : 0
    }

    var timeStr: String {
        String(format: "%02d:%02d", secs / 60, secs % 60)
    }

    var planStep: String? {
        !planSteps.isEmpty && planIdx < planSteps.count ? planSteps[planIdx] : nil
    }

    // MARK: - Init

    init() {
        focusMin = Store.shared.focusMin
        breakMin = Store.shared.breakMin
        mode = Store.shared.primary ?? .recall
    }

    // MARK: - Controls

    func start() {
        Store.shared.focusMin = focusMin
        Store.shared.breakMin = breakMin
        phase = .focus
        secs = focusMin * 60
        cycle = 1
        paused = false
        planIdx = 0
        run()
    }

    func pause() {
        paused = true
        stop()
    }

    func resume() {
        paused = false
        run()
    }

    func end() {
        stop()
        showFeedback = true
        phase = .idle
        secs = 0
        cycle = 0
        paused = false
    }

    func nextStep() {
        if planIdx < planSteps.count - 1 {
            planIdx += 1
        }
    }

    func accept(_ newMode: StudyMode) {
        mode = newMode
    }

    func feedback(helpful: Bool) {
        var store = Store.shared.feedback
        store.record(mode: mode, isHelpful: helpful)
        Store.shared.feedback = store
        showFeedback = false
    }

    func dismiss() {
        showFeedback = false
    }

    // MARK: - Internal Timer

    private func run() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard secs > 0 else { return }
        secs -= 1

        if secs == 0 {
            stop()
            if phase == .focus {
                showFeedback = true
                phase = .rest
                secs = breakMin * 60
                run()
            } else {
                cycle += 1
                phase = .focus
                secs = focusMin * 60
                run()
            }
        }
    }
}
