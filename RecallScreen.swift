import SwiftUI

// MARK: - Recall Screen

struct RecallScreen: View {
    @StateObject private var vm = RecallVM()
    @State private var showInstructions = false
    @State private var showClearConfirm = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    MiniTimerBar(mode: .recall)

                    if !vm.inSession {
                        deckView
                    } else if vm.sessionDone {
                        doneView
                    } else {
                        sessionView
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, 40)
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Recall")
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
            if !Store.shared.recallUsed {
                showInstructions = true
                Store.shared.recallUsed = true
            }
        }
    }

    // MARK: - Instructions Sheet

    private var instructionsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Image(systemName: "rectangle.stack.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(LinearGradient(
                                colors: StudyMode.recall.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                        Spacer()
                    }

                    Text("How Recall Works")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .frame(maxWidth: .infinity)

                    instructionStep(
                        number: "1",
                        title: "Pick how many cards",
                        detail: "Choose 1 to 5 cards for your session. Blank card slots will appear for you to fill in."
                    )
                    instructionStep(
                        number: "2",
                        title: "Fill in your cards",
                        detail: "Type a question and answer for each card. You can edit them anytime before starting. Use Clear Cards to start fresh."
                    )
                    instructionStep(
                        number: "3",
                        title: "Start a focus timer",
                        detail: "Use the timer bar at the top to set a focus session and break time. It stays visible while you study."
                    )
                    instructionStep(
                        number: "4",
                        title: "Test yourself",
                        detail: "Read the question, try to recall the answer, then tap the card to flip it and check."
                    )
                    instructionStep(
                        number: "5",
                        title: "Mark each card",
                        detail: "Hit \"Got it\" or \"Missed\" to track how well you know each one."
                    )
                    instructionStep(
                        number: "6",
                        title: "Retry what you missed",
                        detail: "At the end, you can redo just the cards you got wrong until you nail them."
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
                        colors: StudyMode.recall.gradient,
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

    // MARK: - Deck View

    private var deckView: some View {
        VStack(spacing: 18) {
            // Recall header
            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: 38))
                .foregroundStyle(LinearGradient(
                    colors: StudyMode.recall.gradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))

            Text("Flashcards")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(Theme.title)

            // Card count picker (1–5)
            VStack(spacing: 8) {
                Text("Cards per session")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.sub)

                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { count in
                        let selected = vm.sessionCardCount == count
                        Button { vm.sessionCardCount = count } label: {
                            Text("\(count)")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(selected ? .white : Theme.body_)
                                .frame(width: 40, height: 40)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selected
                                              ? LinearGradient(colors: StudyMode.recall.gradient, startPoint: .top, endPoint: .bottom)
                                              : LinearGradient(colors: [Theme.card], startPoint: .top, endPoint: .bottom))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 24)

            // Inline editable card list
            ForEach(Array(vm.cards.enumerated()), id: \.element.id) { index, card in
                VStack(alignment: .leading, spacing: 6) {
                    Text("Card \(index + 1)")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(StudyMode.recall.gradient[1])
                        .tracking(0.5)

                    TextField("Question", text: Binding(
                        get: { card.question },
                        set: { vm.updateQuestion(for: card, to: $0) }
                    ), axis: .vertical)
                        .font(.system(size: 15, design: .rounded))
                        .lineLimit(1...3)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(StudyMode.recall.baseColor.opacity(0.06))
                        )

                    TextField("Answer", text: Binding(
                        get: { card.answer },
                        set: { vm.updateAnswer(for: card, to: $0) }
                    ), axis: .vertical)
                        .font(.system(size: 15, design: .rounded))
                        .lineLimit(1...3)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(StudyMode.recall.baseColor.opacity(0.06))
                        )
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            card.question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || card.answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? Theme.sub.opacity(0.15)
                            : StudyMode.recall.baseColor.opacity(0.35),
                            lineWidth: 1.5
                        )
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Theme.card)
                        )
                )
            }
            .padding(.horizontal, 24)

            // Filled count hint
            if vm.filledCount < vm.sessionCardCount {
                Text("\(vm.filledCount) of \(vm.sessionCardCount) cards filled in")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundColor(Theme.sub)
            }

            Button { vm.begin() } label: {
                Text("Start Session")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(LinearGradient(
                                colors: StudyMode.recall.gradient,
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                    )
            }
            .disabled(vm.filledCount == 0)
            .opacity(vm.filledCount == 0 ? 0.5 : 1)
            .padding(.horizontal, 24)

            // Clear cards — spaced away from Start Session
            if vm.filledCount > 0 {
                Spacer().frame(height: 8)

                Button { showClearConfirm = true } label: {
                    Text("Clear Cards")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Theme.sub)
                }
                .alert("Clear all cards?", isPresented: $showClearConfirm) {
                    Button("Cancel", role: .cancel) { }
                    Button("Clear", role: .destructive) { vm.clearCards() }
                } message: {
                    Text("This will erase all your questions and answers.")
                }
            }
        }
    }

    // MARK: - Session View

    private var sessionView: some View {
        VStack(spacing: 20) {
            Text(vm.progressLabel)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.sub)

            if let card = vm.card {
                ZStack {
                    cardFace(card.answer, label: "ANSWER", background: StudyMode.recall.baseColor.opacity(0.15))
                        .rotation3DEffect(.degrees(vm.flipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
                        .opacity(vm.flipped ? 1 : 0)

                    cardFace(card.question, label: "QUESTION", background: Theme.card)
                        .rotation3DEffect(.degrees(vm.flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                        .opacity(vm.flipped ? 0 : 1)
                }
                .frame(height: 210)
                .padding(.horizontal, 24)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.4)) { vm.flip() }
                }

                if vm.flipped {
                    HStack(spacing: 16) {
                        Button {
                            withAnimation { vm.mark(correct: false) }
                        } label: {
                            HStack {
                                Image(systemName: "xmark")
                                Text("Missed")
                            }
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.red.opacity(0.8))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color.red.opacity(0.08))
                            )
                        }

                        Button {
                            withAnimation { vm.mark(correct: true) }
                        } label: {
                            HStack {
                                Image(systemName: "checkmark")
                                Text("Got it")
                            }
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.green.opacity(0.8))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color.green.opacity(0.08))
                            )
                        }
                    }
                    .padding(.horizontal, 32)
                } else {
                    Text("Tap to flip")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.sub.opacity(0.5))
                }
            }
        }
    }

    private func cardFace(_ text: String, label: String, background: Color) -> some View {
        VStack {
            Text(label)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(Theme.sub.opacity(0.5))
                .tracking(1.5)
            Spacer()
            Text(text)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundColor(Theme.title)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(background)
                .shadow(color: Theme.shadow, radius: 10, x: 0, y: 4)
        )
    }

    // MARK: - Done View

    private var doneView: some View {
        VStack(spacing: 20) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 44))
                .foregroundColor(.yellow)

            Text("Session Complete!")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(Theme.title)

            HStack(spacing: 32) {
                VStack {
                    Text("\(vm.hits)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.green.opacity(0.8))
                    Text("Correct")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.sub)
                }
                VStack {
                    Text("\(vm.misses)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.red.opacity(0.8))
                    Text("Missed")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundColor(Theme.sub)
                }
            }

            if vm.misses > 0 {
                Button { vm.retry() } label: {
                    Text("Retry Missed")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(LinearGradient(
                                    colors: StudyMode.recall.gradient,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                        )
                }
                .padding(.horizontal, 32)
            }

            Button { vm.back() } label: {
                Text("Back to Deck")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.sub)
            }
        }
    }
}

#Preview("Recall") {
    NavigationStack {
        RecallScreen()
            .environmentObject(TimerVM())
            .environmentObject(Router())
    }
}
