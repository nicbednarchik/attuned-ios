import Foundation

// MARK: - Question Item

struct FollowUpItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var body: String
    var isResolved: Bool = false
    var createdAt: Date = Date()
    var colorTag: Int = 0
}

// MARK: - Feedback Tracking

struct FeedbackRecord: Codable {
    var helpful: Int = 0
    var notHelpful: Int = 0

    var total: Int { helpful + notHelpful }

    var rate: Double {
        total > 0 ? Double(helpful) / Double(total) : 0
    }
}

struct FeedbackStore: Codable {
    var byMode: [String: FeedbackRecord] = [:]

    mutating func record(mode: StudyMode, isHelpful: Bool) {
        var record = byMode[mode.rawValue] ?? FeedbackRecord()
        if isHelpful {
            record.helpful += 1
        } else {
            record.notHelpful += 1
        }
        byMode[mode.rawValue] = record
    }

    func best() -> StudyMode? {
        var bestMode: StudyMode? = nil
        var bestRate: Double = -1

        for mode in StudyMode.allCases {
            let record = byMode[mode.rawValue] ?? FeedbackRecord()
            if record.total >= 1 && record.rate > bestRate {
                bestRate = record.rate
                bestMode = mode
            }
        }
        return bestMode
    }
}

// MARK: - Quiz Types

struct QuizAnswer: Identifiable {
    let id = UUID()
    let text: String
    let scores: [StudyMode: Int]
}

struct QuizQuestion: Identifiable {
    let id = UUID()
    let text: String
    let answers: [QuizAnswer]
}
