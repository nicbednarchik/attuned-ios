import SwiftUI

class ExplainVM: ObservableObject {
    @Published var topic = ""
    @Published var prediction = ""
    @Published var explanation = ""
    @Published var example = ""
    @Published var step = 0          // 0 = topic, 1 = predict, 2 = explain, 3 = example, 4 = reflection
    @Published var done = false

    var topicFilled: Bool {
        !topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var predictionFilled: Bool {
        !prediction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var explanationFilled: Bool {
        !explanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var exampleFilled: Bool {
        !example.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var canAdvance: Bool {
        switch step {
        case 0: return topicFilled
        case 1: return predictionFilled
        case 2: return explanationFilled
        case 3: return exampleFilled
        default: return false
        }
    }

    func next() {
        guard canAdvance else { return }
        if step < 4 {
            step += 1
        }
        if step == 4 {
            done = true
        }
    }

    func reset() {
        topic = ""
        prediction = ""
        explanation = ""
        example = ""
        step = 0
        done = false
    }
}
