import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var router: Router
    @State private var primary: StudyMode = Store.shared.primary ?? .recall
    @State private var banner = ""
    @State private var path = NavigationPath()

    enum Destination: Hashable {
        case recall, explain, map, plan
    }

    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { geo in
                let screenWidth = geo.size.width
                let isWide = screenWidth > 600
                let cardSize: CGFloat = isWide
                    ? min(190, screenWidth * 0.20)
                    : min(150, (screenWidth - 64) / 2.3)

                ZStack {
                    Theme.bg.ignoresSafeArea()

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: isWide ? 28 : 18) {
                            header
                            sectionLabel("STUDY MODES")
                            modeCards(size: cardSize, isWide: isWide)
                            Spacer().frame(height: 28)
                            sectionLabel("TOOLS")
                            toolCircles(size: cardSize, isWide: isWide)
                            Spacer().frame(height: 30)
                        }
                        .frame(maxWidth: 600)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationDestination(for: Destination.self) { dest in
                switch dest {
                case .recall: RecallScreen()
                case .explain: ExplainScreen()
                case .map: MapScreen()
                case .plan: PlanScreen()
                }
            }
            .onAppear {
                primary = Store.shared.primary ?? .recall
                refreshBanner()
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        Text("Attuned")
            .font(.system(size: 32, weight: .bold, design: .serif))
            .italic()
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
            .padding(.horizontal, 24)
            .padding(.top, 12)
    }

    // MARK: - Recommendation Banner

    private var recommendationBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkle")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.accent)
            Text(banner)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.body_)
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Theme.accent.opacity(0.08))
        )
        .padding(.horizontal, 24)
    }

    // MARK: - Section Label

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .heavy, design: .rounded))
            .foregroundColor(Theme.sub.opacity(0.5))
            .tracking(1.5)
    }

    // MARK: - Mode Cards

    private func modeCards(size: CGFloat, isWide: Bool) -> some View {
        let spacing: CGFloat = isWide ? 14 : -6
        return VStack(spacing: spacing) {
            modeCard(.recall, size: size)
            HStack(spacing: max(14, spacing)) {
                modeCard(.explain, size: size)
                modeCard(.map, size: size)
            }
        }
    }

    private func modeCard(_ mode: StudyMode, size: CGFloat) -> some View {
        Button {
            switch mode {
            case .recall: path.append(Destination.recall)
            case .explain: path.append(Destination.explain)
            case .map: path.append(Destination.map)
            }
        } label: {
            VStack(spacing: size * 0.05) {
                ZStack {
                    Circle()
                        .fill(mode.baseColor.opacity(0.25))
                        .frame(width: size * 0.30, height: size * 0.30)
                    Image(systemName: mode.sfSymbol)
                        .font(.system(size: size * 0.14, weight: .semibold))
                        .foregroundColor(mode.gradient[1])
                }

                Text(mode.title)
                    .font(.system(size: size * 0.11, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)

                Text(mode.description)
                    .font(.system(size: size * 0.07, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.sub)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 8)

                if mode == primary {
                    Text("RECOMMENDED")
                        .font(.system(size: max(8, size * 0.06), weight: .heavy, design: .rounded))
                        .foregroundColor(mode.gradient[1])
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(mode.baseColor.opacity(0.3)))
                }
            }
            .frame(width: size, height: mode == primary ? size * 1.25 : size * 1.15)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(LinearGradient(
                        colors: [mode.baseColor.opacity(0.35), mode.baseColor.opacity(0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    .shadow(color: mode.baseColor.opacity(0.2), radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tool Circles

    private func toolCircles(size: CGFloat, isWide: Bool) -> some View {
        let spacing: CGFloat = isWide ? 14 : -6
        return HStack(spacing: max(14, spacing)) {
            planCircle(size: size)
            toolCircle(
                title: "Timer",
                icon: "clock.fill",
                baseColor: Color(red: 0.95, green: 0.58, blue: 0.42),
                darkColor: Color(red: 0.90, green: 0.45, blue: 0.32),
                description: "Focus sessions with timed breaks.",
                size: size
            ) {
                router.tab = 0
            }
            toolCircle(
                title: "Questions",
                icon: "questionmark.circle.fill",
                baseColor: Color(red: 0.65, green: 0.80, blue: 0.70),
                darkColor: Color(red: 0.50, green: 0.68, blue: 0.55),
                description: "Save your questions.",
                size: size
            ) {
                router.tab = 2
            }
        }
    }

    private func planCircle(size: CGFloat) -> some View {
        Button { path.append(Destination.plan) } label: {
            VStack(spacing: size * 0.05) {
                ZStack {
                    Circle()
                        .fill(PlanStyle.baseColor.opacity(0.25))
                        .frame(width: size * 0.30, height: size * 0.30)
                    Image(systemName: PlanStyle.sfSymbol)
                        .font(.system(size: size * 0.14, weight: .semibold))
                        .foregroundColor(PlanStyle.gradient[1])
                }

                Text(PlanStyle.title)
                    .font(.system(size: size * 0.11, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)

                Text(PlanStyle.description)
                    .font(.system(size: size * 0.07, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.sub)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 8)
            }
            .frame(width: size, height: size * 1.15)
            .background(
                Circle()
                    .fill(LinearGradient(
                        colors: [PlanStyle.baseColor.opacity(0.35), PlanStyle.baseColor.opacity(0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    .shadow(color: PlanStyle.baseColor.opacity(0.2), radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(.plain)
    }

    private func toolCircle(
        title: String,
        icon: String,
        baseColor: Color,
        darkColor: Color,
        description: String,
        size: CGFloat,
        action: @escaping () -> Void
    ) -> some View {
        Button { action() } label: {
            VStack(spacing: size * 0.05) {
                ZStack {
                    Circle()
                        .fill(baseColor.opacity(0.25))
                        .frame(width: size * 0.30, height: size * 0.30)
                    Image(systemName: icon)
                        .font(.system(size: size * 0.14, weight: .semibold))
                        .foregroundColor(darkColor)
                }

                Text(title)
                    .font(.system(size: size * 0.11, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)

                Text(description)
                    .font(.system(size: size * 0.07, weight: .medium, design: .rounded))
                    .foregroundColor(Theme.sub)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 8)
            }
            .frame(width: size, height: size * 1.15)
            .background(
                Circle()
                    .fill(LinearGradient(
                        colors: [baseColor.opacity(0.35), baseColor.opacity(0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    .shadow(color: baseColor.opacity(0.2), radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Banner Logic

    private func refreshBanner() {
        let fb = Store.shared.feedback
        if let best = fb.best(), fb.byMode[best.rawValue]?.total ?? 0 >= 2 {
            banner = "You focus best with \(best.title)"
        } else {
            banner = "Start with \(primary.title) today"
        }
    }
}

#Preview("Home") {
    HomeScreen()
        .environmentObject(Router())
}
