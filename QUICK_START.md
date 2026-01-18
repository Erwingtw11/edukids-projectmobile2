# 🚀 EduKids - Quick Start Guide

Panduan cepat untuk menjalankan aplikasi EduKids dengan Firebase.

## ⚡ Quick Setup (5 Menit)

### 1. Install Dependencies

```bash
cd edukids_projek
flutter pub get
```

### 2. Create Firebase Project

- Buka https://console.firebase.google.com
- Click "Create Project" → nama: "edukids-app"
- Wait for project creation

### 3. Enable Services

Di Firebase Console:

- **Authentication**: Enable Email/Password & Google
- **Firestore**: Create Database (Test Mode)
- **Download Config Files**:
  - Android: `google-services.json` → `android/app/`
  - iOS: `GoogleService-Info.plist` → `ios/Runner/`

### 4. Update firebase_options.dart

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: '... dari google-services.json ...',
  appId: '...',
  messagingSenderId: '...',
  projectId: 'edukids-app',
  storageBucket: 'edukids-app.appspot.com',
  databaseURL: 'https://edukids-app-default-rtdb.firebaseio.com',
);
```

### 5. Run App

```bash
flutter clean
flutter run
```

## 🎯 First Run Experience

### Register dengan Email

1. Tap "Daftar" tab
2. Isi: Nama Anak, Email, Password (min 6 char), Umur
3. Tap "Daftar"
4. ✅ Akan masuk ke Home Screen

### Atau Login dengan Google

1. Tap "Masuk dengan Google"
2. Pilih akun Google
3. ✅ Auto-created profile, langsung ke Home

## 🏠 Home Screen Navigation

```
┌─────────────────────┐
│  🎓 EduKids         │ ← AppBar
├─────────────────────┤
│ Halo, [Nama]! 👋   │ ← Welcome
│ Ayo belajar...      │
│                     │
│ ┌─────────────────┐ │
│ │ 🔤 Belajar      │ │ ← Tap untuk Belajar Huruf
│ │ Huruf  0/26 ✓   │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ 🔢 Belajar      │ │ ← Tap untuk Belajar Angka
│ │ Angka  0/10 ✓   │ │
│ └─────────────────┘ │
├─────────────────────┤
│ 🏠 Progress 👤      │ ← Bottom nav
└─────────────────────┘
```

## 📖 Belajar Huruf Flow

```
┌──────────────────────┐
│ ← Belajar Huruf (1/26)│ ← Progress di AppBar
├──────────────────────┤
│         [=====>]     │ ← Progress bar
│                      │
│        ╭─────╮       │
│        │  A  │       │ ← Letter (150px, gradient)
│        │ ✓   │       │ ← Checkmark jika completed
│        ╰─────╯       │
│                      │
│  🎯 A untuk Apel     │
│  ┌─────────────────┐ │
│  │ 🔊 Dengarkan    │ │
│  └─────────────────┘ │
│                      │
│  [🔊 Dengar][✍️ Tulis]│
│  [🎮 Quiz ][📝 Latih]│
│                      │
│ [← Sebelumnya][Lanjut →]│
└──────────────────────┘
```

## 📊 Data Flow

```
User Action (tap Selanjutnya)
        ↓
BelajarHurufScreen._nextLetter()
        ↓
ProgressProvider.updateHurufProgress()
        ↓
FirebaseService.updateHurufProgress()
        ↓
Firestore: users/{id}/progress/huruf.update({
  completed: ['A'],
  lastLearned: 'A',
  totalTime: 1,
  lastActivityDate: now()
})
        ↓
Home Screen re-renders (badge "1/26")
```

## 🔐 Firebase Security Rules

```
Test Mode (Development):
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write;  // Sangat permissive - hanya untuk testing
    }
  }
}

Production:
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

## 🐛 Common Issues & Fixes

| Error                            | Solusi                                                      |
| -------------------------------- | ----------------------------------------------------------- |
| `google-services.json not found` | Download dari Firebase Console, tempatkan di `android/app/` |
| `No Firebase project configured` | Pastikan internet aktif, buka Firebase Console              |
| `Firestore permission denied`    | Aktifkan Test Mode atau update security rules               |
| `Google Sign-in error`           | Konfigurasi OAuth di Firebase console                       |
| `App crashes saat login`         | Cek logcat: `flutter logs`                                  |

## 📱 Test Accounts

Buat akun test di Firebase Console → Authentication:

- Email: `test@edukids.com`
- Password: `test123456`

## 🎨 Customization

### Ubah Warna Primary

File: `lib/constants/colors.dart`

```dart
static const Color primary = Color(0xFF4A90E2); // Ubah hex color
```

### Ubah Nama App

File: `lib/main.dart`

```dart
title: 'MyEduKids', // Ubah nama
```

## 📚 File Structure

```
lib/
├── main.dart                 ← Entry point + routing
├── firebase_options.dart     ← Firebase config
├── constants/
│   ├── colors.dart          ← Color palette
│   ├── text_styles.dart     ← Typography
│   └── app_constants.dart   ← Constants & lists
├── models/
│   ├── user_model.dart
│   ├── progress_model.dart
│   └── quiz_model.dart
├── services/
│   └── firebase_service.dart ← Firebase operations
├── providers/
│   ├── auth_provider.dart
│   ├── progress_provider.dart
│   ├── quiz_provider.dart
│   └── settings_provider.dart
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   └── login_screen.dart
│   ├── home_screen.dart
│   └── belajar_huruf_screen.dart
└── widgets/
    ├── action_button.dart
    ├── menu_card.dart
    ├── stat_card.dart
    └── loading_widget.dart
```

## ✅ Checklist Sebelum Deploy

- [ ] Firebase project sudah dibuat
- [ ] google-services.json di android/app/
- [ ] Authentication: Email & Google enabled
- [ ] Firestore database created & live
- [ ] firebase_options.dart sudah diupdate
- [ ] flutter pub get completed
- [ ] flutter clean dilakukan
- [ ] App bisa run & login berhasil
- [ ] Belajar Huruf screen loading & progress update
- [ ] Progress tersimpan di Firestore

## 📞 Next Steps

1. ✅ Selesaikan Belajar Angka screen
2. ✅ Tambah Quiz functionality
3. ✅ Implementasi audio (TTS & sound effects)
4. ✅ Build Progress & Profile screens
5. ✅ Add achievement badges
6. ✅ Test di real device
7. ✅ Build APK release
8. ✅ Deploy ke Play Store/App Store

---

**Happy Learning! 🎉**
