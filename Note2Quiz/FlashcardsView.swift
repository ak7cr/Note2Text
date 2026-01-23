//
//  FlashcardsView.swift
//  Note2Quiz - Swift Student Challenge
//
//  Swipeable flashcards with flip animation
//

import SwiftUI

struct FlashcardsView: View {
    let flashcards: [Flashcard]
    @State private var currentIndex = 0
    @State private var offset: CGFloat = 0
    @State private var isShowingAnswer = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Progress indicator
                ProgressView(value: Double(currentIndex + 1), total: Double(flashcards.count))
                    .padding(.horizontal)
                
                Text("\(currentIndex + 1) of \(flashcards.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if !flashcards.isEmpty {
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
                                    // Swipe threshold met
                                    if gesture.translation.width > 0 {
                                        // Swipe right - previous card
                                        goToPrevious()
                                    } else {
                                        // Swipe left - next card
                                        goToNext()
                                    }
                                } else {
                                    // Return to center
                                    withAnimation(.spring()) {
                                        offset = 0
                                    }
                                }
                            }
                    )
                    
                    // Tap to flip instruction
                    Text(isShowingAnswer ? "Tap to see question" : "Tap to see answer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                } else {
                    Text("No flashcards available")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Navigation buttons
                HStack(spacing: 40) {
                    Button(action: goToPrevious) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(currentIndex > 0 ? .blue : .gray)
                    }
                    .disabled(currentIndex == 0)
                    
                    Button(action: goToNext) {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(currentIndex < flashcards.count - 1 ? .blue : .gray)
                    }
                    .disabled(currentIndex >= flashcards.count - 1)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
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

// MARK: - Individual Flashcard View
struct FlashcardView: View {
    let flashcard: Flashcard
    @Binding var isShowingAnswer: Bool
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Card background
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            
            // Content
            VStack(spacing: 20) {
                // Label
                Text(isShowingAnswer ? "Answer" : "Question")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.top, 20)
                
                Spacer()
                
                // Main text
                ScrollView {
                    Text(isShowingAnswer ? flashcard.answer : flashcard.question)
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .minimumScaleFactor(0.5)
                }
                
                Spacer()
                
                // Flip icon
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 450)
        .rotation3DEffect(
            .degrees(rotation),
            axis: (x: 0, y: 1, z: 0)
        )
        .onTapGesture {
            flipCard()
        }
    }
    
    private func flipCard() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            rotation += 180
        }
        
        // Change content at halfway point
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isShowingAnswer.toggle()
        }
    }
}

// MARK: - Preview
struct FlashcardsView_Previews: PreviewProvider {
    static var previews: some View {
        FlashcardsView(flashcards: [
            Flashcard(question: "What is SwiftUI?", answer: "A declarative framework for building user interfaces", sourceSentence: "SwiftUI is a declarative framework"),
            Flashcard(question: "What is a View?", answer: "A protocol that represents a piece of UI", sourceSentence: "View protocol represents UI"),
        ])
    }
}
