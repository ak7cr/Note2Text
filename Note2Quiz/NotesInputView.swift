//
//  NotesInputView.swift
//  Note2Quiz - Swift Student Challenge
//
//  View for pasting and processing study notes
//

import SwiftUI

struct NotesInputView: View {
    @ObservedObject var viewModel: NotesGeneratorViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var showingGeneratedContent = false
    @FocusState private var isTextEditorFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Instructions
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(.yellow)
                        Text("How it works")
                            .font(.headline)
                    }
                    
                    Text("Paste your study notes below. The app will analyze them and generate flashcards and quiz questions to help you learn.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                            Text("Works best with definitions and facts")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                            Text("Supports bullet points and paragraphs")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                            Text("100% private - processed on your device")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemBackground))
                )
                .padding()
                
                // Text editor
                ZStack(alignment: .topLeading) {
                    if viewModel.notesText.isEmpty {
                        Text("Paste your notes here...\n\nExample:\n• SwiftUI is Apple's modern UI framework\n• It uses declarative syntax\n• Views are structs that conform to the View protocol")
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 12)
                            .allowsHitTesting(false)
                    }
                    
                    TextEditor(text: $viewModel.notesText)
                        .focused($isTextEditorFocused)
                        .padding(4)
                        .scrollContentBackground(.hidden)
                }
                .frame(maxHeight: .infinity)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
                .padding(.horizontal)
                
                // Character count
                Text("\(viewModel.notesText.count) characters")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal)
                    .padding(.top, 4)
                
                // Generate button
                Button(action: generateContent) {
                    HStack {
                        if viewModel.isGenerating {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "sparkles")
                        }
                        
                        Text(viewModel.isGenerating ? "Generating..." : "Generate Flashcards + Quiz")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(canGenerate ? Color.blue : Color.gray)
                    )
                }
                .disabled(!canGenerate)
                .padding()
            }
            .navigationTitle("Create from Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !viewModel.notesText.isEmpty {
                        Button("Clear") {
                            withAnimation {
                                viewModel.notesText = ""
                            }
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $showingGeneratedContent) {
                if let deck = viewModel.generatedDeck {
                    GeneratedContentView(deck: deck)
                }
            }
            .onChange(of: viewModel.generatedDeck) { _, newValue in
                if newValue != nil {
                    showingGeneratedContent = true
                }
            }
        }
    }
    
    private var canGenerate: Bool {
        !viewModel.notesText.isEmpty && 
        viewModel.notesText.count >= 50 && 
        !viewModel.isGenerating
    }
    
    private func generateContent() {
        isTextEditorFocused = false
        viewModel.generateContent()
    }
}

// MARK: - Preview
struct NotesInputView_Previews: PreviewProvider {
    static var previews: some View {
        let deckStore = DeckStore()
        let viewModel = NotesGeneratorViewModel(deckStore: deckStore)
        
        NotesInputView(viewModel: viewModel)
    }
}
