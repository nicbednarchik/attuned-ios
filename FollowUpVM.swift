import SwiftUI

enum FollowUpFilter: String, CaseIterable {
    case all = "All"
    case open = "Open"
    case resolved = "Resolved"
}

class FollowUpVM: ObservableObject {
    @Published var items: [FollowUpItem] = []
    @Published var filter: FollowUpFilter = .all
    @Published var showSheet = false
    @Published var newTitle = ""
    @Published var newBody = ""
    @Published var newColorTag: Int = 0

    var filtered: [FollowUpItem] {
        let sorted = items.sorted { $0.createdAt > $1.createdAt }
        switch filter {
        case .all: return sorted
        case .open: return sorted.filter { !$0.isResolved }
        case .resolved: return sorted.filter { $0.isResolved }
        }
    }

    var openCount: Int {
        items.filter { !$0.isResolved }.count
    }

    init() {
        items = Store.shared.followUps
    }

    func add() {
        let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let item = FollowUpItem(
            title: trimmed,
            body: newBody.trimmingCharacters(in: .whitespaces),
            colorTag: newColorTag
        )
        items.append(item)
        save()
        clear()
    }

    func toggle(_ item: FollowUpItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isResolved.toggle()
            save()
        }
    }

    func delete(_ item: FollowUpItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func clear() {
        newTitle = ""
        newBody = ""
        newColorTag = 0
        showSheet = false
    }

    private func save() {
        Store.shared.followUps = items
    }
}
