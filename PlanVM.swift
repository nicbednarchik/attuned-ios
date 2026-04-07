import SwiftUI

struct PlanStep: Identifiable, Codable {
    var id = UUID()
    var text: String
    var done: Bool = false
}

class PlanVM: ObservableObject {
    @Published var task = ""
    @Published var steps: [PlanStep] = []
    @Published var generated = false

    private let defaults = UserDefaults.standard
    private let taskKey = "plan_task"
    private let stepsKey = "plan_steps"
    private let generatedKey = "plan_generated"

    var completedCount: Int {
        steps.filter(\.done).count
    }

    init() {
        load()
    }

    func generate() {
        steps = [
            PlanStep(text: ""),
            PlanStep(text: ""),
            PlanStep(text: ""),
        ]
        generated = true
        Store.shared.planUsed = true
        save()
    }

    func toggleDone(_ step: PlanStep) {
        if let index = steps.firstIndex(where: { $0.id == step.id }) {
            steps[index].done.toggle()
            save()
        }
    }

    func setText(_ step: PlanStep, _ newText: String) {
        if let index = steps.firstIndex(where: { $0.id == step.id }) {
            steps[index].text = newText
            save()
        }
    }

    func addStep() {
        steps.append(PlanStep(text: ""))
        save()
    }

    func saveTask() {
        save()
    }

    func clear() {
        task = ""
        steps = []
        generated = false
        save()
    }

    // MARK: - Persistence

    private func save() {
        defaults.set(task, forKey: taskKey)
        defaults.set(generated, forKey: generatedKey)
        if let encoded = try? JSONEncoder().encode(steps) {
            defaults.set(encoded, forKey: stepsKey)
        }
    }

    private func load() {
        task = defaults.string(forKey: taskKey) ?? ""
        generated = defaults.bool(forKey: generatedKey)
        if let data = defaults.data(forKey: stepsKey),
           let decoded = try? JSONDecoder().decode([PlanStep].self, from: data) {
            steps = decoded
        }
    }
}
