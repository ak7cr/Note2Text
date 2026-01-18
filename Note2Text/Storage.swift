//
//  Storage.swift
//  Note2Quiz - Swift Student Challenge
//
//  Local persistence using UserDefaults
//

import Foundation

class DeckStore: ObservableObject {
    @Published var lastDeck: Deck?
    @Published var dailySpecial: DailySpecial?
    
    private let lastDeckKey = "lastGeneratedDeck"
    private let dailySpecialKey = "todaySpecialQuestions"
    
    init() {
        loadLastDeck()
        loadDailySpecial()
    }
    
    // MARK: - Save and Load Last Deck
    func saveDeck(_ deck: Deck) {
        if let encoded = try? JSONEncoder().encode(deck) {
            UserDefaults.standard.set(encoded, forKey: lastDeckKey)
            DispatchQueue.main.async {
                self.lastDeck = deck
            }
        }
    }
    
    private func loadLastDeck() {
        if let data = UserDefaults.standard.data(forKey: lastDeckKey),
           let deck = try? JSONDecoder().decode(Deck.self, from: data) {
            self.lastDeck = deck
        }
    }
    
    func clearLastDeck() {
        UserDefaults.standard.removeObject(forKey: lastDeckKey)
        DispatchQueue.main.async {
            self.lastDeck = nil
        }
    }
    
    // MARK: - Save and Load Daily Special
    func saveDailySpecial(_ dailySpecial: DailySpecial) {
        if let encoded = try? JSONEncoder().encode(dailySpecial) {
            UserDefaults.standard.set(encoded, forKey: dailySpecialKey)
            DispatchQueue.main.async {
                self.dailySpecial = dailySpecial
            }
        }
    }
    
    private func loadDailySpecial() {
        if let data = UserDefaults.standard.data(forKey: dailySpecialKey),
           let special = try? JSONDecoder().decode(DailySpecial.self, from: data) {
            // Check if it's still today
            let currentDate = getCurrentDateString()
            if special.date == currentDate {
                self.dailySpecial = special
            } else {
                // Generate new daily special
                generateAndSaveNewDailySpecial()
            }
        } else {
            // First time - generate daily special
            generateAndSaveNewDailySpecial()
        }
    }
    
    func refreshDailySpecialIfNeeded() {
        let currentDate = getCurrentDateString()
        if dailySpecial?.date != currentDate {
            generateAndSaveNewDailySpecial()
        }
    }
    
    private func generateAndSaveNewDailySpecial() {
        let newSpecial = TodaySpecialGenerator.generateDailyQuestions()
        saveDailySpecial(newSpecial)
    }
    
    private func getCurrentDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

// MARK: - View Model for Today's Special
class TodaySpecialViewModel: ObservableObject {
    @Published var questions: [QuizQuestion] = []
    @Published var topicName: String = ""
    @Published var selectedAnswers: [UUID: Int] = [:]
    
    private let deckStore: DeckStore
    
    init(deckStore: DeckStore) {
        self.deckStore = deckStore
        loadTodaySpecial()
    }
    
    func loadTodaySpecial() {
        deckStore.refreshDailySpecialIfNeeded()
        
        if let special = deckStore.dailySpecial {
            self.questions = special.questions
            self.topicName = special.topicName
        }
    }
    
    func selectAnswer(for questionId: UUID, optionIndex: Int) {
        selectedAnswers[questionId] = optionIndex
    }
    
    func isAnswered(_ questionId: UUID) -> Bool {
        selectedAnswers[questionId] != nil
    }
    
    func selectedAnswer(for questionId: UUID) -> Int? {
        selectedAnswers[questionId]
    }
}

// MARK: - View Model for Notes Generation
class NotesGeneratorViewModel: ObservableObject {
    @Published var notesText: String = ""
    @Published var isGenerating: Bool = false
    @Published var generatedDeck: Deck?
    
    private let deckStore: DeckStore
    
    init(deckStore: DeckStore) {
        self.deckStore = deckStore
    }
    
    func generateContent() {
        guard !notesText.isEmpty else { return }
        
        isGenerating = true
        
        // Simulate processing delay for better UX
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let result = NotesGenerator.generateFromNotes(self.notesText)
            
            let deck = Deck(
                sourceText: self.notesText,
                flashcards: result.flashcards,
                quizQuestions: result.quizQuestions
            )
            
            self.deckStore.saveDeck(deck)
            self.generatedDeck = deck
            self.isGenerating = false
        }
    }
    
    func reset() {
        notesText = ""
        generatedDeck = nil
        isGenerating = false
    }
}
