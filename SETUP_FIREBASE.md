# EduKids - Aplikasi Pembelajaran Interaktif untuk Anak-Anak

Aplikasi Flutter yang menyenangkan untuk anak usia dini (3-7 tahun) belajar huruf A-Z dan angka 0-9 dengan antarmuka yang ramah anak dan desain yang ceria.

## 🎯 Fitur Utama

✅ **Autentikasi Firebase**

- Login/Register dengan Email dan Password
- Login dengan Google Sign-In
- Auto-login jika user sudah terdaftar
- Logout dengan konfirmasi

✅ **Pembelajaran Interaktif**

- Belajar Huruf A-Z dengan visual menarik
- Belajar Angka 0-9 dengan animasi
- Tampilan huruf/angka BESAR dan colorful
- Progress tracking otomatis

✅ **Firebase Realtime**

- Sinkronisasi data real-time dengan Firestore
- Progress tersimpan di cloud
- Akses dari device berbeda

✅ **Tracking Progress & Statistik**

- Progress huruf dan angka (X/26 dan X/10)
- Quiz statistics dengan accuracy rate
- Streak tracking (konsistensi harian)
- Achievement badges

✅ **Desain UI/UX Ramah Anak**

- Warna cerah dan ceria (biru, oranye, hijau, ungu)
- Font Quicksand yang playful
- Button besar (min 48dp) untuk mudah diklik anak
- Animasi smooth dan interaktif
- Gradients dan shadows untuk depth

## 📱 Screenshots / Struktur Halaman

1. **Splash Screen** - Animasi logo EduKids dengan gradient background
2. **Auth Screen** - Tab untuk Masuk dan Daftar
3. **Home Screen** - Menu utama dengan 2 card (Belajar Huruf, Belajar Angka)
4. **Belajar Huruf Screen** - Display huruf besar + navigation
5. **Progress Screen** - Statistik dan progress bars
6. **Profile Screen** - Data user dan settings

## 🔧 Setup & Instalasi

### Prerequisites

- Flutter SDK 3.11+
- Dart SDK
- Git
- Firebase project aktif

### Step 1: Clone atau Setup Project

```bash
# Jika belum ada folder
cd "D:\Semester 5\Mobile II\mobile_projek"
cd edukids_projek

# Install dependencies
flutter pub get
```

### Step 2: Setup Firebase Console

1. **Buat Firebase Project**

   - Buka [Firebase Console](https://console.firebase.google.com)
   - Klik "Create Project"
   - Nama: "edukids-app" (atau nama pilihan)
   - Tidak perlu Analytics (optional)

2. **Setup Authentication**

   - Di Firebase Console, pilih Project
   - Ke Menu → Authentication
   - Klik "Get Started"
   - Enable: **Email/Password**
   - Enable: **Google** (butuh konfigurasi OAuth)

3. **Setup Firestore Database**

   - Ke Menu → Firestore Database
   - Klik "Create Database"
   - Start in **Test mode** (untuk development)
   - Location: pilih region terdekat
   - **Klik "Enable"**

4. **Security Rules (WAJIB untuk App Jalan)**

   Salin ke Firebase Console → Firestore → Rules:

   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId}/{document=**} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```

   **PENTING:** Klik "Publish" setelah copy!

5. **Download Configuration Files**

   **Untuk Android:**

   - Di Project Settings, klik tab "Your apps"
   - Pilih app Android
   - Download `google-services.json`
   - Copy ke folder: `android/app/`

   **Untuk iOS:**

   - Di Project Settings, download `GoogleService-Info.plist`
   - Copy ke Xcode project: `ios/Runner/`

### Step 3: Konfigurasi Firebase Options

Edit file `lib/firebase_options.dart`:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',  // Dari google-services.json
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'edukids-app',
  storageBucket: 'edukids-app.appspot.com',
  databaseURL: 'https://edukids-app-default-rtdb.firebaseio.com',
);
```

### Step 4: Konfigurasi Android

Edit `android/app/build.gradle`:

```gradle
android {
    compileSdkVersion 34

    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}

dependencies {
    // Firebase sudah di pubspec.yaml
}
```

Edit `android/build.gradle`:

```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}

plugins {
    id 'com.google.gms.google-services' version '4.3.15' apply false
}
```

Edit `android/app/build.gradle` (bagian bawah):

```gradle
apply plugin: 'com.google.gms.google-services'
```

### Step 5: Konfigurasi Google Sign-In (Android)

Edit `android/app/build.gradle`:

```gradle
dependencies {
    implementation 'com.google.android.gms:play-services-auth:20.7.0'
}
```

### Step 6: Run Aplikasi

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Run di emulator atau device
flutter run

# Build release
flutter build apk  # Android
flutter build ios  # iOS
```

## 📋 Firestore Database Structure

```
users/
  {userId}/
    profile/
      - name: String
      - age: int
      - avatar: String (default: 'default')
      - createdAt: Timestamp

    progress/
      huruf/
        - completed: List<String> ['A', 'B', ...]
        - lastLearned: String
        - totalTime: int

      angka/
        - completed: List<int> [0, 1, 2, ...]
        - lastLearned: int
        - totalTime: int

    quiz/
      stats/
        - totalQuizzes: int
        - correctAnswers: int
        - wrongAnswers: int
        - highScore: int
        - quizHistory: List<Map>

    achievements/
      stats/
        - badges: List<String>
        - streak: int
        - lastActivityDate: Timestamp

    settings/
      preferences/
        - musicEnabled: bool
        - soundEffectsEnabled: bool
        - theme: String
```

## 🔐 Security Considerations

### Test Mode Rules (Development Only)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2024, 12, 31);
    }
  }
}
```

### Production Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 🎨 Color Scheme

- **Primary (Biru):** #4A90E2
- **Secondary (Oranye):** #FFB347
- **Success (Hijau):** #6BCF7F
- **Tertiary (Ungu):** #B19CD9

## 📦 Dependencies

```yaml
firebase_core: ^2.24.0
firebase_auth: ^4.15.0
cloud_firestore: ^4.13.0
firebase_storage: ^11.5.0
google_sign_in: ^6.1.5
provider: ^6.1.0
google_fonts: ^6.0.0
```

## 🚀 Deployment

### Android APK

```bash
# Build APK debug
flutter build apk

# Build APK release
flutter build apk --release

# APK tersimpan di: build/app/outputs/flutter-apk/app-release.apk
```

### iOS App

```bash
# Build iOS
flutter build ios --release

# Open di Xcode
open ios/Runner.xcworkspace
```

## 🐛 Troubleshooting

### Error: "Cannot find google-services.json"

**Solusi:** Download dari Firebase Console dan tempatkan di `android/app/`

### Error: "Authentication not working"

**Solusi:**

1. Enable Email/Password dan Google di Firebase Console
2. Pastikan google-services.json benar
3. Clear app cache: `flutter clean && flutter pub get`

### Error: "Firestore permission denied"

**Solusi:**

1. Pastikan sudah login (auth state valid)
2. Check Firestore Security Rules
3. Di development, gunakan Test Mode

### Error: "App not running"

**Solusi:**

1. Pastikan emulator/device aktif: `flutter devices`
2. Cek koneksi internet
3. Update Flutter: `flutter upgrade`

## 📚 API Documentation

### AuthProvider Methods

```dart
// Register
Future<bool> registerWithEmail({
  required String email,
  required String password,
  required String name,
  required int age,
})

// Login
Future<bool> loginWithEmail({
  required String email,
  required String password,
})

// Login dengan Google
Future<bool> loginWithGoogle()

// Logout
Future<void> logout()

// Update profile
Future<bool> updateUserProfile({
  String? name,
  int? age,
})
```

### ProgressProvider Methods

```dart
// Load progress
Future<void> loadProgress(String userId)

// Update huruf
Future<bool> updateHurufProgress({
  required String userId,
  required String huruf,
})

// Update angka
Future<bool> updateAngkaProgress({
  required String userId,
  required int angka,
})

// Get progress percentage
int getHurufProgressPercentage()
int getAngkaProgressPercentage()
```

## 🎓 Learning Paths

### For Child

1. **Beginner**: Huruf A-F
2. **Intermediate**: Huruf G-P
3. **Advanced**: Huruf Q-Z + Angka

### Parent Reporting

- Progress tracking
- Time spent learning
- Accuracy statistics
- Achievement unlocks

## 🤝 Contributing

Kontribusi welcome! Silakan fork dan buat pull request.

## 📄 License

MIT License - Silakan gunakan untuk project personal maupun komersial.

## 📞 Support

Untuk masalah atau pertanyaan:

1. Buka GitHub Issues
2. Cek Firestore logs
3. Debug dengan Flutter DevTools: `flutter pub global activate devtools && devtools`

---

**Dibuat dengan ❤️ untuk pembelajaran anak-anak**

Semoga aplikasi ini membantu anak-anak belajar sambil bermain! 🎉
