import SwiftUI

struct OnboardingView: View {
    @Binding var onboarded: Bool
    @StateObject private var vm = QuizVM()
    @State private var step = 0

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            switch step {
            case 0: welcomeScreen
            case 1: tofuIntroScreen
            case 2: quizScreen
            default: resultsScreen
            }
        }
    }

    // MARK: - Welcome

    @State private var revealFraction: CGFloat = 0
    @State private var shimmerOffset: CGFloat = -0.1
    @State private var showSubtitle = false
    @State private var showButton = false

    @State private var showMascot = false

    private var welcomeScreen: some View {
        VStack(spacing: 20) {
            Spacer()

            // Animated title reveal
            ZStack {
                // Base text (invisible, holds layout with extra trailing room for italic)
                Text("attuned ")
                    .font(.system(size: 56, weight: .bold, design: .serif))
                    .italic()
                    .opacity(0)

                // Revealed text with mask
                Text("attuned")
                    .font(.system(size: 56, weight: .bold, design: .serif))
                    .italic()
                    .padding(.trailing, 12)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.94, green: 0.48, blue: 0.32),
                                Color(red: 0.96, green: 0.60, blue: 0.42),
                                Color(red: 0.95, green: 0.55, blue: 0.38)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .mask(
                        GeometryReader { geo in
                            HStack(spacing: 0) {
                                Rectangle()
                                    .frame(width: geo.size.width * revealFraction)
                                Spacer(minLength: 0)
                            }
                        }
                    )
                    .overlay(
                        // Shimmer caret at the reveal edge
                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 1.5)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Theme.accent.opacity(0),
                                            Theme.accent.opacity(0.8),
                                            Color.white.opacity(0.9),
                                            Theme.accent.opacity(0.8),
                                            Theme.accent.opacity(0)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 3, height: geo.size.height * 0.8)
                                .offset(
                                    x: geo.size.width * revealFraction - 1.5,
                                    y: geo.size.height * 0.1
                                )
                                .opacity(revealFraction > 0.02 && revealFraction < 0.98 ? 1 : 0)
                        }
                    )
            }
            .padding(.horizontal, 8)

            // Subtitle
            Text("Studying, attuned to you")
                .font(.system(size: 17, design: .rounded))
                .foregroundColor(Theme.sub)
                .opacity(showSubtitle ? 1 : 0)
                .offset(y: showSubtitle ? 0 : 12)

            // Tofu mascot
            Image("TofuThinking")
                .resizable()
                .scaledToFit()
                .frame(height: 260)
                .opacity(showMascot ? 1 : 0)
                .scaleEffect(showMascot ? 1 : 0.85)

            Spacer()

            // Button
            Button {
                withAnimation { step = 1 }
            } label: {
                Text("Next")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Theme.accentGrad)
                    )
            }
            .padding(.horizontal, 32)
            .opacity(showButton ? 1 : 0)
            .offset(y: showButton ? 0 : 16)

            Spacer().frame(height: 40)
        }
        .frame(maxWidth: 500)
        .frame(maxWidth: .infinity)
        .onAppear {
            // Text reveal animation
            withAnimation(.easeInOut(duration: 2.2)) {
                revealFraction = 1.0
            }
            // Subtitle fades in after text finishes
            withAnimation(.easeOut(duration: 0.6).delay(2.1)) {
                showSubtitle = true
            }
            // Mascot fades in with subtitle
            withAnimation(.easeOut(duration: 0.7).delay(2.2)) {
                showMascot = true
            }
            // Button slides in last
            withAnimation(.easeOut(duration: 0.6).delay(2.7)) {
                showButton = true
            }
        }
    }

    // MARK: - Tofu Intro

    @State private var waveFrame = 0
    @State private var waveCount = 0
    @State private var showBubble = false
    @State private var showQuizButton = false

    private var tofuIntroScreen: some View {
        VStack(spacing: 24) {
            Spacer()

            // Waving Tofu
            ZStack {
                Image(waveFrame == 0 ? "TofuWaveDown" : "TofuWaveUp")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 240)
            }

            // Speech bubble
            VStack(spacing: 8) {
                Text("Hi, I\u{2019}m Tofu! I\u{2019}ll be your study companion. Take this quick quiz so we can figure out which way of studying works best for you!")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.title)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Theme.card)
                            .shadow(color: Theme.shadow, radius: 8, x: 0, y: 4)
                    )
            }
            .padding(.horizontal, 32)
            .opacity(showBubble ? 1 : 0)
            .offset(y: showBubble ? 0 : 12)

            Spacer()

            // Start Quiz button
            Button {
                withAnimation { step = 2 }
            } label: {
                Text("Take the Quiz")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Theme.accentGrad)
                    )
            }
            .padding(.horizontal, 32)
            .opacity(showQuizButton ? 1 : 0)
            .offset(y: showQuizButton ? 0 : 16)

            Spacer().frame(height: 40)
        }
        .frame(maxWidth: 500)
        .frame(maxWidth: .infinity)
        .onAppear {
            // Start waving animation — flip between frames twice
            startWaving()

            // Show speech bubble after a short delay
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                showBubble = true
            }
            // Show quiz button after bubble
            withAnimation(.easeOut(duration: 0.5).delay(0.8)) {
                showQuizButton = true
            }
        }
    }

    private func startWaving() {
        // Wave twice: down → up → down → up → down (rest)
        let delays: [Double] = [0.0, 0.3, 0.6, 0.9, 1.2]
        let frames: [Int]    = [0,   1,   0,   1,   0]

        for i in 0..<delays.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + delays[i]) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    waveFrame = frames[i]
                }
            }
        }
    }

    // MARK: - Quiz

    private var quizScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Progress header
                HStack {
                    Text("Question \(vm.idx + 1) of \(vm.questions.count)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.sub)
                    Spacer()
                }

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Theme.accent.opacity(0.15))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Theme.accentGrad)
                            .frame(width: geo.size.width * vm.pct, height: 8)
                    }
                }
                .frame(height: 8)

                // Question text
                Text(vm.q.text)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)
                    .multilineTextAlignment(.center)
                    .id(vm.idx)

                // Answer choices
                ForEach(vm.q.answers) { answer in
                    let selected = vm.selID == answer.id
                    Button {
                        withAnimation { vm.select(answer) }
                    } label: {
                        HStack(spacing: 14) {
                            Circle()
                                .stroke(selected ? Theme.accent : Theme.sub.opacity(0.3), lineWidth: 2)
                                .frame(width: 24, height: 24)
                                .overlay(
                                    selected
                                    ? Circle().fill(Theme.accent).frame(width: 14, height: 14)
                                    : nil
                                )
                            Text(answer.text)
                                .font(.system(size: 16, design: .rounded))
                                .foregroundColor(Theme.title)
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(selected ? Theme.accent.opacity(0.1) : Theme.card)
                        )
                    }
                    .buttonStyle(.plain)
                }

                // Next / See Results button
                Button {
                    withAnimation {
                        vm.next()
                        if vm.done { step = 3 }
                    }
                } label: {
                    Text(vm.isLast ? "See Results" : "Next")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(vm.canNext
                                      ? Theme.accentGrad
                                      : LinearGradient(colors: [Theme.sub.opacity(0.25)], startPoint: .top, endPoint: .bottom))
                        )
                }
                .disabled(!vm.canNext)
            }
            .padding(24)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Results

    private var resultsScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Spacer().frame(height: 16)

                Image(systemName: "sparkles")
                    .font(.system(size: 32))
                    .foregroundStyle(Theme.accentGrad)

                Text("Your Study Profile")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)

                modeCard(vm.primaryMode, "YOUR MATCH")

                // Plan tip
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: PlanStyle.sfSymbol)
                            .font(.system(size: 18))
                            .foregroundColor(PlanStyle.gradient[1])
                        Text("Tip: Plan before you start")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.title)
                    }
                    Text("Use the Plan tool to map out your study session before diving in. It helps you stay focused and make the most of your time.")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(Theme.body_)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(LinearGradient(
                            colors: [
                                PlanStyle.baseColor.opacity(0.2),
                                PlanStyle.baseColor.opacity(0.06)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )

                Button {
                    Store.shared.onboarded = true
                    onboarded = true
                } label: {
                    Text("Continue to Home")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Theme.accentGrad)
                        )
                }

                Spacer().frame(height: 40)
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Helpers

    private func modeCard(_ mode: StudyMode, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(mode.gradient[1])
                .tracking(1.5)

            HStack {
                Text(mode.title)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)
                Spacer()
                Image(systemName: mode.sfSymbol)
                    .font(.system(size: 22))
                    .foregroundColor(mode.gradient[1])
            }

            Text(mode.subtitle)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Theme.sub)

            Text(mode.evidenceNote)
                .font(.system(size: 13, design: .rounded))
                .foregroundColor(Theme.body_.opacity(0.85))
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(LinearGradient(
                    colors: [mode.baseColor.opacity(0.28), mode.baseColor.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
        )
    }
}

#Preview("Onboarding") {
    OnboardingView(onboarded: .constant(false))
        .environmentObject(Router())
        .environmentObject(FollowUpVM())
        .environmentObject(TimerVM())
}
