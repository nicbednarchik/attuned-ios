import SwiftUI

struct MiniTimerBar: View {
    @EnvironmentObject var vm: TimerVM
    let mode: StudyMode
    var onStart: (() -> Void)? = nil

    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            if vm.phase == .idle {
                idleBar
                if showSettings {
                    settingsPanel
                }
            } else {
                activeBar
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Idle State

    private var idleBar: some View {
        HStack(spacing: 10) {
            Button {
                vm.accept(mode)
                onStart?()
                vm.start()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Start \(vm.focusMin) min focus")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                }
                .foregroundColor(Theme.title)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showSettings.toggle()
                }
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.sub)
                    .rotationEffect(.degrees(showSettings ? 180 : 0))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Theme.card))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(
            RoundedRectangle(cornerRadius: showSettings ? 22 : 22)
                .fill(mode.baseColor.opacity(0.15))
        )
    }

    // MARK: - Settings Panel

    private var settingsPanel: some View {
        VStack(spacing: 14) {
            // Focus time
            HStack(spacing: 10) {
                Text("Focus")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.sub)
                    .frame(width: 44, alignment: .leading)

                HStack(spacing: 6) {
                    ForEach([15, 25, 35, 45], id: \.self) { value in
                        Button { vm.focusMin = value } label: {
                            Text("\(value)")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(vm.focusMin == value ? .white : Theme.body_)
                                .frame(width: 40, height: 32)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(vm.focusMin == value
                                              ? Theme.accentGrad
                                              : LinearGradient(colors: [Theme.card], startPoint: .top, endPoint: .bottom))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Break time
            HStack(spacing: 10) {
                Text("Break")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.sub)
                    .frame(width: 44, alignment: .leading)

                HStack(spacing: 6) {
                    ForEach([5, 10, 15], id: \.self) { value in
                        Button { vm.breakMin = value } label: {
                            Text("\(value)")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(vm.breakMin == value ? .white : Theme.body_)
                                .frame(width: 40, height: 32)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(vm.breakMin == value
                                              ? Theme.accentGrad
                                              : LinearGradient(colors: [Theme.card], startPoint: .top, endPoint: .bottom))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(mode.baseColor.opacity(0.10))
        )
        .padding(.top, -6)
    }

    // MARK: - Active State

    private var activeBar: some View {
        HStack(spacing: 12) {
            Text(vm.phase.rawValue)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(vm.phase == .focus ? Theme.accent : .green.opacity(0.8))
                .tracking(1)

            Text(vm.timeStr)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(Theme.title)
                .opacity(vm.paused ? 0.5 : 1.0)

            if vm.paused {
                Text("paused")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(Theme.sub)
            }

            Spacer()

            // Pause / Resume
            Button { vm.paused ? vm.resume() : vm.pause() } label: {
                Image(systemName: vm.paused ? "play.fill" : "pause.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Theme.accentGrad))
            }
            .buttonStyle(.plain)

            // End
            Button { vm.end() } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Theme.sub)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Theme.card))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(vm.phase == .focus
                      ? Theme.accent.opacity(0.10)
                      : Color.green.opacity(0.08))
        )
    }
}
