# Note2Quiz - Swift Student Challenge

A privacy-first learning app that transforms study notes into interactive flashcards and quizzes. Built entirely with SwiftUI for the Swift Student Challenge.

## 🌟 Features

### 📱 Core Functionality
- **Today's Special**: Daily curated quiz with 3 random questions from 10 educational topics
- **Notes to Learning**: Paste study notes and generate 5 flashcards + 5 quiz questions
- **Flashcards**: Swipeable cards with smooth flip animation
- **Interactive Quiz**: Multiple-choice questions with instant feedback and scoring
- **Continue Learning**: Quick access to last generated content

### 🔒 Privacy First
- **100% Offline**: No internet connection required
- **Local Processing**: All AI/NLP happens on-device
- **No Data Collection**: Your notes never leave your device
- **UserDefaults Storage**: Simple local persistence

### 🎨 User Experience
- Clean, modern SwiftUI design
- Smooth animations and transitions
- Support for both light and dark mode
- Accessible design with clear typography
- iPad and iPhone compatible

## 📂 Project Structure

```
Note2Quiz/
├── Note2QuizApp.swift           # Main app entry point
├── Models.swift                 # Data models (Flashcard, QuizQuestion, Deck, etc.)
├── CuratedData.swift            # 10 topics × 15 questions curated bank
├── Generator.swift              # Lightweight NLP for notes → content
├── Storage.swift                # UserDefaults persistence + ViewModels
├── HomeView.swift               # Main screen with all sections
├── TodaySpecialView.swift       # Daily curated questions
├── NotesInputView.swift         # Text input for notes
├── GeneratedContentView.swift   # Tabbed view for flashcards/quiz
├── FlashcardsView.swift         # Swipeable flashcards with flip
├── QuizView.swift               # Quiz with scoring
└── README.md                    # This file
```

## 🧠 How It Works

### Daily Special Algorithm
Uses deterministic randomness based on date (YYYY-MM-DD):
- Date string → hash value → seed
- Picks random topic + 3 unique questions
- Refreshes automatically each day

### Notes to Content Generation (Lightweight NLP)

**Step 1: Text Processing**
- Split text into sentences
- Remove stop words
- Extract keywords (nouns, verbs)

**Step 2: Concept Detection**
- Identify definitions: "X is Y", "X means Y"
- Find cause-effect statements
- Extract facts and lists

**Step 3: Flashcard Generation**
- Definition sentences → Q/A pairs
- Keyword-based questions for additional cards
- Minimum 5 flashcards

**Step 4: Quiz Generation**
- Convert flashcards to MCQs
- Generate 3 distractors per question:
  - Use other sentences from notes
  - Create synthetic distractors from keywords
  - Shuffle options
- Include explanations with source sentences

**Step 5: Fallback Handling**
- For short inputs: generic questions from keywords
- Ensures app never crashes on insufficient content

## 🎯 Technical Highlights

### SwiftUI Architecture (MVVM)
- **Models**: Clean data structures with Codable
- **ViewModels**: ObservableObject classes managing state
- **Views**: Pure SwiftUI, no UIKit dependencies

### Key Technologies
- NavigationStack for navigation
- TabView for content switching
- Custom animations (flip, swipe, fade)
- UserDefaults for simple persistence
- No external dependencies

### Performance
- Lightweight NLP runs instantly
- No network delays
- Smooth 60fps animations
- Memory efficient

## 🚀 How to Run

### Option 1: Swift Playgrounds (Recommended for WWDC)
1. Copy all `.swift` files into Swift Playgrounds
2. Ensure `Note2QuizApp.swift` has `@main` attribute
3. Run in Playgrounds on iPad or Mac

### Option 2: Xcode
1. Create new SwiftUI project
2. Add all files to project
3. Build and run on simulator or device

## 📚 Educational Topics (Curated Data)

1. SwiftUI Basics
2. iOS Development
3. Data Structures
4. Algorithms
5. App Design
6. Programming Concepts
7. Mobile Development
8. Swift Language
9. App Privacy & Security
10. Student Life & Learning

Each topic contains 15+ multiple-choice questions with explanations.

## 🎓 Swift Student Challenge Alignment

### Innovation
- Novel approach to study tools with on-device NLP
- Combines curated content with user-generated learning

### Technical Accomplishment
- Pure SwiftUI implementation
- Custom NLP algorithm without external frameworks
- Deterministic daily randomization

### Design
- Intuitive, accessible interface
- Smooth animations enhance learning experience
- Privacy-first approach

### Delight Factor
- Surprise daily questions keep users engaged
- Instant feedback motivates learning
- Beautiful gradient designs

## 🔮 Future Enhancements (Optional)

- [ ] Spaced repetition algorithm
- [ ] Study streak tracking
- [ ] Export flashcards as PDF
- [ ] Voice input for notes
- [ ] Difficulty levels
- [ ] More topic categories

## 📝 License

Created for Swift Student Challenge 2026. All rights reserved.

## 👨‍💻 About

This app demonstrates:
- Advanced SwiftUI skills
- Understanding of iOS design patterns
- Privacy-conscious development
- Educational technology innovation
- Clean, maintainable code architecture

Built with ❤️ for learning and privacy.
