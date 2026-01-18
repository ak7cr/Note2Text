//
//  Generator.swift
//  Note2Quiz - Swift Student Challenge
//
//  Lightweight NLP for converting notes to flashcards and quizzes
//

import Foundation

struct NotesGenerator {
    
    // MARK: - Main Generation Function
    static func generateFromNotes(_ text: String) -> (flashcards: [Flashcard], quizQuestions: [QuizQuestion]) {
        // Clean and prepare text
        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanedText.isEmpty else {
            return (flashcards: [], quizQuestions: [])
        }
        
        // Split into sentences
        let sentences = splitIntoSentences(cleanedText)
        
        // Extract keywords for later use
        let keywords = extractKeywords(from: sentences)
        
        // Generate flashcards
        let flashcards = generateFlashcards(from: sentences, keywords: keywords)
        
        // Generate quiz questions from flashcards
        let quizQuestions = generateQuizQuestions(from: flashcards, sentences: sentences, keywords: keywords)
        
        return (flashcards: flashcards, quizQuestions: quizQuestions)
    }
    
    // MARK: - Sentence Splitting
    private static func splitIntoSentences(_ text: String) -> [String] {
        // Split by common sentence endings
        let sentenceEndings = CharacterSet(charactersIn: ".!?")
        var sentences: [String] = []
        
        // Split text by line breaks and periods
        let lines = text.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            if trimmedLine.isEmpty { continue }
            
            // Check if it's a bullet point or numbered list
            if trimmedLine.hasPrefix("-") || trimmedLine.hasPrefix("•") || trimmedLine.hasPrefix("*") {
                sentences.append(trimmedLine.trimmingCharacters(in: CharacterSet(charactersIn: "-•* ")))
            } else {
                // Split by sentence endings
                let components = trimmedLine.components(separatedBy: sentenceEndings)
                for component in components {
                    let clean = component.trimmingCharacters(in: .whitespaces)
                    if clean.count > 10 { // Minimum sentence length
                        sentences.append(clean)
                    }
                }
            }
        }
        
        return sentences.filter { $0.count >= 10 }
    }
    
    // MARK: - Keyword Extraction
    private static func extractKeywords(from sentences: [String]) -> [String] {
        let stopWords = Set([
            "the", "a", "an", "and", "or", "but", "in", "on", "at", "to", "for",
            "of", "with", "by", "from", "as", "is", "are", "was", "were", "be",
            "been", "being", "have", "has", "had", "do", "does", "did", "will",
            "would", "should", "could", "may", "might", "can", "this", "that",
            "these", "those", "it", "its", "which", "who", "what", "where", "when",
            "why", "how", "all", "each", "every", "both", "few", "more", "most",
            "some", "such", "no", "not", "only", "own", "same", "so", "than",
            "too", "very", "s", "t", "just", "don", "now"
        ])
        
        var keywords: [String] = []
        
        for sentence in sentences {
            let words = sentence.lowercased()
                .components(separatedBy: .punctuationCharacters)
                .joined()
                .components(separatedBy: .whitespaces)
                .filter { $0.count >= 3 && !stopWords.contains($0) }
            
            keywords.append(contentsOf: words)
        }
        
        // Remove duplicates and return top keywords
        let uniqueKeywords = Array(Set(keywords))
        return Array(uniqueKeywords.prefix(50))
    }
    
    // MARK: - Flashcard Generation
    private static func generateFlashcards(from sentences: [String], keywords: [String]) -> [Flashcard] {
        var flashcards: [Flashcard] = []
        
        // Pattern 1: "X is Y" or "X are Y" or "X means Y"
        let definitionPatterns = ["is", "are", "means", "refers to", "defined as", "consists of", "includes"]
        
        for sentence in sentences {
            let lowercased = sentence.lowercased()
            
            // Try to find definition patterns
            for pattern in definitionPatterns {
                if let range = lowercased.range(of: pattern) {
                    let subject = String(sentence[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                    let definition = String(sentence[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                    
                    if subject.count >= 3 && definition.count >= 5 {
                        let question = "What \(pattern) \(subject)?"
                        let answer = definition.prefix(1).uppercased() + definition.dropFirst()
                        
                        flashcards.append(Flashcard(
                            question: question,
                            answer: answer,
                            sourceSentence: sentence
                        ))
                        break
                    }
                }
            }
        }
        
        // If we have too few flashcards, generate from keywords
        if flashcards.count < 5 {
            let additionalFlashcards = generateKeywordBasedFlashcards(from: sentences, keywords: keywords, needed: 5 - flashcards.count)
            flashcards.append(contentsOf: additionalFlashcards)
        }
        
        // Ensure exactly 5 flashcards
        return Array(flashcards.prefix(5))
    }
    
    private static func generateKeywordBasedFlashcards(from sentences: [String], keywords: [String], needed: Int) -> [Flashcard] {
        var flashcards: [Flashcard] = []
        
        for keyword in keywords.prefix(needed) {
            // Find sentences containing this keyword
            let relevantSentences = sentences.filter { $0.lowercased().contains(keyword.lowercased()) }
            
            if let sentence = relevantSentences.first {
                let question = "What is \(keyword.capitalized)?"
                let answer = sentence
                
                flashcards.append(Flashcard(
                    question: question,
                    answer: answer,
                    sourceSentence: sentence
                ))
            }
        }
        
        // Fill with generic questions if still needed
        while flashcards.count < needed && flashcards.count < sentences.count {
            let sentence = sentences[flashcards.count]
            let words = sentence.split(separator: " ")
            if let keyword = words.first(where: { $0.count >= 4 }) {
                flashcards.append(Flashcard(
                    question: "Explain: \(keyword)",
                    answer: sentence,
                    sourceSentence: sentence
                ))
            }
        }
        
        return flashcards
    }
    
    // MARK: - Quiz Question Generation
    private static func generateQuizQuestions(from flashcards: [Flashcard], sentences: [String], keywords: [String]) -> [QuizQuestion] {
        var quizQuestions: [QuizQuestion] = []
        
        // Convert each flashcard to an MCQ
        for flashcard in flashcards.prefix(5) {
            let correctAnswer = flashcard.answer
            
            // Generate 3 distractors
            let distractors = generateDistractors(
                correctAnswer: correctAnswer,
                from: sentences,
                keywords: keywords,
                existing: [correctAnswer]
            )
            
            // Combine and shuffle options
            var options = [correctAnswer] + distractors
            options.shuffle()
            
            // Find correct index
            let correctIndex = options.firstIndex(of: correctAnswer) ?? 0
            
            quizQuestions.append(QuizQuestion(
                prompt: flashcard.question,
                options: options,
                correctIndex: correctIndex,
                explanation: "From your notes: \(flashcard.sourceSentence.prefix(100))..."
            ))
        }
        
        return Array(quizQuestions.prefix(5))
    }
    
    private static func generateDistractors(correctAnswer: String, from sentences: [String], keywords: [String], existing: [String]) -> [String] {
        var distractors: [String] = []
        let maxLength = min(correctAnswer.count + 20, 100)
        
        // Strategy 1: Use other sentences
        for sentence in sentences.shuffled() {
            if !existing.contains(sentence) && 
               !sentence.lowercased().contains(correctAnswer.lowercased()) &&
               sentence.count < maxLength {
                distractors.append(String(sentence.prefix(maxLength)))
                if distractors.count >= 3 { break }
            }
        }
        
        // Strategy 2: Generate plausible alternatives using keywords
        while distractors.count < 3 {
            let randomKeywords = keywords.shuffled().prefix(3)
            let synthetic = "A process involving \(randomKeywords.joined(separator: ", "))"
            if !existing.contains(synthetic) {
                distractors.append(synthetic)
            }
        }
        
        // Ensure we have exactly 3 distractors
        if distractors.count > 3 {
            distractors = Array(distractors.prefix(3))
        }
        
        // Fallback generic distractors
        let genericDistractors = [
            "This concept is not related to the topic",
            "An unrelated term from different context",
            "Not applicable to this subject"
        ]
        
        while distractors.count < 3 {
            let generic = genericDistractors[distractors.count % genericDistractors.count]
            if !existing.contains(generic) {
                distractors.append(generic)
            }
        }
        
        return Array(distractors.prefix(3))
    }
}

// MARK: - Today's Special Generator
struct TodaySpecialGenerator {
    
    static func generateDailyQuestions() -> DailySpecial {
        let dateString = getCurrentDateString()
        
        // Use date as seed for deterministic randomness
        let seed = dateString.hashValue
        var generator = SeededRandomGenerator(seed: seed)
        
        // Pick a random topic
        let randomTopicIndex = Int(generator.next() % UInt64(CuratedData.topics.count))
        let selectedTopic = CuratedData.topics[randomTopicIndex]
        
        // Pick 3 random questions from the topic
        var selectedQuestions: [QuizQuestion] = []
        var usedIndices = Set<Int>()
        
        while selectedQuestions.count < 3 && selectedQuestions.count < selectedTopic.questions.count {
            let randomIndex = Int(generator.next() % UInt64(selectedTopic.questions.count))
            if !usedIndices.contains(randomIndex) {
                selectedQuestions.append(selectedTopic.questions[randomIndex])
                usedIndices.insert(randomIndex)
            }
        }
        
        return DailySpecial(
            date: dateString,
            topicName: selectedTopic.name,
            questions: selectedQuestions
        )
    }
    
    private static func getCurrentDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

// MARK: - Seeded Random Generator
struct SeededRandomGenerator {
    private var state: UInt64
    
    init(seed: Int) {
        self.state = UInt64(truncatingIfNeeded: seed)
    }
    
    mutating func next() -> UInt64 {
        // Linear congruential generator
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
