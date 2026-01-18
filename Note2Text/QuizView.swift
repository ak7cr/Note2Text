//
//  QuizView.swift
//  Note2Quiz - Swift Student Challenge
//
//  Quiz with scoring and feedback
//

import SwiftUI

struct QuizView: View {
    let quizQuestions: [QuizQuestion]
    @Environment(\.dismiss) var dismiss
    
    @State private var currentQuestionIndex = 0
    @State private var selectedAnswers: [UUID: Int] = [:]
    @State private var showResults = false
    @State private var score = 0
    
    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex < quizQuestions.count else { return nil }
        return quizQuestions[currentQuestionIndex]
    }
    
    var isLastQuestion: Bool {
        currentQuestionIndex == quizQuestions.count - 1
    }
    
    var body: some View {
        NavigationStack {
            if showResults {
                resultsView
            } else {
                quizContentView
            }
        }
    }
    
    // MARK: - Quiz Content View
    private var quizContentView: some View {
        VStack(spacing: 0) {
            // Progress bar
            VStack(spacing: 8) {
                ProgressView(value: Double(currentQuestionIndex + 1), total: Double(quizQuestions.count))
                    .padding(.horizontal)
                
                Text("Question \(currentQuestionIndex + 1) of \(quizQuestions.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top)
            
            // Question content
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let question = currentQuestion {
                        // Question text
                        Text(question.prompt)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Options
                        VStack(spacing: 12) {
                            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                                QuizOptionButton(
                                    option: option,
                                    index: index,
                                    isSelected: selectedAnswers[question.id] == index,
                                    isCorrect: index == question.correctIndex,
                                    showResult: selectedAnswers[question.id] != nil,
                                    onTap: {
                                        selectAnswer(index)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                        
                        // Explanation (if answered)
                        if selectedAnswers[question.id] != nil {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: selectedAnswers[question.id] == question.correctIndex ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(selectedAnswers[question.id] == question.correctIndex ? .green : .red)
                                        .font(.title2)
                                    
                                    Text(selectedAnswers[question.id] == question.correctIndex ? "Correct!" : "Incorrect")
                                        .font(.headline)
                                        .foregroundColor(selectedAnswers[question.id] == question.correctIndex ? .green : .red)
                                }
                                
                                Text(question.explanation)
                                    .font(.body)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedAnswers[question.id] == question.correctIndex ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                            )
                            .padding(.horizontal)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                }
                .padding(.vertical)
            }
            
            // Navigation button
            if selectedAnswers[currentQuestion?.id ?? UUID()] != nil {
                Button(action: {
                    if isLastQuestion {
                        calculateScoreAndShowResults()
                    } else {
                        goToNextQuestion()
                    }
                }) {
                    Text(isLastQuestion ? "See Results" : "Next Question")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding()
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .navigationTitle("Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Exit") {
                    dismiss()
                }
            }
        }
    }
    
    // MARK: - Results View
    private var resultsView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Trophy icon
            Image(systemName: score == quizQuestions.count ? "trophy.fill" : "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundColor(score == quizQuestions.count ? .yellow : .blue)
                .padding()
            
            // Score
            VStack(spacing: 8) {
                Text("Your Score")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("\(score) / \(quizQuestions.count)")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(scoreMessage)
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            // Percentage bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Accuracy")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(Int(percentage))%")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                ProgressView(value: percentage, total: 100)
                    .tint(percentageColor)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
            .padding(.horizontal)
            
            Spacer()
            
            // Action buttons
            VStack(spacing: 12) {
                Button(action: retakeQuiz) {
                    Text("Retake Quiz")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                
                Button(action: { dismiss() }) {
                    Text("Done")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Helper Properties
    private var percentage: Double {
        guard quizQuestions.count > 0 else { return 0 }
        return (Double(score) / Double(quizQuestions.count)) * 100
    }
    
    private var percentageColor: Color {
        if percentage >= 80 { return .green }
        if percentage >= 60 { return .orange }
        return .red
    }
    
    private var scoreMessage: String {
        if score == quizQuestions.count {
            return "Perfect! 🎉"
        } else if percentage >= 80 {
            return "Great job! 👏"
        } else if percentage >= 60 {
            return "Good effort! 💪"
        } else {
            return "Keep practicing! 📚"
        }
    }
    
    // MARK: - Actions
    private func selectAnswer(_ index: Int) {
        guard let question = currentQuestion else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedAnswers[question.id] = index
        }
    }
    
    private func goToNextQuestion() {
        withAnimation {
            currentQuestionIndex += 1
        }
    }
    
    private func calculateScoreAndShowResults() {
        score = 0
        for question in quizQuestions {
            if let selectedAnswer = selectedAnswers[question.id],
               selectedAnswer == question.correctIndex {
                score += 1
            }
        }
        
        withAnimation {
            showResults = true
        }
    }
    
    private func retakeQuiz() {
        withAnimation {
            currentQuestionIndex = 0
            selectedAnswers = [:]
            showResults = false
            score = 0
        }
    }
}

// MARK: - Quiz Option Button
struct QuizOptionButton: View {
    let option: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let onTap: () -> Void
    
    private var backgroundColor: Color {
        if !showResult {
            return isSelected ? Color.blue.opacity(0.15) : Color(.secondarySystemBackground)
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
            return isSelected ? .blue : Color(.systemGray4)
        }
        
        if isCorrect {
            return .green
        } else if isSelected {
            return .red
        }
        return Color(.systemGray4)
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
            HStack(spacing: 16) {
                // Option letter
                Text(optionLetter(for: index))
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(
                            showResult && isCorrect ? Color.green :
                            showResult && isSelected ? Color.red :
                            Color.blue
                        )
                    )
                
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
                        .font(.title2)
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
struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        QuizView(quizQuestions: [
            QuizQuestion(prompt: "What is SwiftUI?", options: ["A JavaScript framework", "Apple's declarative UI framework", "A database", "A testing tool"], correctIndex: 1, explanation: "SwiftUI is Apple's modern framework for building UIs."),
            QuizQuestion(prompt: "What is a View?", options: ["A table", "A protocol representing UI", "A class", "A function"], correctIndex: 1, explanation: "View is a protocol in SwiftUI."),
        ])
    }
}
