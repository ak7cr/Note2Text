//
//  Note2QuizApp.swift
//  Note2Quiz - Swift Student Challenge
//
//  Privacy-first learning app that converts notes into flashcards and quizzes
//  100% offline, no backend, no network calls
//

import SwiftUI

@main
struct Note2QuizApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(.none) // Supports both light and dark mode
        }
    }
}
