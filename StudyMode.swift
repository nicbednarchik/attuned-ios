import SwiftUI

enum StudyMode: String, CaseIterable, Codable, Identifiable, Hashable {
    case recall, explain, map
    var id: String { rawValue }
    var sortIndex: Int {
        switch self { case .recall: return 0; case .explain: return 1; case .map: return 2 }
    }
    var title: String {
        switch self { case .recall: return "Recall"; case .explain: return "Explain"; case .map: return "Map" }
    }
    var subtitle: String {
        switch self { case .recall: return "Test your memory"; case .explain: return "Teach it back"; case .map: return "Connect ideas" }
    }
    var evidenceNote: String {
        switch self {
        case .recall: return "Active recall strengthens retrieval pathways."
        case .explain: return "Teaching a concept helps you truly understand it."
        case .map: return "Concept mapping activates visual and verbal memory."
        }
    }
    var description: String {
        switch self {
        case .recall: return "Test yourself with flashcards and retry what you missed."
        case .explain: return "Summarize, simplify, and give an example."
        case .map: return "Connect concepts visually to see how ideas relate."
        }
    }
    var sfSymbol: String {
        switch self { case .recall: return "brain.head.profile"; case .explain: return "text.bubble"; case .map: return "point.3.connected.trianglepath.dotted" }
    }
    var baseColor: Color {
        switch self {
        case .recall: return Color(red: 0.96, green: 0.65, blue: 0.55)
        case .explain: return Color(red: 0.95, green: 0.75, blue: 0.85)
        case .map: return Color(red: 0.70, green: 0.82, blue: 0.95)
        }
    }
    var gradient: [Color] {
        switch self {
        case .recall: return [Color(red: 0.96, green: 0.65, blue: 0.55), Color(red: 0.94, green: 0.52, blue: 0.45)]
        case .explain: return [Color(red: 0.95, green: 0.75, blue: 0.85), Color(red: 0.90, green: 0.60, blue: 0.75)]
        case .map: return [Color(red: 0.70, green: 0.82, blue: 0.95), Color(red: 0.55, green: 0.70, blue: 0.90)]
        }
    }
}

enum PlanStyle {
    static let title = "Plan"
    static let subtitle = "Break it down"
    static let description = "Break your session into clear steps."
    static let sfSymbol = "list.bullet.clipboard"
    static let evidenceNote = "Task decomposition lowers cognitive load."
    static let baseColor = Color(red: 0.95, green: 0.88, blue: 0.62)
    static let gradient: [Color] = [
        Color(red: 0.95, green: 0.88, blue: 0.62),
        Color(red: 0.92, green: 0.80, blue: 0.45)
    ]
}
