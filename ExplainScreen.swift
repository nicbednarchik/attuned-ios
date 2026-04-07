import SwiftUI

struct ExplainScreen: View {
    @StateObject private var vm = ExplainVM()
    @State private var showInstructions = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            if vm.done {
                reflectionView
            } else {
                stepView
            }
        }
        .navigationTitle("Explain")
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
            instructionsSheet
        }
        .onAppear {
            if !Store.shared.explainUsed {
                showInstructions = true
                Store.shared.explainUsed = true
            }
        }
    }

    // MARK: - Step View

    private var stepView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                MiniTimerBar(mode: .explain)

                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(i <= vm.step
                                  ? LinearGradient(colors: StudyMode.explain.gradient, startPoint: .top, endPoint: .bottom)
                                  : LinearGradient(colors: [Theme.sub.opacity(0.2)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 10, height: 10)
                    }
                }

                // Step content
                switch vm.step {
                case 0: topicStep
                case 1: predictionStep
                case 2: explanationStep
                case 3: exampleStep
                default: EmptyView()
                }

                // Next button
                Button { withAnimation { vm.next() } } label: {
                    Text(vm.step == 3 ? "Finish" : "Next")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(LinearGradient(
                                    colors: StudyMode.explain.gradient,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                        )
                }
                .disabled(!vm.canAdvance)
                .opacity(vm.canAdvance ? 1 : 0.5)
                .padding(.horizontal, 24)

                Spacer().frame(height: 40)
            }
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Individual Steps

    private var topicStep: some View {
        stepCard(
            icon: "book.fill",
            number: "1",
            title: "What concept are you studying?",
            hint: "Enter the topic or idea you want to understand deeply.",
            text: $vm.topic,
            placeholder: "e.g. Photosynthesis, Supply & Demand..."
        )
    }

    private var predictionStep: some View {
        stepCard(
            icon: "lightbulb.fill",
            number: "2",
            title: "What do you already think?",
            hint: "Before checking your notes, write what you think the main idea is.",
            text: $vm.prediction,
            placeholder: "What's the main idea in your own words..."
        )
    }

    private var explanationStep: some View {
        stepCard(
            icon: "text.bubble.fill",
            number: "3",
            title: "Now explain how it works",
            hint: "Imagine teaching this to a friend. Keep it clear and simple.",
            text: $vm.explanation,
            placeholder: "Explain the concept step by step..."
        )
    }

    private var exampleStep: some View {
        stepCard(
            icon: "star.fill",
            number: "4",
            title: "Give a concrete example",
            hint: "Think of a real-world situation or analogy. Struggling? That's okay — add it to Questions to revisit later.",
            text: $vm.example,
            placeholder: "A real-world example or analogy..."
        )
    }

    // MARK: - Step Card

    private func stepCard(
        icon: String,
        number: String,
        title: String,
        hint: String,
        text: Binding<String>,
        placeholder: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle().fill(LinearGradient(
                            colors: StudyMode.explain.gradient,
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                    )
                Text("Step \(number) of 4")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.sub)
            }

            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(Theme.title)

            Text(hint)
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Theme.sub)

            TextField(placeholder, text: text, axis: .vertical)
                .font(.system(size: 16, design: .rounded))
                .lineLimit(3...10)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 16).fill(Theme.card)
                )

            if !text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("Keep it clear and simple")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.green.opacity(0.7))
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Reflection View

    private var reflectionView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                MiniTimerBar(mode: .explain)

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(LinearGradient(
                        colors: StudyMode.explain.gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))

                Text("Nice work!")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)

                Text("Here's your explanation of:")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(Theme.sub)

                Text(vm.topic.trimmingCharacters(in: .whitespacesAndNewlines))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)
                    .multilineTextAlignment(.center)

                // Summary card
                VStack(alignment: .leading, spacing: 14) {
                    summaryRow("YOUR PREDICTION", text: vm.prediction)
                    Divider().opacity(0.3)
                    summaryRow("YOUR EXPLANATION", text: vm.explanation)
                    Divider().opacity(0.3)
                    summaryRow("YOUR EXAMPLE", text: vm.example)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(LinearGradient(
                            colors: [
                                StudyMode.explain.baseColor.opacity(0.18),
                                StudyMode.explain.baseColor.opacity(0.06)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )
                .padding(.horizontal, 24)

                // Challenge prompt
                VStack(spacing: 8) {
                    Image(systemName: "mouth.fill")
                        .font(.system(size: 20))
                        .foregroundColor(StudyMode.explain.gradient[1])
                    Text("Now try saying this aloud without looking.")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .multilineTextAlignment(.center)
                    Text("If you get stuck, that's a gap to revisit.")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.sub)
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(StudyMode.explain.baseColor.opacity(0.10))
                )
                .padding(.horizontal, 24)

                // Action buttons
                Button { withAnimation { vm.reset() } } label: {
                    Text("Explain Another Topic")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(LinearGradient(
                                    colors: StudyMode.explain.gradient,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                        )
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 40)
            }
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
    }

    private func summaryRow(_ label: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(StudyMode.explain.gradient[1])
                .tracking(1)
            Text(text.trimmingCharacters(in: .whitespacesAndNewlines))
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Theme.title)
        }
    }

    // MARK: - Instructions Sheet

    private var instructionsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Image(systemName: StudyMode.explain.sfSymbol)
                            .font(.system(size: 36))
                            .foregroundStyle(LinearGradient(
                                colors: StudyMode.explain.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                        Spacer()
                    }

                    Text("How Explain Works")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .frame(maxWidth: .infinity)

                    instructionStep(
                        number: "1",
                        title: "Pick a topic",
                        detail: "Enter the concept you're studying. This anchors your entire explanation."
                    )
                    instructionStep(
                        number: "2",
                        title: "Predict first",
                        detail: "Before looking at notes, write what you think the main idea is. This activates what you already know."
                    )
                    instructionStep(
                        number: "3",
                        title: "Explain it simply",
                        detail: "Now explain how it works in your own words, as if teaching a friend. Keep it clear."
                    )
                    instructionStep(
                        number: "4",
                        title: "Give an example",
                        detail: "Connect it to something real. Struggling? Head to the Questions tab to save questions for later."
                    )
                    instructionStep(
                        number: "5",
                        title: "Say it aloud",
                        detail: "On the final screen, try to say your explanation without looking. Gaps = things to revisit."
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

    private func instructionStep(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(
                    Circle().fill(LinearGradient(
                        colors: StudyMode.explain.gradient,
                        startPoint: .top,
                        endPoint: .bottom
                    ))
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
}

#Preview("Explain") {
    NavigationStack {
        ExplainScreen()
            .environmentObject(TimerVM())
            .environmentObject(Router())
    }
}
