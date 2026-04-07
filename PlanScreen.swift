import SwiftUI

struct PlanScreen: View {
    @StateObject private var vm = PlanVM()
    @State private var showInstructions = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {

                    Image(systemName: PlanStyle.sfSymbol)
                        .font(.system(size: 32))
                        .foregroundStyle(LinearGradient(
                            colors: PlanStyle.gradient,
                            startPoint: .leading,
                            endPoint: .trailing
                        ))

                    Text("Break Down Your Study Session")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)

                    // Task input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What are you studying?")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(Theme.title)

                        TextField("e.g. Write my history essay", text: $vm.task, axis: .vertical)
                            .font(.system(size: 16, design: .rounded))
                            .lineLimit(2...4)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 18).fill(Theme.card)
                            )
                            .onChange(of: vm.task) { _ in vm.saveTask() }

                        if !vm.generated {
                            Button {
                                withAnimation { vm.generate() }
                            } label: {
                                HStack {
                                    Image(systemName: "wand.and.stars")
                                    Text("Break It Down")
                                }
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(LinearGradient(
                                            colors: PlanStyle.gradient,
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ))
                                )
                            }
                            .disabled(vm.task.trimmingCharacters(in: .whitespaces).isEmpty)
                            .opacity(vm.task.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Generated steps
                    if vm.generated {
                        stepsSection

                        Button {
                            withAnimation { vm.clear() }
                        } label: {
                            Text("Start Over")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(Theme.sub)
                        }
                    }

                    Spacer().frame(height: 40)
                }
                .frame(maxWidth: 600)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Plan")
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
            if !Store.shared.planUsed {
                showInstructions = true
            }
        }
    }

    // MARK: - Steps Section

    private var stepsSection: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Steps")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.title)
                Spacer()
                Text("\(vm.completedCount)/\(vm.steps.count)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.sub)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)

            VStack(spacing: 0) {
                ForEach(Array(vm.steps.enumerated()), id: \.element.id) { index, step in
                    HStack(spacing: 14) {
                        Button { vm.toggleDone(step) } label: {
                            Image(systemName: step.done ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 22))
                                .foregroundColor(step.done ? PlanStyle.gradient[1] : Theme.sub.opacity(0.35))
                        }
                        .buttonStyle(.plain)

                        TextField(
                            "Step \(index + 1)",
                            text: Binding(
                                get: { step.text },
                                set: { vm.setText(step, $0) }
                            ),
                            axis: .vertical
                        )
                        .font(.system(size: 15, design: .rounded))
                        .foregroundColor(step.done ? Theme.sub : Theme.title)
                        .strikethrough(step.done)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    if index < vm.steps.count - 1 {
                        Divider()
                            .padding(.leading, 52)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Theme.card)
            )
            .padding(.horizontal, 20)

            Button { vm.addStep() } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle")
                    Text("Add Step")
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(PlanStyle.gradient[1])
            }
            .padding(.top, 12)
        }
    }

    // MARK: - Instructions Sheet

    private var instructionsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Image(systemName: PlanStyle.sfSymbol)
                            .font(.system(size: 36))
                            .foregroundStyle(LinearGradient(
                                colors: PlanStyle.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                        Spacer()
                    }

                    Text("How Plan Works")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .frame(maxWidth: .infinity)

                    instructionStep(
                        number: "1",
                        title: "Describe your task",
                        detail: "Type what you're working on, like an essay, exam review, or any study task."
                    )
                    instructionStep(
                        number: "2",
                        title: "Get a breakdown",
                        detail: "Tap \"Break It Down\" to generate 3 clear steps. Edit them or add your own."
                    )
                    instructionStep(
                        number: "3",
                        title: "Check off as you go",
                        detail: "Tap the circle next to each step to mark it done. Stay on track without overthinking."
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
                        colors: PlanStyle.gradient,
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

#Preview("Plan") {
    NavigationStack {
        PlanScreen()
            .environmentObject(Router())
    }
}
