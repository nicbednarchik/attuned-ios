import SwiftUI

struct TimerScreen: View {
    @EnvironmentObject var vm: TimerVM
    @EnvironmentObject var followUpVM: FollowUpVM
    @State private var showInstructions = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()

                GeometryReader { geo in
                    let isLandscape = geo.size.width > geo.size.height

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: isLandscape ? 14 : 22) {
                            Spacer().frame(height: 8)

                            phaseLabel
                            timerRing(size: isLandscape ? 160 : 220)
                            planStepRow
                            if vm.phase == .idle { presets }
                            controls
                            addFollowUpButton
                            Spacer().frame(height: 30)
                        }
                        .frame(maxWidth: 540)
                        .frame(maxWidth: .infinity)
                    }
                }

                if vm.showFeedback { feedbackOverlay }
            }
            .navigationTitle("Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showInstructions = true } label: {
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(Theme.sub)
                    }
                }
            }
            .sheet(isPresented: $showInstructions) {
                timerInstructionsSheet
            }
            .sheet(isPresented: $followUpVM.showSheet) {
                AddQuestionSheet(vm: followUpVM)
            }
        }
    }

    // MARK: - Phase Label

    private var phaseLabel: some View {
        Text(vm.phase.rawValue)
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .foregroundColor(vm.phase == .focus ? Theme.accent : .green.opacity(0.8))
            .tracking(2)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(vm.phase == .focus ? Theme.accent.opacity(0.12) : Color.green.opacity(0.1))
            )
    }

    // MARK: - Timer Ring

    private func timerRing(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .stroke(Theme.accent.opacity(0.1), lineWidth: 10)
                .frame(width: size, height: size)

            Circle()
                .trim(from: 0, to: vm.phase == .idle ? 1 : vm.progress)
                .stroke(Theme.accentGrad, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: vm.progress)

            VStack(spacing: 6) {
                Text(vm.phase == .idle ? "\(vm.focusMin):00" : vm.timeStr)
                    .font(.system(size: size > 200 ? 48 : 36, weight: .light, design: .rounded))
                    .foregroundColor(Theme.title)
                    .monospacedDigit()

                if vm.phase != .idle {
                    Text("Cycle \(vm.cycle)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Theme.sub)
                }
            }
        }
    }

    // MARK: - Plan Step

    @ViewBuilder
    private var planStepRow: some View {
        if let step = vm.planStep {
            HStack {
                Image(systemName: PlanStyle.sfSymbol)
                    .font(.system(size: 13))
                    .foregroundColor(PlanStyle.gradient[1])
                Text("Step: \(step)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.body_)
                    .lineLimit(1)
                Spacer()
                Button { vm.nextStep() } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.accent)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(PlanStyle.baseColor.opacity(0.12))
            )
            .padding(.horizontal, 32)
        }
    }

    // MARK: - Presets

    private var presets: some View {
        HStack(spacing: 24) {
            presetRow("Focus", values: [15, 25, 35, 45], current: vm.focusMin) { vm.focusMin = $0 }
            presetRow("Break", values: [5, 10, 15], current: vm.breakMin) { vm.breakMin = $0 }
        }
        .padding(.horizontal, 24)
    }

    private func presetRow(_ label: String, values: [Int], current: Int, onTap: @escaping (Int) -> Void) -> some View {
        VStack(spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.sub)

            HStack(spacing: 8) {
                ForEach(values, id: \.self) { value in
                    Button { onTap(value) } label: {
                        Text("\(value)")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(current == value ? .white : Theme.body_)
                            .frame(width: 44, height: 36)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(current == value
                                          ? Theme.accentGrad
                                          : LinearGradient(colors: [Theme.card], startPoint: .top, endPoint: .bottom))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 16) {
            if vm.phase == .idle {
                Button { vm.start() } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                        Text("Start")
                    }
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Theme.accentGrad)
                    )
                }
            } else {
                Button { vm.paused ? vm.resume() : vm.pause() } label: {
                    Text(vm.paused ? "Resume" : "Pause")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Theme.accentGrad)
                        )
                }

                Button { vm.end() } label: {
                    Text("End")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.body_)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Theme.card)
                        )
                }
            }
        }
        .padding(.horizontal, 32)
    }

    // MARK: - Add Follow Up Button

    @ViewBuilder
    private var addFollowUpButton: some View {
        if vm.phase == .focus {
            Button { followUpVM.showSheet = true } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Question")
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.accent)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Theme.accent.opacity(0.1))
                )
            }
        }
    }

    // MARK: - Instructions Sheet

    private var timerInstructionsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Image(systemName: "clock.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(Theme.accentGrad)
                        Spacer()
                    }

                    Text("How the Timer Works")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .frame(maxWidth: .infinity)

                    timerStep(
                        number: "1",
                        title: "Set your times",
                        detail: "Pick a focus length and break length that work for you."
                    )
                    timerStep(
                        number: "2",
                        title: "Start & focus",
                        detail: "Hit Start and work until the timer rings. Pause anytime if you need to."
                    )
                    timerStep(
                        number: "3",
                        title: "Take your break",
                        detail: "When focus ends, a break timer starts automatically. Step away and recharge."
                    )
                }
                .padding(24)
                .padding(.bottom, 40)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Instructions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showInstructions = false }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
            }
        }
    }

    private func timerStep(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(
                    Circle().fill(Theme.accentGrad)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.title)
                Text(detail)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(Theme.sub)
            }
        }
    }

    // MARK: - Feedback Overlay

    private var feedbackOverlay: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture { vm.dismiss() }

            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(Theme.accentGrad)

                Text("Did this help you focus?")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)

                HStack(spacing: 16) {
                    Button { withAnimation { vm.feedback(helpful: false) } } label: {
                        Text("👎 Not really")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(Theme.body_)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Theme.card)
                            )
                    }

                    Button { withAnimation { vm.feedback(helpful: true) } } label: {
                        Text("👍 Yes!")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Theme.accentGrad)
                            )
                    }
                }

                Button("Skip") { withAnimation { vm.dismiss() } }
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(Theme.sub)
            }
            .padding(28)
            .frame(maxWidth: 420)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(red: 0.99, green: 0.96, blue: 0.93))
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
            )
            .padding(.horizontal, 32)
        }
        .transition(.opacity)
    }
}

#Preview("Timer") {
    TimerScreen()
        .environmentObject(TimerVM())
        .environmentObject(FollowUpVM())
}
