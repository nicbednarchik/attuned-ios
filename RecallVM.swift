import SwiftUI

struct Flashcard: Identifiable {
    let id: UUID
    var question: String
    var answer: String
    var correct: Bool? = nil

    init(id: UUID = UUID(), question: String, answer: String) {
        self.id = id
        self.question = question
        self.answer = answer
    }
}

class RecallVM: ObservableObject {
    @Published var cards: [Flashcard] = []
    @Published var deckIdx = 0
    @Published var flipped = false
    @Published var inSession = false
    @Published var sessionCardCount: Int = 3 {
        didSet {
            if sessionCardCount != oldValue {
                syncCardSlots()
            }
        }
    }

    /// Whether this is the very first time the user opened Recall
    let isFirstUse: Bool

    private var deck: [Flashcard] = []

    // Example cards shown only on first launch
    private static let exampleCards: [Flashcard] = [
        Flashcard(question: "What is photosynthesis?", answer: "The process plants use to convert sunlight, water, and CO₂ into glucose and oxygen."),
        Flashcard(question: "What are the three states of matter?", answer: "Solid, liquid, and gas."),
        Flashcard(question: "What is the powerhouse of the cell?", answer: "The mitochondria."),
    ]

    init() {
        let firstUse = !Store.shared.recallUsed
        self.isFirstUse = firstUse

        if firstUse {
            self.cards = RecallVM.exampleCards
        } else {
            // Start with 3 blank cards
            self.cards = (0..<3).map { _ in Flashcard(question: "", answer: "") }
        }
    }

    // MARK: - Sync card slots to picker

    /// Adjusts the cards array to match sessionCardCount.
    /// - Keeps existing cards (preserving what the user typed)
    /// - Adds blank cards if the new count is higher
    /// - Removes cards from the end if the new count is lower (only removes blank ones first)
    func syncCardSlots() {
        let target = sessionCardCount

        if cards.count < target {
            // Add blank cards at the end
            let needed = target - cards.count
            for _ in 0..<needed {
                cards.append(Flashcard(question: "", answer: ""))
            }
        } else if cards.count > target {
            // Remove from the end, preferring to drop blank cards
            while cards.count > target {
                cards.removeLast()
            }
        }
    }

    // MARK: - Computed

    var card: Flashcard? {
        deckIdx < deck.count ? deck[deckIdx] : nil
    }

    var progressLabel: String {
        deck.isEmpty ? "0/0" : "\(min(deckIdx + 1, deck.count))/\(deck.count)"
    }

    var hits: Int {
        deck.filter { $0.correct == true }.count
    }

    var misses: Int {
        deck.filter { $0.correct == false }.count
    }

    var sessionDone: Bool {
        inSession && deckIdx >= deck.count
    }

    /// Number of cards that actually have content
    var filledCount: Int {
        cards.filter { !$0.question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !$0.answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count
    }

    // MARK: - Card Editing

    func clearCards() {
        cards = (0..<sessionCardCount).map { _ in Flashcard(question: "", answer: "") }
    }

    func updateQuestion(for card: Flashcard, to text: String) {
        if let index = cards.firstIndex(where: { $0.id == card.id }) {
            cards[index].question = text
        }
    }

    func updateAnswer(for card: Flashcard, to text: String) {
        if let index = cards.firstIndex(where: { $0.id == card.id }) {
            cards[index].answer = text
        }
    }

    // MARK: - Session

    func begin() {
        Store.shared.recallUsed = true

        // Only use cards that have content
        let filled = cards.filter {
            !$0.question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !$0.answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        deck = filled.shuffled()
        for i in deck.indices { deck[i].correct = nil }
        deckIdx = 0
        flipped = false
        inSession = true
    }

    func flip() {
        flipped.toggle()
    }

    func mark(correct: Bool) {
        guard deckIdx < deck.count else { return }
        deck[deckIdx].correct = correct

        if let i = cards.firstIndex(where: { $0.id == deck[deckIdx].id }) {
            cards[i].correct = correct
        }
        flipped = false
        deckIdx += 1
    }

    func retry() {
        let missed = deck.filter { $0.correct == false }
        guard !missed.isEmpty else { return }
        deck = missed.shuffled()
        for i in deck.indices { deck[i].correct = nil }
        deckIdx = 0
        flipped = false
    }

    func back() {
        inSession = false
        deckIdx = 0
        flipped = false
        deck = []
    }
}
