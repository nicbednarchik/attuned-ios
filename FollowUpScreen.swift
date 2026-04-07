import SwiftUI

struct FollowUpScreen: View {
    @EnvironmentObject var vm: FollowUpVM
    @State private var showInstructions = false

    // Color tag palette
    static let tagColors: [Color] = [
        Color(red: 0.55, green: 0.70, blue: 0.90),  // blue
        Color(red: 0.90, green: 0.55, blue: 0.55),  // red
        Color(red: 0.55, green: 0.80, blue: 0.60),  // green
        Color(red: 0.90, green: 0.78, blue: 0.45),  // yellow
        Color(red: 0.78, green: 0.60, blue: 0.90),  // purple
        Color(red: 0.90, green: 0.65, blue: 0.45),  // orange
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()

                VStack(spacing: 16) {
                    filterBar
                    itemsList
                }
            }
            .navigationTitle("Questions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 12) {
                        Button { showInstructions = true } label: {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(Theme.sub)
                        }
                        Button { vm.showSheet = true } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                Text("Add Question")
                            }
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(Theme.accentGrad)
                            )
                        }
                    }
                }
            }
            .sheet(isPresented: $vm.showSheet) {
                AddQuestionSheet(vm: vm)
            }
            .sheet(isPresented: $showInstructions) {
                instructionsSheet
            }
            .onAppear {
                if !Store.shared.questionsUsed {
                    showInstructions = true
                    Store.shared.questionsUsed = true
                }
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
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(Theme.accentGrad)
                        Spacer()
                    }

                    Text("How Questions Works")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.title)
                        .frame(maxWidth: .infinity)

                    bulletPoint(
                        icon: "plus.circle.fill",
                        text: "Add your question while you study so you don't lose focus."
                    )
                    bulletPoint(
                        icon: "clock.arrow.circlepath",
                        text: "Review later to research or ask a teacher."
                    )
                    bulletPoint(
                        icon: "checkmark.circle.fill",
                        text: "Mark resolved when you get an answer."
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tips")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.title)
                        Text("Use color tags to organize questions by class or subject. Swipe left on any question to delete it, or swipe right to mark it resolved.")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(Theme.sub)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Theme.accent.opacity(0.10))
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

    private func bulletPoint(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Theme.accent)
                .frame(width: 28)

            Text(text)
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(Theme.body_)
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        HStack(spacing: 10) {
            ForEach(FollowUpFilter.allCases, id: \.self) { filter in
                let active = vm.filter == filter

                Button {
                    withAnimation { vm.filter = filter }
                } label: {
                    HStack(spacing: 4) {
                        Text(filter.rawValue)
                        if filter == .open && vm.openCount > 0 {
                            Text("\(vm.openCount)")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Capsule().fill(Theme.accent))
                        }
                    }
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(active ? .white : Theme.body_)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(active
                            ? Theme.accentGrad
                            : LinearGradient(colors: [Theme.card], startPoint: .top, endPoint: .bottom))
                    )
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Items List

    @ViewBuilder
    private var itemsList: some View {
        if vm.filtered.isEmpty {
            Spacer()
            Text("No questions yet")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Theme.sub)
            Spacer()
        } else {
            List {
                ForEach(vm.filtered) { item in
                    questionRow(item)
                        .listRowBackground(Theme.card)
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                vm.delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                vm.toggle(item)
                            } label: {
                                Label(
                                    item.isResolved ? "Reopen" : "Resolve",
                                    systemImage: item.isResolved ? "arrow.uturn.backward" : "checkmark"
                                )
                            }
                            .tint(.green)
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func questionRow(_ item: FollowUpItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Color tag dot
            Circle()
                .fill(Self.tagColors[item.colorTag % Self.tagColors.count])
                .frame(width: 10, height: 10)
                .padding(.top, 6)

            // Resolved indicator
            Button { vm.toggle(item) } label: {
                Image(systemName: item.isResolved ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(item.isResolved ? .green.opacity(0.7) : Theme.sub.opacity(0.3))
            }
            .buttonStyle(.plain)
            .padding(.top, 1)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(item.isResolved ? Theme.sub : Theme.title)
                    .strikethrough(item.isResolved)

                if !item.body.isEmpty {
                    Text(item.body)
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(Theme.sub)
                        .lineLimit(3)
                }
            }

            Spacer()

            if item.isResolved {
                Button { vm.delete(item) } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.sub.opacity(0.5))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Question Sheet

struct AddQuestionSheet: View {
    @ObservedObject var vm: FollowUpVM
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                TextField("Question", text: $vm.newTitle)
                    .font(.system(size: 16, design: .rounded))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Theme.card)
                    )

                TextEditor(text: $vm.newBody)
                    .font(.system(size: 16, design: .rounded))
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 120)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Theme.card)
                    )

                // Color tag picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("Color Tag")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.sub)

                    HStack(spacing: 12) {
                        ForEach(0..<FollowUpScreen.tagColors.count, id: \.self) { index in
                            Button {
                                vm.newColorTag = index
                            } label: {
                                Circle()
                                    .fill(FollowUpScreen.tagColors[index])
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: vm.newColorTag == index ? 3 : 0)
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(FollowUpScreen.tagColors[index].opacity(0.8), lineWidth: vm.newColorTag == index ? 1.5 : 0)
                                            .padding(-1.5)
                                    )
                                    .scaleEffect(vm.newColorTag == index ? 1.15 : 1.0)
                                    .animation(.easeInOut(duration: 0.2), value: vm.newColorTag)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                }

                Button {
                    vm.add()
                    dismiss()
                } label: {
                    Text("Save")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Theme.accentGrad)
                        )
                }
                .disabled(vm.newTitle.trimmingCharacters(in: .whitespaces).isEmpty)

                Spacer()
            }
            .padding(24)
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Add Question")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview("Questions") {
    FollowUpScreen()
        .environmentObject(FollowUpVM())
}
