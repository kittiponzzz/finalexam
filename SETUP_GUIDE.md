# Setup Guide - AI Note Taking App

This guide will help you set up and run the AI Note Taking App with OCR and LLM summarization features.

## Prerequisites

- Flutter SDK 3.10.4 or higher
- Android SDK (for Android development)
- Xcode (for iOS development)
- A valid LLM API key (OpenAI, Google Gemini, Claude, etc.)

## Step 1: Install Dependencies

```bash
# Navigate to project directory
cd flutter_exam

# Get all Flutter dependencies
flutter pub get

# (Optional) Install build_runner for code generation
flutter pub global activate build_runner
```

## Step 2: Configure LLM API

### Option A: Using OpenAI

1. Get an API key from [OpenAI](https://platform.openai.com/api-keys)
2. Open `lib/main.dart`
3. Replace the configuration:

```dart
await ServiceLocator().setup(
  llmApiKey: 'sk-YOUR_ACTUAL_API_KEY_HERE',
  llmBaseUrl: 'https://api.openai.com/v1',
);
```

### Option B: Using Google Gemini

1. Get an API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Update `lib/core/services/llm_api_service.dart` for Gemini API format
3. Update `lib/main.dart`:

```dart
await ServiceLocator().setup(
  llmApiKey: 'YOUR_GEMINI_API_KEY',
  llmBaseUrl: 'https://generativelanguage.googleapis.com/v1beta/models',
);
```

### Option C: Using Claude (Anthropic)

1. Get an API key from [Anthropic Console](https://console.anthropic.com/)
2. Modify the API call format in `llm_api_service.dart`
3. Update configuration in `lib/main.dart`

## Step 3: Android Configuration

### Google ML Kit Setup

Add to `android/build.gradle`:

```gradle
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url 'https://jitpack.io' }
    }
}
```

### Permissions

The app requires these permissions in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

## Step 4: iOS Configuration

### CocoaPods Setup

```bash
cd ios
pod install --repo-update
cd ..
```

### Permissions

Add to `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera is required to capture documents for text extraction</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library is required to select images for text extraction</string>
```

## Step 5: Run the App

### On Android Emulator
```bash
flutter run
```

### On iOS Simulator
```bash
flutter run -d iPhone
```

### On Physical Device
```bash
flutter run
```

## 🧪 Testing Features

### 1. Test Image Capture and OCR

1. Tap "New Note" button
2. Click "Take Photo" and capture a document/whiteboard
3. The app should automatically extract text
4. Verify extracted text is displayed correctly

### 2. Test Summarization

1. Go to a note detail page
2. Tap "Summarize with AI" button
3. Wait for the API response
4. Verify summary is displayed

### 3. Test Search

1. Tap the search icon (magnifying glass)
2. Enter search terms
3. Verify results include matches from:
   - Note title
   - Note content
   - Extracted OCR text

### 4. Test Offline Functionality

1. Create some notes while connected to internet
2. Close the app
3. Disable internet connection
4. Open the app
5. Verify all notes are still visible
6. Verify search works offline

## 🔑 API Rate Limits & Costs

**Important**: Be aware of API usage costs!

- **OpenAI**: ~$0.002 per 1K tokens (text-davinci-003)
- **Google Gemini**: Free tier available with limits
- **Claude**: Various pricing tiers

Consider adding rate limiting or API quota management in production.

## 🐛 Troubleshooting

### ML Kit Not Working

**Error**: `MlKitException: Failed to extract text`

**Solutions**:
- Ensure image file path is correct
- Check image permissions
- Try with a different image
- Ensure Google Play Services is installed (Android)

### API Authentication Failed

**Error**: `Failed to summarize: 401`

**Solutions**:
- Verify API key is correct
- Check API key has correct permissions
- Ensure API is enabled in service console
- Check API rate limits haven't been exceeded

### Database Errors

**Error**: `Failed to open database`

**Solutions**:
- Clear app data and rebuild
- Check app has write permissions to cache directory
- Verify SQLite is properly installed

### Image Picker Issues

**Error**: `File not found` or permission errors

**Solutions**:
- Grant camera/gallery permissions when prompted
- 
- On iOS, check Info.plist permissions
- On Android, check AndroidManifest.xml permissions

## 📱 Build for Release

### Android

```bash
flutter build apk --release
# or for App Bundle
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
# Then open in Xcode for final configuration
```

**Important**: Remove hardcoded API keys before release! Use environment variables or secure configuration instead.

## 🔒 Security Best Practices

1. **Never commit API keys**: Use environment variables
   ```dart
   final apiKey = String.fromEnvironment('LLM_API_KEY');
   ```

2. **Use HTTPS**: All API calls should use secure connections

3. **Validate Input**: Always validate user inputs and API responses

4. **Encrypt Sensitive Data**: Consider encrypting stored notes

5. **Regular Updates**: Keep dependencies updated for security patches

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Google ML Kit Documentation](https://developers.google.com/ml-kit)
- [OpenAI API Documentation](https://platform.openai.com/docs)
- [BLoC Pattern Documentation](https://bloclibrary.dev/)
- [Clean Architecture Guide](https://resocoder.com/flutter-clean-architecture)

## 🆘 Getting Help

If you encounter issues:

1. Check the console output for error messages
2. Verify all dependencies are installed: `flutter pub get`
3. Run `flutter doctor` to check environment setup
4. Check the TODO comments in the code for configuration points
5. Refer to the ARCHITECTURE.md for architectural details

---

**Note**: This app is set up for development. For production deployment, ensure proper error handling, API key management, and security measures are in place.
