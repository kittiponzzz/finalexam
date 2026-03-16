# Flutter AI Note-Taking App

A production-ready Flutter application demonstrating Clean Architecture, state management with BLoC, cross-platform compatibility, and AI-powered features using Google Gemini API.

## Features

- 📝 Create & manage notes with images
- 📸 Capture photos or pick from gallery
- 🎮 OCR text extraction from images using Google ML Kit
- 🤖 AI-powered note summarization using Google Gemini
- 🔍 Full-text search across notes
- 💾 Local SQLite database with Hive key-value store
- ✅ Form validation with formz
- 🎨 Custom animations
- 📱 Cross-platform support (Web, Android, iOS, Windows, macOS, Linux)
- ⚡ Hot reload and hot restart support

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── services/           # Service layer (ServiceLocator, LlmApi, MlKit, etc.)
│   └── utils/              # Utilities (ImageLoader, validators, etc.)
├── features/
│   └── journal/
│       ├── data/           # Data sources, models, repositories
│       ├── domain/         # Entities, repositories (interfaces), use cases
│       └── presentation/   # Pages, BLoC, widgets
```

## Environment Variables

This project uses a `.env` file to manage sensitive configuration like API keys.

### Setup Instructions

1. Create a `.env` file in the project root (copy from `.env.example`):
   ```bash
   cp .env.example .env
   ```

2. Add your configuration:
   ```env
   LLM_API_KEY=your_google_gemini_api_key_here
   LLM_BASE_URL=https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent
   ```

3. Get Google Gemini API key:
   - Visit https://ai.google.dev
   - Create a new API key for the Gemini API
   - Add it to your `.env` file

### Security Note

⚠️ **Never commit `.env` file to version control!** It's already added to `.gitignore`. Always use `.env.example` as a template for other developers.

## Getting Started

### Prerequisites

- Flutter 3.10.4 or higher
- Dart 3.10.4 or higher

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd flutter_exam
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure environment variables:**
   ```bash
   cp .env.example .env
   # Edit .env with your API credentials
   ```

4. **Run the app:**
   ```bash
   # Web (Chrome)
   flutter run -d chrome
   
   # Web (Edge)
   flutter run -d edge
   
   # Android
   flutter run -d android
   
   # iOS
   flutter run -d ios
   
   # Windows
   flutter run -d windows
   
   # macOS
   flutter run -d macos
   
   # Linux
   flutter run -d linux
   ```

## Dependencies

### Core Dependencies
- **flutter_bloc** (8.1.6) - State management
- **sqflite_common_ffi** (2.3.0) - Cross-platform SQLite database
- **hive** (2.2.3) - Key-value store
- **shared_preferences** (2.2.2) - Local preferences
- **dio** (5.3.1) - HTTP client with interceptors
- **flutter_dotenv** (5.2.1) - Environment variable management

### UI/UX
- **auto_route** (7.8.4) - Type-safe routing
- **formz** (0.6.1) - Form validation
- **image_picker** (1.0.4) - Camera and gallery access

### AI & ML
- **google_mlkit_text_recognition** (0.5.0) - OCR for text extraction
- **Google Gemini API** - LLM for summarization

### Testing
- **bloc_test** (9.1.7) - BLoC testing
- **mocktail** (1.0.0) - Mocking
- **faker** (2.1.0) - Fake data generation

## Project Architecture

This project follows **Clean Architecture** principles:

```
Domain Layer (Entities, Repositories, Use Cases)
    ↓
Data Layer (Models, Data Sources, Repository Implementations)
    ↓
Presentation Layer (Pages, BLoC, Widgets)
    ↓
Core Layer (Services, Utils, Constants)
```

### BLoC State Management

The `NoteBloc` manages the following:
- **Events**: Add, Update, Delete, Search Notes, Extract Text, Summarize
- **States**: Loading, Success, Error, Initial

Example:
```dart
context.read<NoteBloc>().add(AddNoteEvent(note: noteModel));
```

## API Integration

### Google Gemini API

The app integrates with Google Gemini's REST API for AI-powered note summarization.

**Configuration:**
- Base URL: `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent`
- API Key: Loaded from `.env` file
- Model: `gemini-1.5-flash` (fast and efficient)

**Usage:**
```dart
final llmService = ServiceLocator().getLlmApiService();
final response = await llmService.summarizeText('your-text-here');
```

## Image Handling

The app uses a custom `CrossPlatformImage` widget that works seamlessly across all platforms:

```dart
CrossPlatformImage(
  imageBytes: uint8listBytes,
  borderRadius: BorderRadius.circular(8),
)
```

Features:
- ✅ Works on Web (uses `Image.memory()`)
- ✅ Works on Mobile & Desktop (uses `Image.memory()`)
- ✅ Proper error handling and debugging

## Testing

Run tests:
```bash
flutter test

# With coverage
flutter test --coverage
```

Test files are located in the `test/` directory with the same structure as `lib/`.

## Database

### SQLite (sqflite_common_ffi)

Stores notes with full-text search support:
- Indexes on title, content, and OCR text
- CRUD operations
- Search functionality

### Hive

Key-value store for:
- User preferences
- Cache data
- Quick lookups

## Troubleshooting

### Android/iOS Permissions
The app requires camera and gallery permissions. Make sure these are configured:

**Android:** `android/app/src/main/AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

**iOS:** `ios/Runner/Info.plist`
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to capture photos</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs library access to select photos</string>
```

### Web Compatibility
When running on web:
- Image loading uses `Image.memory()` instead of `Image.file()`
- sqflite FFI is not initialized (web uses in-memory storage)
- All features work seamlessly

### Windows Developer Mode
To run on Windows, enable Developer Mode:
```
Settings → Update & Security → For developers → Developer Mode (ON)
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For help, issues, or questions:
- 📧 Email: support@example.com
- 🐛 Report bugs: [GitHub Issues](https://github.com/example/flutter_exam/issues)
- 💬 Discussion: [GitHub Discussions](https://github.com/example/flutter_exam/discussions)
