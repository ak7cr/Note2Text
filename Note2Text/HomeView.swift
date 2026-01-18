//
//  HomeView.swift
//  Note2Quiz - Swift Student Challenge
//
//  Main home screen with Today's Special, Create from Notes, and Continue Learning
//

import SwiftUI

struct HomeView: View {
    @StateObject private var deckStore = DeckStore()
    @StateObject private var todaySpecialViewModel: TodaySpecialViewModel
    @StateObject private var notesGeneratorViewModel: NotesGeneratorViewModel
    
    @State private var showingTodaySpecialFull = false
    @State private var showingNotesInput = false
    @State private var showingContinueLearning = false
    
    init() {
        let store = DeckStore()
        _deckStore = StateObject(wrappedValue: store)
        _todaySpecialViewModel = StateObject(wrappedValue: TodaySpecialViewModel(deckStore: store))
        _notesGeneratorViewModel = StateObject(wrappedValue: NotesGeneratorViewModel(deckStore: store))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Note2Quiz")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        Text("Transform your notes into learning tools")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    .padding(.horizontal)
                    
                    // Section 1: Today's Special
                    TodaySpecialSection(
                        viewModel: todaySpecialViewModel,
                        showingFull: $showingTodaySpecialFull
                    )
                    
                    // Section 2: Create from Notes
                    CreateFromNotesSection(
                        showingNotesInput: $showingNotesInput
                    )
                    
                    // Section 3: Continue Learning (if exists)
                    if deckStore.lastDeck != nil {
                        ContinueLearningSection(
                            deck: deckStore.lastDeck!,
                            showingContent: $showingContinueLearning
                        )
                    }
                    
                    // Footer
                    VStack(spacing: 8) {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.shield.fill")
                                .font(.caption)
                            Text("100% Private & Offline")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.green)
                        
                        Text("All processing happens on your device")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingTodaySpecialFull) {
                TodaySpecialView(viewModel: todaySpecialViewModel)
            }
            .sheet(isPresented: $showingNotesInput) {
                NotesInputView(viewModel: notesGeneratorViewModel)
            }
            .navigationDestination(isPresented: $showingContinueLearning) {
                if let deck = deckStore.lastDeck {
                    GeneratedContentView(deck: deck)
                }
            }
            .refreshable {
                todaySpecialViewModel.loadTodaySpecial()
            }
        }
    }
}

// MARK: - Today's Special Section
struct TodaySpecialSection: View {
    @ObservedObject var viewModel: TodaySpecialViewModel
    @Binding var showingFull: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section header
            HStack {
                Image(systemName: "star.circle.fill")
                    .foregroundColor(.yellow)
                    .font(.title2)
                
                Text("Today's Special")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            .padding(.horizontal)
            
            Text("Daily curated quiz from: \(viewModel.topicName)")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            // Preview of first question
            if let firstQuestion = viewModel.questions.first {
                QuestionPreviewCard(
                    question: firstQuestion,
                    selectedAnswer: viewModel.selectedAnswer(for: firstQuestion.id),
                    onSelectAnswer: { index in
                        viewModel.selectAnswer(for: firstQuestion.id, optionIndex: index)
                    }
                )
                .padding(.horizontal)
            }
            
            // See more button
            Button(action: { showingFull = true }) {
                HStack {
                    Text("See all \(viewModel.questions.count) questions")
                        .fontWeight(.semibold)
                    
                    Image(systemName: "arrow.right")
                }
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.1))
                )
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
        )
        .padding(.horizontal)
    }
}

// MARK: - Question Preview Card
struct QuestionPreviewCard: View {
    let question: QuizQuestion
    let selectedAnswer: Int?
    let onSelectAnswer: (Int) -> Void
    
    @State private var showExplanation = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.prompt)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            
            VStack(spacing: 8) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    Button(action: {
                        if selectedAnswer == nil {
                            withAnimation {
                                onSelectAnswer(index)
                                showExplanation = true
                            }
                        }
                    }) {
                        HStack {
                            Text(option)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)
                            
                            Spacer()
                            
                            if selectedAnswer != nil {
                                if index == question.correctIndex {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                } else if selectedAnswer == index {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    selectedAnswer == nil ? Color(.tertiarySystemBackground) :
                                    index == question.correctIndex ? Color.green.opacity(0.2) :
                                    selectedAnswer == index ? Color.red.opacity(0.2) :
                                    Color(.tertiarySystemBackground)
                                )
                        )
                    }
                    .disabled(selectedAnswer != nil)
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            if showExplanation {
                HStack(spacing: 8) {
                    Image(systemName: selectedAnswer == question.correctIndex ? "checkmark.circle.fill" : "info.circle.fill")
                        .foregroundColor(selectedAnswer == question.correctIndex ? .green : .blue)
                    
                    Text(question.explanation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
        )
    }
}

// MARK: - Create from Notes Section
struct CreateFromNotesSection: View {
    @Binding var showingNotesInput: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
                
                Text("Create from Notes")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            .padding(.horizontal)
            
            Text("Paste your study notes and we'll generate flashcards and quiz questions")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            Button(action: { showingNotesInput = true }) {
                HStack {
                    Image(systemName: "square.and.pencil")
                        .font(.title3)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Paste Your Notes")
                            .font(.headline)
                        
                        Text("Generate 5 flashcards + 5 quiz questions")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title)
                }
                .foregroundColor(.white)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
        )
        .padding(.horizontal)
    }
}

// MARK: - Continue Learning Section
struct ContinueLearningSection: View {
    let deck: Deck
    @Binding var showingContent: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(.green)
                    .font(.title2)
                
                Text("Continue Learning")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            .padding(.horizontal)
            
            Text("Last generated: \(deck.formattedDate)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                // Quick stats
                HStack(spacing: 20) {
                    StatBadge(icon: "rectangle.stack.fill", count: deck.flashcards.count, label: "Flashcards")
                    StatBadge(icon: "questionmark.circle.fill", count: deck.quizQuestions.count, label: "Questions")
                }
                .padding(.horizontal)
                
                // Action buttons
                HStack(spacing: 12) {
                    Button(action: { showingContent = true }) {
                        HStack {
                            Image(systemName: "rectangle.stack.fill")
                            Text("Flashcards")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    
                    Button(action: { showingContent = true }) {
                        HStack {
                            Image(systemName: "brain.head.profile")
                            Text("Quiz")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
        )
        .padding(.horizontal)
    }
}

// MARK: - Stat Badge
struct StatBadge: View {
    let icon: String
    let count: Int
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                
                Text("\(count)")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.tertiarySystemBackground))
        )
    }
}

// MARK: - Preview
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
