# 📌 Developer's Quick Reference Card

## 🚀 Quick Commands

```bash
# Setup
flutter pub get              # Install dependencies
flutter clean                # Clean build artifacts
flutter pub upgrade          # Update all packages

# Development
flutter run                  # Run app in debug
flutter run --release        # Run optimized
flutter run -d <device_id>   # Run on specific device

# Debugging
flutter devices              # List connected devices
flutter logs                 # Stream logs
flutter pub get --offline    # Work offline

# Build
flutter build apk --release  # Build Android APK
flutter build ios --release  # Build iOS app

# Testing
flutter test                 # Run unit tests
flutter test --coverage      # Run with coverage
```

---

## 📁 Adding New Features

### 1. Add a New Screen

```dart
// 1. Create file: lib/screens/new_screen.dart
import 'package:flutter/material.dart';

class NewScreen extends StatelessWidget {
  const NewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('New Screen')),
      body: Center(child: Text('Content')),
    );
  }
}

// 2. Add route in lib/main.dart
routes: {
  '/new-screen': (context) => const NewScreen(),
},

// 3. Navigate from another screen
Navigator.pushNamed(context, '/new-screen');
```

### 2. Add a New Widget

```dart
// Create: lib/widgets/my_widget.dart
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';

class MyWidget extends StatelessWidget {
  final String title;

  const MyWidget({
    Key? key,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Text(title, style: AppTextStyles.bodyMedium),
    );
  }
}

// Use it:
MyWidget(title: 'Hello')
```

### 3. Add a Firebase Operation

```dart
// 1. Add method to lib/services/firebase_service.dart
Future<void> myOperation(String userId) async {
  try {
    await _firestore.collection('users').doc(userId).update({
      'field': 'value',
    });
  } catch (e) {
    throw 'Error: $e';
  }
}

// 2. Add method to corresponding provider
// lib/providers/my_provider.dart
Future<void> myMethod(String userId) async {
  try {
    _isLoading = true;
    notifyListeners();

    await _firebaseService.myOperation(userId);

    _isLoading = false;
    notifyListeners();
  } catch (e) {
    _error = e.toString();
    _isLoading = false;
    notifyListeners();
  }
}

// 3. Use in screen
Consumer<MyProvider>(
  builder: (context, provider, _) {
    return ElevatedButton(
      onPressed: () => provider.myMethod(userId),
      child: Text('Click'),
    );
  }
)
```

---

## 🎨 Using Theme & Styles

```dart
// Text Styles
Text('Large Display', style: AppTextStyles.displayLarge)
Text('Body Text', style: AppTextStyles.bodyMedium)
Text('Small Label', style: AppTextStyles.labelSmall)

// Colors
Container(
  color: AppColors.primary,
  child: Text('Blue', style: AppTextStyles.headlineSmall)
)

// Gradients
Container(
  decoration: BoxDecoration(
    gradient: AppColors.primaryGradient,
    borderRadius: BorderRadius.circular(16),
  ),
)

// Custom Style
Text(
  'Custom',
  style: AppTextStyles.bodyMedium.copyWith(
    color: AppColors.error,
    fontWeight: FontWeight.bold,
  ),
)
```

---

## 🔄 State Management Patterns

### Read State

```dart
// Watch (rebuilds on change)
final provider = context.watch<AuthProvider>();

// Read (no rebuild)
final provider = context.read<AuthProvider>();

// Consumer (local rebuild)
Consumer<AuthProvider>(
  builder: (context, provider, child) {
    return Text(provider.user?.displayName ?? 'Guest');
  }
)

// Selector (rebuild only if selected value changes)
Selector<ProgressProvider, int>(
  selector: (_, provider) => provider.progress.completedHuruf.length,
  builder: (_, count, __) => Text('$count/26'),
)
```

### Modify State

```dart
// In event handler
final provider = context.read<AuthProvider>();
await provider.loginWithEmail(email, password);

// Check result
if (provider.isAuthenticated) {
  Navigator.pushNamed(context, '/home');
}

// Handle errors
if (provider.error != null) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(provider.error!))
  );
  provider.clearError();
}
```

---

## 🔐 Firebase Patterns

### Firestore CRUD

```dart
// CREATE
await _firestore.collection('users').doc(userId).set({
  'name': 'John',
  'createdAt': Timestamp.now(),
});

// READ (Single document)
final doc = await _firestore.collection('users').doc(userId).get();
final data = doc.data();

// READ (Query)
final docs = await _firestore
    .collection('users')
    .where('age', isGreaterThan: 5)
    .get();

// UPDATE
await _firestore.collection('users').doc(userId).update({
  'name': 'Jane',
  'lastUpdated': Timestamp.now(),
});

// UPDATE with Field Values
await _firestore.collection('users').doc(userId).update({
  'completed': FieldValue.arrayUnion(['A', 'B']),
  'score': FieldValue.increment(10),
});

// DELETE
await _firestore.collection('users').doc(userId).delete();

// STREAM (Real-time)
_firestore.collection('users').doc(userId).snapshots()
  .listen((snapshot) {
    print(snapshot.data());
  });
```

### Auth Operations

```dart
// Register
UserCredential cred = await FirebaseAuth.instance
    .createUserWithEmailAndPassword(
      email: 'test@test.com',
      password: 'password123',
    );

// Login
UserCredential cred = await FirebaseAuth.instance
    .signInWithEmailAndPassword(
      email: 'test@test.com',
      password: 'password123',
    );

// Current User
User? user = FirebaseAuth.instance.currentUser;
print(user?.uid);
print(user?.email);

// Logout
await FirebaseAuth.instance.signOut();

// Auth State
FirebaseAuth.instance.authStateChanges().listen((User? user) {
  if (user == null) {
    print('User logged out');
  } else {
    print('Logged in: ${user.email}');
  }
});
```

---

## 🎯 Common Patterns

### Show Loading + Error

```dart
Consumer<MyProvider>(
  builder: (context, provider, _) {
    if (provider.isLoading) {
      return LoadingWidget();
    }

    if (provider.error != null) {
      return ErrorWidget(
        message: provider.error!,
        onRetry: () => provider.loadData(),
      );
    }

    return ContentWidget(data: provider.data);
  },
)
```

### Dialog

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Confirm'),
    content: Text('Are you sure?'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          Navigator.pop(context);
          // Do action
        },
        child: Text('OK'),
      ),
    ],
  ),
);
```

### SnackBar

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Success!'),
    backgroundColor: AppColors.success,
    duration: Duration(seconds: 2),
  ),
);
```

### Navigation

```dart
// Push new screen
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => NewScreen()),
);

// Named navigation
Navigator.pushNamed(context, '/new-screen');

// Replace (removes previous)
Navigator.pushReplacementNamed(context, '/home');

// Pop back
Navigator.pop(context);

// With return value
final result = await Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => SelectScreen()),
);
```

---

## 🧪 Testing

### Unit Test

```dart
test('Test description', () {
  final provider = AuthProvider();
  expect(provider.isLoading, false);
});
```

### Widget Test

```dart
testWidgets('Widget test', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Hello'), findsOneWidget);
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
});
```

---

## 🐛 Debugging Tips

```dart
// Print debug info
print('Value: $value');
debugPrint('Debug: $msg');

// Break on condition
assert(value != null);

// Print widget tree
debugDumpApp();

// Print widget info
debugPrintBeginFrame();

// Log Firebase calls
FirebaseFirestore.instance
    .settings
    .persistenceEnabled = true;
```

---

## 📦 Dependency Versions

```bash
# Update single package
flutter pub add package_name

# Update all
flutter pub upgrade

# Get specific version
flutter pub add package_name:^2.0.0

# Remove package
flutter pub remove package_name
```

---

## 🎨 Responsive Design

```dart
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return WideLayout();
    } else {
      return NarrowLayout();
    }
  },
)
```

---

## ⚡ Performance Tips

1. **Use const constructors**

   ```dart
   const Text('Hello')  // Good
   Text('Hello')        // Bad
   ```

2. **Dispose resources**

   ```dart
   @override
   void dispose() {
     controller.dispose();
     super.dispose();
   }
   ```

3. **Use Selector for efficiency**

   ```dart
   // Rebuilds only when value changes
   Selector<Provider, int>(
     selector: (_, p) => p.count,
     builder: (_, count, __) => Text('$count'),
   )
   ```

4. **Lazy load widgets**
   ```dart
   IndexedStack(
     index: currentIndex,
     children: [screen1, screen2, screen3],
   )
   ```

---

## 🚀 Deployment Checklist

- [ ] No debug prints left
- [ ] Error handling complete
- [ ] Security rules set
- [ ] Passwords not hardcoded
- [ ] Images optimized
- [ ] No TODOs in code
- [ ] Tested on real device
- [ ] Bump version number
- [ ] Build signed APK/IPA

---

## 🔗 Useful Links

- Flutter Docs: https://flutter.dev/docs
- Firebase: https://firebase.flutter.dev
- Provider: https://pub.dev/packages/provider
- Material Design: https://material.io
- Dart Docs: https://dart.dev/guides

---

## 💡 Common Gotchas

1. **Not awaiting async functions**

   ```dart
   // ❌ Bad
   provider.loadData(); // Forgot await
   print(provider.data); // Null!

   // ✅ Good
   await provider.loadData();
   print(provider.data); // Has data
   ```

2. **Forgetting notifyListeners()**

   ```dart
   // ❌ Bad
   _data = newValue; // UI won't update

   // ✅ Good
   _data = newValue;
   notifyListeners();
   ```

3. **Not disposing AnimationController**

   ```dart
   // ❌ Bad - memory leak
   _controller = AnimationController(...);

   // ✅ Good
   _controller = AnimationController(...);

   @override
   void dispose() {
     _controller.dispose();
     super.dispose();
   }
   ```

---

**Last Updated:** December 2024
**Version:** 1.0
**Print & Keep Handy!** 📌
