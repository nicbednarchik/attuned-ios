import Foundation

enum QuizBank {
    static let questions: [QuizQuestion] = [
        QuizQuestion(text: "You just learned something new. What do you do first?", answers: [
            QuizAnswer(text: "Close my notes and try to remember it", scores: [.recall: 3, .explain: 1]),
            QuizAnswer(text: "Try explaining it out loud", scores: [.explain: 3, .recall: 1]),
            QuizAnswer(text: "Sketch out how it connects to other ideas", scores: [.map: 3, .explain: 1]),
            QuizAnswer(text: "Reorganize everything visually", scores: [.map: 2, .recall: 2]),
        ]),
        QuizQuestion(text: "You have a big exam coming up. What's your first step?", answers: [
            QuizAnswer(text: "Make flashcards and quiz myself", scores: [.recall: 3, .explain: 1]),
            QuizAnswer(text: "Write out summaries in my own words", scores: [.explain: 3, .recall: 1]),
            QuizAnswer(text: "Map out how all the topics relate", scores: [.map: 3, .explain: 1]),
            QuizAnswer(text: "Reread my notes and highlight important ideas", scores: [.recall: 3, .map: 1]),
        ]),
        QuizQuestion(text: "Class just ended. What are you doing with your notes?", answers: [
            QuizAnswer(text: "Trying to remember the main ideas without looking", scores: [.recall: 3]),
            QuizAnswer(text: "Rewriting them so they actually make sense", scores: [.explain: 3]),
            QuizAnswer(text: "Drawing arrows between related ideas", scores: [.map: 3]),
            QuizAnswer(text: "Putting things in my own words", scores: [.explain: 2, .recall: 2]),
        ]),
        QuizQuestion(text: "What's your biggest struggle with studying?", answers: [
            QuizAnswer(text: "I read it but then forget everything", scores: [.recall: 3, .explain: 1]),
            QuizAnswer(text: "I memorize concepts but don't really get it", scores: [.explain: 3, .map: 1]),
            QuizAnswer(text: "I can't see how things fit together", scores: [.map: 3, .explain: 1]),
            QuizAnswer(text: "There's just so much material it's overwhelming", scores: [.map: 2, .recall: 2]),
        ]),
        QuizQuestion(text: "You're completely stuck on a concept. What do you do?", answers: [
            QuizAnswer(text: "Keep rereading and testing myself on it", scores: [.recall: 3]),
            QuizAnswer(text: "Try to explain it like I'm teaching a friend", scores: [.explain: 3, .recall: 1]),
            QuizAnswer(text: "Look for a diagram or try to picture it", scores: [.map: 3, .explain: 1]),
            QuizAnswer(text: "Write about it until it starts making sense", scores: [.explain: 2, .recall: 2]),
        ]),
        QuizQuestion(text: "What does your dream study setup look like?", answers: [
            QuizAnswer(text: "A stack of flashcards and a quiet room", scores: [.recall: 3]),
            QuizAnswer(text: "A whiteboard where I can explain things", scores: [.explain: 3]),
            QuizAnswer(text: "Sticky notes I can move around and connect", scores: [.map: 3]),
            QuizAnswer(text: "Color coded notes with clear sections", scores: [.map: 2, .recall: 2]),
        ]),
        QuizQuestion(text: "How do you know when you actually understand something?", answers: [
            QuizAnswer(text: "I can answer questions about it without my notes", scores: [.recall: 3, .explain: 1]),
            QuizAnswer(text: "I could teach it to someone who's never seen it", scores: [.explain: 3, .recall: 1]),
            QuizAnswer(text: "I can see how it connects to the bigger picture", scores: [.map: 3]),
            QuizAnswer(text: "I can sum it up in a few sentences", scores: [.explain: 2, .recall: 2]),
        ]),
    ]
}
