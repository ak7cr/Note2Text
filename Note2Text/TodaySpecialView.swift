//
//  TodaySpecialView.swift
//  Note2Quiz - Swift Student Challenge
//
//  View showing Today's Special questions
//

import SwiftUI

struct TodaySpecialView: View {
    @ObservedObject var viewModel: TodaySpecialViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Today's Special")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Daily curated questions from: \(viewModel.topicName)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Questions
                    ForEach(Array(viewModel.questions.enumerated()), id: \.element.id) { index, question in
                        QuestionCard(
                            question: question,
                            questionNumber: index + 1,
                            selectedAnswer: viewModel.selectedAnswer(for: question.id),
                            onSelectAnswer: { optionIndex in
                                viewModel.selectAnswer(for: question.id, optionIndex: optionIndex)
                            }
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 20)
            }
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
}

// MARK: - Question Card Component
struct QuestionCard: View {
    let question: QuizQuestion
    let questionNumber: Int
    let selectedAnswer: Int?
    let onSelectAnswer: (Int) -> Void
    
    @State private var showExplanation = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Question Number and Prompt
            VStack(alignment: .leading, spacing: 8) {
                Text("Question \(questionNumber)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                Text(question.prompt)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Options
            VStack(spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    OptionButton(
                        option: option,
                        index: index,
                        isSelected: selectedAnswer == index,
                        isCorrect: index == question.correctIndex,
                        showResult: selectedAnswer != nil,
                        onTap: {
                            if selectedAnswer == nil {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    onSelectAnswer(index)
                                    showExplanation = true
                                }
                            }
                        }
                    )
                }
            }
            
            // Explanation (shown after answering)
            if showExplanation, selectedAnswer != nil {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: selectedAnswer == question.correctIndex ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(selectedAnswer == question.correctIndex ? .green : .red)
                        
                        Text(selectedAnswer == question.correctIndex ? "Correct!" : "Incorrect")
                            .font(.headline)
                            .foregroundColor(selectedAnswer == question.correctIndex ? .green : .red)
                    }
                    
                    Text(question.explanation)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(selectedAnswer == question.correctIndex ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
}

// MARK: - Option Button Component
struct OptionButton: View {
    let option: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let onTap: () -> Void
    
    private var backgroundColor: Color {
        if !showResult {
            return isSelected ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground)
        }
        
        if isCorrect {
            return Color.green.opacity(0.2)
        } else if isSelected {
            return Color.red.opacity(0.2)
        }
        return Color(.secondarySystemBackground)
    }
    
    private var borderColor: Color {
        if !showResult {
            return isSelected ? .blue : .clear
        }
        
        if isCorrect {
            return .green
        } else if isSelected {
            return .red
        }
        return .clear
    }
    
    private var icon: String? {
        if !showResult { return nil }
        
        if isCorrect {
            return "checkmark.circle.fill"
        } else if isSelected {
            return "xmark.circle.fill"
        }
        return nil
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Option letter
                Text(optionLetter(for: index))
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(showResult && isCorrect ? Color.green : Color.blue))
                
                // Option text
                Text(option)
                    .font(.body)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
                
                // Result icon
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(isCorrect ? .green : .red)
                        .font(.title3)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .disabled(showResult)
        .buttonStyle(PlainButtonStyle())
    }
    
    private func optionLetter(for index: Int) -> String {
        let letters = ["A", "B", "C", "D"]
        return letters[min(index, letters.count - 1)]
    }
}

// MARK: - Preview
struct TodaySpecialView_Previews: PreviewProvider {
    static var previews: some View {
        let deckStore = DeckStore()
        let viewModel = TodaySpecialViewModel(deckStore: deckStore)
        
        TodaySpecialView(viewModel: viewModel)
    }
}
