import SwiftUI

class QuizVM: ObservableObject {
    let questions = QuizBank.questions

    @Published var idx: Int = 0
    @Published var selID: UUID? = nil
    @Published var done = false
    @Published var primaryMode: StudyMode = .recall
    @Published var ranked: [(StudyMode, Int)] = []

    private var scores: [StudyMode: Int] = [:]

    var q: QuizQuestion { questions[idx] }
    var pct: Double { Double(idx) / Double(questions.count) }
    var canNext: Bool { selID != nil }
    var isLast: Bool { idx == questions.count - 1 }

    func select(_ answer: QuizAnswer) {
        selID = answer.id
    }

    func next() {
        guard let sid = selID,
              let answer = q.answers.first(where: { $0.id == sid }) else { return }

        // Add up scores from the selected answer
        for (mode, points) in answer.scores {
            scores[mode, default: 0] += points
        }

        if isLast {
            // Rank all modes by score (descending)
            var tempRanked: [(StudyMode, Int)] = []
            for mode in StudyMode.allCases {
                tempRanked.append((mode, scores[mode] ?? 0))
            }

            // Simple selection sort
            for i in 0..<tempRanked.count {
                for j in (i + 1)..<tempRanked.count {
                    let current = tempRanked[i]
                    let candidate = tempRanked[j]
                    if candidate.1 > current.1 || (candidate.1 == current.1 && candidate.0.sortIndex < current.0.sortIndex) {
                        tempRanked.swapAt(i, j)
                    }
                }
            }

            ranked = tempRanked
            primaryMode = ranked[0].0
            Store.shared.primary = primaryMode
            done = true
        } else {
            idx += 1
            selID = nil
        }
    }
}
