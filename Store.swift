import Foundation

final class Store {
    static let shared = Store()

    private let defaults = UserDefaults.standard

    // MARK: - Onboarding

    var onboarded: Bool {
        get { defaults.bool(forKey: "onb4") }
        set { defaults.set(newValue, forKey: "onb4") }
    }

    // MARK: - Study Mode Preferences

    var primary: StudyMode? {
        get { defaults.string(forKey: "pri").flatMap { StudyMode(rawValue: $0) } }
        set { defaults.set(newValue?.rawValue, forKey: "pri") }
    }

    // MARK: - Timer Settings

    var focusMin: Int {
        get {
            let value = defaults.integer(forKey: "foc")
            return value < 1 ? 25 : value
        }
        set { defaults.set(newValue, forKey: "foc") }
    }

    var breakMin: Int {
        get {
            let value = defaults.integer(forKey: "brk")
            return value < 1 ? 5 : value
        }
        set { defaults.set(newValue, forKey: "brk") }
    }

    // MARK: - Feedback

    var feedback: FeedbackStore {
        get {
            guard let data = defaults.data(forKey: "fb"),
                  let decoded = try? JSONDecoder().decode(FeedbackStore.self, from: data) else {
                return FeedbackStore()
            }
            return decoded
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                defaults.set(encoded, forKey: "fb")
            }
        }
    }

    // MARK: - Questions (formerly Follow Ups)

    var followUps: [FollowUpItem] {
        get {
            // Try new key first
            if let data = defaults.data(forKey: "questions_items"),
               let decoded = try? JSONDecoder().decode([FollowUpItem].self, from: data) {
                return decoded
            }
            // Migrate from old key
            if let oldData = defaults.data(forKey: "pk"),
               let decoded = try? JSONDecoder().decode([FollowUpItem].self, from: oldData) {
                if let encoded = try? JSONEncoder().encode(decoded) {
                    defaults.set(encoded, forKey: "questions_items")
                }
                defaults.removeObject(forKey: "pk")
                return decoded
            }
            return []
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                defaults.set(encoded, forKey: "questions_items")
            }
        }
    }

    var questionsUsed: Bool {
        get { defaults.bool(forKey: "questionsUsed") }
        set { defaults.set(newValue, forKey: "questionsUsed") }
    }

    // MARK: - Recall

    var recallUsed: Bool {
        get { defaults.bool(forKey: "recallUsed") }
        set { defaults.set(newValue, forKey: "recallUsed") }
    }

    // MARK: - Explain

    var explainUsed: Bool {
        get { defaults.bool(forKey: "explainUsed") }
        set { defaults.set(newValue, forKey: "explainUsed") }
    }

    // MARK: - Map

    var mapUsed: Bool {
        get { defaults.bool(forKey: "mapUsed") }
        set { defaults.set(newValue, forKey: "mapUsed") }
    }

    // MARK: - Plan

    var planUsed: Bool {
        get { defaults.bool(forKey: "planUsed") }
        set { defaults.set(newValue, forKey: "planUsed") }
    }

    // MARK: - Reset

    func reset() {
        let keys = ["onb", "onb4", "pri", "foc", "brk", "fb", "pk", "questions_items", "questionsUsed", "recallUsed", "explainUsed", "mapUsed", "planUsed", "plan_task", "plan_steps", "plan_generated"]
        for key in keys {
            defaults.removeObject(forKey: key)
        }
    }
}
