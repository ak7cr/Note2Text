//
//  Models.swift
//  Note2Quiz - Swift Student Challenge
//
//  Privacy-first learning app models
//

import Foundation

// MARK: - Flashcard Model
struct Flashcard: Identifiable, Codable, Equatable {
    let id: UUID
    let question: String
    let answer: String
    let sourceSentence: String
    
    init(id: UUID = UUID(), question: String, answer: String, sourceSentence: String = "") {
        self.id = id
        self.question = question
        self.answer = answer
        self.sourceSentence = sourceSentence
    }
}

// MARK: - Quiz Question Model
struct QuizQuestion: Identifiable, Codable, Equatable {
    let id: UUID
    let prompt: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
    
    init(id: UUID = UUID(), prompt: String, options: [String], correctIndex: Int, explanation: String) {
        self.id = id
        self.prompt = prompt
        self.options = options
        self.correctIndex = correctIndex
        self.explanation = explanation
    }
    
    var correctAnswer: String {
        options[correctIndex]
    }
}

// MARK: - Topic Model
struct Topic: Identifiable, Codable {
    let id: UUID
    let name: String
    let questions: [QuizQuestion]
    
    init(id: UUID = UUID(), name: String, questions: [QuizQuestion]) {
        self.id = id
        self.name = name
        self.questions = questions
    }
}

// MARK: - Deck Model
struct Deck: Identifiable, Codable, Equatable {
    let id: UUID
    let sourceText: String
    let flashcards: [Flashcard]
    let quizQuestions: [QuizQuestion]
    let createdAt: Date
    
    init(id: UUID = UUID(), sourceText: String, flashcards: [Flashcard], quizQuestions: [QuizQuestion], createdAt: Date = Date()) {
        self.id = id
        self.sourceText = sourceText
        self.flashcards = flashcards
        self.quizQuestions = quizQuestions
        self.createdAt = createdAt
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdAt)
    }
}

// MARK: - Today's Special Daily Selection
struct DailySpecial: Codable {
    let date: String
    let topicName: String
    let questions: [QuizQuestion]
    
    init(date: String, topicName: String, questions: [QuizQuestion]) {
        self.date = date
        self.topicName = topicName
        self.questions = questions
    }
}

// MARK: - Answer State for Quiz
enum AnswerState {
    case notAnswered
    case correct
    case incorrect
}
