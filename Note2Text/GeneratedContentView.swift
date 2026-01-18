//
//  GeneratedContentView.swift
//  Note2Quiz - Swift Student Challenge
//
//  Tabbed view showing generated flashcards and quiz
//

import SwiftUI

struct GeneratedContentView: View {
    let deck: Deck
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Custom tab picker
            HStack(spacing: 0) {
                TabButton(
                    title: "Flashcards",
                    icon: "rectangle.stack.fill",
                    isSelected: selectedTab == 0,
                    count: deck.flashcards.count
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 0
                    }
                }
                
                TabButton(
                    title: "Quiz",
                    icon: "questionmark.circle.fill",
                    isSelected: selectedTab == 1,
                    count: deck.quizQuestions.count
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 1
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            
            Divider()
            
            // Content
            TabView(selection: $selectedTab) {
                FlashcardsTabContent(flashcards: deck.flashcards)
                    .tag(0)
                
                QuizTabContent(quizQuestions: deck.quizQuestions)
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationTitle("Generated Content")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {}) {
                        Label("Created \(deck.formattedDate)", systemImage: "calendar")
                    }
                    .disabled(true)
                    
                    Divider()
                    
                    Button(role: .destructive, action: { dismiss() }) {
                        Label("Close", systemImage: "xmark")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.title3)
                    
                    Text(title)
                        .font(.headline)
                    
                    Text("(\(count))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Rectangle()
                    .fill(isSelected ? Color.blue : Color.clear)
                    .frame(height: 3)
            }
            .foregroundColor(isSelected ? .blue : .secondary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Flashcards Tab Content
struct FlashcardsTabContent: View {
    let flashcards: [Flashcard]
    @State private var currentIndex = 0
    @State private var isShowingAnswer = false
    @State private var offset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 20) {
            if !flashcards.isEmpty {
                // Progress
                VStack(spacing: 8) {
                    ProgressView(value: Double(currentIndex + 1), total: Double(flashcards.count))
                        .padding(.horizontal)
                    
                    Text("Card \(currentIndex + 1) of \(flashcards.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                Spacer()
                
                // Flashcard
                FlashcardView(
                    flashcard: flashcards[currentIndex],
                    isShowingAnswer: $isShowingAnswer
                )
                .padding(.horizontal, 20)
                .offset(x: offset)
                .gesture(
                    DragGesture()
                        .onChanged { gesture in
                            offset = gesture.translation.width
                        }
                        .onEnded { gesture in
                            if abs(gesture.translation.width) > 100 {
                                if gesture.translation.width > 0 {
                                    goToPrevious()
                                } else {
                                    goToNext()
                                }
                            } else {
                                withAnimation(.spring()) {
                                    offset = 0
                                }
                            }
                        }
                )
                
                Text(isShowingAnswer ? "Tap to see question" : "Tap to see answer")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                // Navigation
                HStack(spacing: 40) {
                    Button(action: goToPrevious) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(currentIndex > 0 ? .blue : .gray)
                    }
                    .disabled(currentIndex == 0)
                    
                    Button(action: {
                        withAnimation {
                            currentIndex = 0
                            isShowingAnswer = false
                            offset = 0
                        }
                    }) {
                        Image(systemName: "arrow.counterclockwise.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: goToNext) {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(currentIndex < flashcards.count - 1 ? .blue : .gray)
                    }
                    .disabled(currentIndex >= flashcards.count - 1)
                }
                .padding(.bottom, 20)
            } else {
                ContentUnavailableView(
                    "No Flashcards",
                    systemImage: "rectangle.stack",
                    description: Text("No flashcards were generated from your notes.")
                )
            }
        }
    }
    
    private func goToNext() {
        guard currentIndex < flashcards.count - 1 else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            currentIndex += 1
            isShowingAnswer = false
            offset = 0
        }
    }
    
    private func goToPrevious() {
        guard currentIndex > 0 else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            currentIndex -= 1
            isShowingAnswer = false
            offset = 0
        }
    }
}

// MARK: - Quiz Tab Content
struct QuizTabContent: View {
    let quizQuestions: [QuizQuestion]
    @State private var showQuiz = false
    @State private var hasStarted = false
    
    var body: some View {
        VStack(spacing: 30) {
            if !hasStarted {
                Spacer()
                
                // Quiz preview
                VStack(spacing: 20) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Test Your Knowledge")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Answer \(quizQuestions.count) questions based on your notes")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Multiple choice questions")
                                .font(.subheadline)
                        }
                        
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Instant feedback on each answer")
                                .font(.subheadline)
                        }
                        
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("See your final score")
                                .font(.subheadline)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .padding(.horizontal)
                }
                
                Spacer()
                
                Button(action: {
                    hasStarted = true
                    showQuiz = true
                }) {
                    Text("Start Quiz")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding()
            }
        }
        .fullScreenCover(isPresented: $showQuiz) {
            QuizView(quizQuestions: quizQuestions)
        }
        .onChange(of: showQuiz) { _, newValue in
            if !newValue {
                hasStarted = false
            }
        }
    }
}

// MARK: - Preview
struct GeneratedContentView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            GeneratedContentView(deck: Deck(
                sourceText: "Sample notes",
                flashcards: [
                    Flashcard(question: "What is SwiftUI?", answer: "A declarative UI framework", sourceSentence: "SwiftUI is..."),
                    Flashcard(question: "What is a View?", answer: "A protocol for UI components", sourceSentence: "View is..."),
                ],
                quizQuestions: [
                    QuizQuestion(prompt: "What is SwiftUI?", options: ["Framework", "Language", "Database", "Tool"], correctIndex: 0, explanation: "SwiftUI is Apple's UI framework"),
                ]
            ))
        }
    }
}
