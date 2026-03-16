# AI Note Taking App - Clean Architecture

A feature-rich note-taking application that uses Google ML Kit for OCR (Optical Character Recognition) and LLM APIs for automatic summarization.

## 🎯 Features

### Core Features
- **Image Capture & OCR**: Take photos of documents, whiteboards, or lecture slides and automatically extract text using Google ML Kit
- **Text Extraction**: Automatic text recognition from images with support for multiple languages
- **AI Summarization**: Use LLM APIs to automatically summarize key points from your notes
- **Local Storage**: All notes are saved locally to SQLite database for offline access
- **Search Functionality**: Full-text search across note titles, content, and extracted OCR text
- **Offline Support**: Complete offline functionality - all data persisted locally

### UI Features
- Clean Material 3 design
- Image gallery view for captured photos
- Real-time OCR text extraction feedback
- Beautiful summary display with AI insights
- Responsive and intuitive navigation

## 📁 Project Structure

```
lib/
├── core/
│   ├── error/              # Error handling
│   ├── network/            # Network configuration
│   ├── usecase/            # Base usecase classes
│   ├── api/                # API configuration
│   └── services/           # Services (ML Kit, LLM API, Service Locator)
│
├── features/
│   └── journal/
│       ├── domain/         # Business logic (Entities, Repositories, Usecases)
│       │   ├── entities/   # Data models
│       │   ├── repositories/
│       │   └── usecases/
│       │
│       ├── data/           # Data layer (Models, Datasources, Repositories)
│       │   ├── models/
│       │   ├── datasources/
│       │   └── repositories/
│       │
│       └── presentation/   # UI layer (Pages, BLoC, Widgets)
│           ├── bloc/
│           ├── pages/
│           └── widgets/
│
└── main.dart
```

## 🏗️ Architecture

This project follows **Clean Architecture** principles with a clear separation of concerns:

### Layer Responsibilities

1. **Presentation Layer** (UI)
   - Displays data to users
   - Handles user interactions
   - Uses BLoC for state management

2. **Domain Layer** (Business Logic)
   - Contains entities and repository interfaces
   - Defines use cases (business rules)
   - Independent from framework and external libraries

3. **Data Layer** (Data Management)
   - Implements repositories
   - Manages local database (SQLite)
   - Handles remote API calls
   - Data sources (local and remote)

4. **Core Layer** (Shared Utilities)
   - ML Kit service for OCR
   - LLM API service for summarization
   - Service locator for dependency injection
   - Error handling and network configuration

## 🛠️ Technologies Used

- **Flutter**: UI Framework
- **BLoC**: State management pattern
- **Google ML Kit**: Text recognition and OCR
- **Dio**: HTTP client for API calls
- **SQLite**: Local database
- **Image Picker**: Camera and gallery access
- **Equatable**: Value equality
- **UUID**: Unique ID generation

## 📱 Pages

1. **Home Page** - Display all notes with quick preview
2. **Capture Note Page** - Take photos and automatically extract text
3. **Add Note Page** - Manual note creation
4. **Note Detail Page** - Full note view with images, extracted text, and AI summary
5. **Search Notes Page** - Full-text search across all notes

## 🔧 Configuration

### Setup Instructions

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure LLM API**
   Edit `lib/main.dart` and replace:
   - `'your-api-key-here'` with your actual LLM API key
   - `'https://api.openai.com/v1'` with your LLM API base URL

   Supported APIs:
   - OpenAI GPT-3.5/GPT-4
   - Google Gemini
   - Claude (Anthropic)
   - Any other LLM API compatible with the structure

3. **Android Configuration** (for ML Kit)
   The app requires camera permissions and ML Kit models.

4. **iOS Configuration** (for ML Kit)
   Ensure CocoaPods dependencies are installed.

## 📝 Usage

1. **Capture a Note**
   - Tap the "New Note" button
   - Either "Take Photo" or "Pick Image" from gallery
   - The app automatically extracts text using ML Kit
   - Edit the extracted text if needed
   - Save the note

2. **View Notes**
   - Home page displays all saved notes
   - Tap any note to view full details including images and extracted text

3. **Summarize Notes**
   - Open a note detail page
   - Tap "Summarize with AI" button
   - The LLM API generates a summary of key points

4. **Search Notes**
   - Tap the search icon in the AppBar
   - Enter search query
   - Results include matches in title, content, and OCR text
   - Works completely offline

## 🔐 Data Privacy

- All data is stored locally on the device
- No data is synced to cloud servers (optional)
- Images are stored in app's cache directory
- Sensitive configuration (API keys) should never be hardcoded in production

## 🚀 Future Enhancements

- Cloud sync option
- Export notes to PDF
- Handwriting recognition
- Document scanning with multiple pages
- Collaborative note sharing
- Voice notes with transcription
- Tags and categories
- Note encryption

## 📞 Support

For issues or questions, please refer to the inline TODO comments marked throughout the codebase.

## 📄 License

This project is provided as-is for educational purposes.
