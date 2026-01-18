# 📚 EduKids - Architecture & Technical Documentation

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    FLUTTER APP LAYER                    │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────────────────────────────────────────┐  │
│  │              PRESENTATION LAYER                  │  │
│  │  ┌──────────────────────────────────────────┐   │  │
│  │  │ Screens (Splash, Auth, Home, Learning)  │   │  │
│  │  └──────────────────────────────────────────┘   │  │
│  │  ┌──────────────────────────────────────────┐   │  │
│  │  │ Widgets (Buttons, Cards, Loading)       │   │  │
│  │  └──────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────┘  │
│                           ▲                             │
│                           │                             │
│  ┌────────────────────────┴──────────────────────────┐ │
│  │       PROVIDER (STATE MANAGEMENT)                 │ │
│  │  ┌──────────────────────────────────────────┐    │ │
│  │  │ AuthProvider      | ProgressProvider     │    │ │
│  │  │ QuizProvider      | SettingsProvider     │    │ │
│  │  └──────────────────────────────────────────┘    │ │
│  └────────────────────────┬──────────────────────────┘ │
│                           │                             │
│  ┌────────────────────────▼──────────────────────────┐ │
│  │        SERVICES LAYER                            │ │
│  │  ┌──────────────────────────────────────────┐    │ │
│  │  │ FirebaseService (Auth, Firestore, etc)  │    │ │
│  │  └──────────────────────────────────────────┘    │ │
│  └────────────────────────┬──────────────────────────┘ │
│                           │                             │
└───────────────────────────┼─────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────┐
│                 FIREBASE CLOUD LAYER                    │
├───────────────────────────────────────────────────────────┤
│                                                            │
│  ┌──────────────────┐  ┌──────────────────┐             │
│  │  Firebase Auth   │  │  Firestore DB    │             │
│  │  (Email/Google)  │  │  (Real-time Sync)│             │
│  └──────────────────┘  └──────────────────┘             │
│                                                            │
│  ┌──────────────────┐  ┌──────────────────┐             │
│  │ Firebase Storage │  │  Cloud Logging   │             │
│  │  (Avatars)       │  │  (Debug)         │             │
│  └──────────────────┘  └──────────────────┘             │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

## 🔄 Data Flow Diagram

```
USER INTERACTION
    ↓
SCREEN EVENT HANDLER
    ↓
PROVIDER METHOD CALL
    ↓
FIREBASE SERVICE
    ↓
FIREBASE API
    ↓
CLOUD DATABASE
    ↓
RESPONSE STREAM
    ↓
PROVIDER NOTIFYLISTENERS()
    ↓
WIDGET REBUILD (Consumer)
    ↓
UI UPDATE
```

### Example: Update Huruf Progress

```
User taps "Selanjutnya →"
        ↓
_nextLetter() called
        ↓
ProgressProvider.updateHurufProgress(
  userId: "abc123",
  huruf: "A"
)
        ↓
FirebaseService.updateHurufProgress()
        ↓
Firestore Document Update:
users/abc123/progress/huruf → {
  completed: FieldValue.arrayUnion(['A']),
  lastLearned: 'A',
  totalTime: FieldValue.increment(1)
}
        ↓
achievements/stats → {
  lastActivityDate: Timestamp.now()
}
        ↓
Stream emits new ProgressModel
        ↓
ProgressProvider.notifyListeners()
        ↓
HomeScreen.Consumer rebuilds
        ↓
Badge shows "1/26" instead of "0/26"
```

## 📊 State Management Flow

### Provider Pattern

```
┌─────────────────────┐
│   ChangeNotifier    │ (Provider base class)
├─────────────────────┤
│ - _data             │
│ - _isLoading        │
│ - _error            │
├─────────────────────┤
│ + getter methods    │
│ + action methods    │
│ + notifyListeners() │
└─────────────────────┘
         △
         │ extends
         │
    ┌────┴───────┐
    │             │
AuthProvider  ProgressProvider
    │             │
    └─────┬───────┘
          │
      Used by:
      Consumer<AuthProvider>
      Selector<ProgressProvider>
      Watch pattern
```

### State Management Rules

1. **Single Responsibility**

   - AuthProvider: Auth operations only
   - ProgressProvider: Progress tracking only
   - QuizProvider: Quiz logic only

2. **Two-Way Binding**

   ```dart
   // Read state
   final authProvider = context.watch<AuthProvider>();

   // Call method
   await authProvider.loginWithEmail(email, password);

   // Widget rebuilds on notifyListeners()
   ```

3. **Error Handling**
   ```dart
   if (authProvider.error != null) {
     // Show error UI
     ScaffoldMessenger.show(SnackBar());
   }
   ```

## 🗄️ Database Schema Details

### Users Collection

```
users/
  {userId}/
    profile/
      name: String
      age: int (3-10)
      avatar: String (default | url)
      email: String (from Firebase Auth)
      createdAt: Timestamp

    progress/
      huruf/
        completed: List<String>
        lastLearned: String
        totalTime: int (minutes)

      angka/
        completed: List<int>
        lastLearned: int
        totalTime: int

    quiz/
      stats/
        totalQuizzes: int
        correctAnswers: int
        wrongAnswers: int
        highScore: int (percentage)
        quizHistory: List<{
          date: Timestamp,
          score: int,
          type: String (huruf|angka),
          correctAnswers: int,
          totalQuestions: int
        }>

    achievements/
      stats/
        badges: List<String>
        streak: int
        lastActivityDate: Timestamp
        weekActivity: Map<String, int>

    settings/
      preferences/
        musicEnabled: bool
        soundEffectsEnabled: bool
        theme: String (light|dark)
        language: String (id|en)
```

### Indexes Required

For optimal performance, create these indexes in Firestore:

1. **users collection** (userId, createdAt desc)
2. **quiz history** (userId, date desc)
3. **progress** (userId, totalTime desc)

## 🔐 Authentication Flow

### Email/Password Registration

```
┌─────────────────┐
│ Register Form   │
└────────┬────────┘
         │
    ┌────▼────────────────────┐
    │ Validate Input           │
    │ - Email format          │
    │ - Password >= 6 chars   │
    │ - Name not empty        │
    └────┬────────────────────┘
         │
    ┌────▼─────────────────────────────┐
    │ FirebaseAuth.createUserWithEmail  │
    └────┬─────────────────────────────┘
         │
    ┌────▼───────────────────────┐
    │ If Success:                 │
    │ createUserProfile(userId)   │
    └────┬───────────────────────┘
         │
    ┌────▼────────────────────────────────┐
    │ Initialize Subcollections:          │
    │ - progress/huruf                    │
    │ - progress/angka                    │
    │ - quiz/stats                        │
    │ - achievements/stats                │
    │ - settings/preferences              │
    └────┬─────────────────────────────────┘
         │
    ┌────▼─────────────────┐
    │ Navigate to Home      │
    └──────────────────────┘
```

### Google Sign-In Registration

```
┌────────────────────┐
│ Tap Google Button  │
└────────┬───────────┘
         │
    ┌────▼──────────────────────────┐
    │ google_sign_in.signIn()        │
    └────┬──────────────────────────┘
         │
    ┌────▼──────────────────────┐
    │ Get GoogleSignInAccount   │
    │ Get authentication tokens │
    └────┬──────────────────────┘
         │
    ┌────▼──────────────────────────────────┐
    │ FirebaseAuth.signInWithCredential()    │
    └────┬──────────────────────────────────┘
         │
    ┌────▼─────────────────────────────┐
    │ Check if profile exists           │
    │ If not → createUserProfile()      │
    │ If yes → load existing profile    │
    └────┬─────────────────────────────┘
         │
    ┌────▼─────────────────┐
    │ Navigate to Home      │
    └──────────────────────┘
```

## 🔄 Real-Time Sync Strategy

### StreamBuilder Pattern

```dart
StreamBuilder<ProgressModel>(
  stream: progressProvider.streamProgress(userId),
  builder: (context, snapshot) {
    // snapshot.connectionState:
    // - ConnectionState.waiting  → Loading
    // - ConnectionState.active   → Listening
    // - ConnectionState.done     → Completed

    if (snapshot.hasError) {
      return ErrorWidget();
    }

    if (!snapshot.hasData) {
      return LoadingWidget();
    }

    return ContentWidget(snapshot.data);
  }
)
```

### Firestore Persistence

```dart
// Enable offline persistence
await FirebaseFirestore.instance.settings =
    const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

// Automatic offline caching:
// 1. Writes cached locally
// 2. Synced when online
// 3. Listeners work offline (from cache)
```

## 🎯 Performance Optimization

### 1. Efficient Queries

```dart
// ❌ Bad: Fetches all user data
collection('users').doc(userId).get()

// ✅ Good: Fetch only needed fields
collection('users').doc(userId)
  .collection('progress')
  .doc('huruf')
  .get()
```

### 2. Streaming vs. Fetching

```dart
// ❌ Bad: Polling every 5 seconds
Future.periodic(Duration(seconds: 5), (_) async {
  await getProgress();
});

// ✅ Good: Real-time stream
streamProgress(userId)
  .listen((progress) {
    setState(() => _progress = progress);
  });
```

### 3. Build Optimization

```dart
// ❌ Bad: Entire screen rebuilds
Consumer<ProgressProvider>(
  builder: (context, provider, _) {
    return ComplexWidget();
  }
)

// ✅ Good: Only widget rebuilds
Selector<ProgressProvider, int>(
  selector: (_, provider) => provider.hurufCount,
  builder: (_, count, __) {
    return Text('$count/26');
  }
)
```

## 🚨 Error Handling Strategy

```
Firebase Operation
    ↓
Try-Catch Block
    ↓
Error Type?
    ├─ FirebaseAuthException
    │  └─ Handle: weak-password, email-in-use, etc.
    │
    ├─ FirebaseException
    │  └─ Handle: network, permission, timeout
    │
    └─ Generic Exception
       └─ Handle: unknown error
    ↓
Set Error State
    ↓
Provider.notifyListeners()
    ↓
UI Displays Error SnackBar/Dialog
    ↓
User Can Retry
```

## 📱 Responsive Design Breakpoints

```dart
// Mobile: 0-599
// Tablet: 600-959
// Desktop: 960+

if (constraints.maxWidth < 600) {
  return MobileLayout();
} else if (constraints.maxWidth < 960) {
  return TabletLayout();
} else {
  return DesktopLayout();
}
```

## 🧪 Testing Strategy

### Unit Tests (Provider Logic)

```dart
test('AuthProvider.loginWithEmail updates state', () async {
  final provider = AuthProvider();

  expect(provider.isLoading, false);

  final success = await provider.loginWithEmail(
    email: 'test@test.com',
    password: 'password123'
  );

  expect(success, true);
  expect(provider.isAuthenticated, true);
  expect(provider.user, isNotNull);
});
```

### Widget Tests (UI Components)

```dart
testWidgets('ActionButton calls onPressed', (tester) async {
  bool called = false;

  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: ActionButton(
        label: 'Test',
        onPressed: () => called = true,
      ),
    ),
  ));

  await tester.tap(find.byType(ActionButton));

  expect(called, true);
});
```

### Integration Tests (Full Flow)

```dart
void main() {
  testWidgets('Complete auth flow', (tester) async {
    await tester.pumpWidget(MyApp());

    // Register
    await tester.tap(find.text('Daftar'));
    // ... fill form

    // Should navigate to home
    await tester.pumpAndSettle();
    expect(find.text('Halo, Anak!'), findsOneWidget);
  });
}
```

## 📚 Code Examples

### Adding a New Feature

1. **Create Model** (`models/`)
2. **Update Service** (`services/firebase_service.dart`)
3. **Create Provider** (`providers/`)
4. **Update Screen** (`screens/`)
5. **Test**

### Example: Add Avatar Upload

```dart
// 1. Model
class UserModel {
  String avatarUrl;
}

// 2. Service
class FirebaseService {
  Future<String> uploadAvatar(File image) async {
    final ref = _storage.ref('avatars/$userId');
    await ref.putFile(image);
    return await ref.getDownloadURL();
  }
}

// 3. Provider
class AuthProvider {
  Future<void> updateAvatar(File image) async {
    final url = await _firebaseService.uploadAvatar(image);
    await updateUserProfile(avatar: url);
  }
}

// 4. Screen
CircleAvatar(
  backgroundImage: NetworkImage(userModel.avatarUrl),
  child: IconButton(
    onPressed: () => _pickAndUpload(),
    icon: Icon(Icons.camera),
  ),
)
```

## 🔗 Dependencies & Versions

```yaml
firebase_core: ^2.24.0 # Firebase initialization
firebase_auth: ^4.15.0 # Authentication
cloud_firestore: ^4.13.0 # Database
google_sign_in: ^6.1.5 # Google auth
provider: ^6.1.0 # State management
google_fonts: ^6.0.0 # Typography
lottie: ^2.7.0 # Animations
intl: ^0.18.0 # Localization
```

## 🎓 Best Practices

1. **Always dispose resources**

   ```dart
   @override
   void dispose() {
     _animationController.dispose();
     super.dispose();
   }
   ```

2. **Handle null safely**

   ```dart
   final name = authProvider.userModel?.name ?? 'Guest';
   ```

3. **Use constants for magic numbers**

   ```dart
   const double PADDING_LARGE = 24;
   const int HURUF_COUNT = 26;
   ```

4. **Centralize styling**

   ```dart
   // Use TextStyle constants
   Text('Label', style: AppTextStyles.bodyMedium)
   ```

5. **Meaningful variable names**

   ```dart
   // ✅ Good
   final isHurufCompleted = completed.contains(huruf);

   // ❌ Bad
   final x = c.contains(h);
   ```

---

**Last Updated:** December 2024
**Status:** MVP Complete, Ready for Phase 2
**Maintainer:** EduKids Team
