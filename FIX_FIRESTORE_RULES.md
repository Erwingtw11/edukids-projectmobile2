# FIX: Firestore Security Rules

## Masalah

Register berhasil tapi profile tidak tersimpan di Firestore. Penyebab: **Security rules belum di-update dengan benar**.

## Solusi (5 menit)

### Step 1: Update Firestore Rules

1. Buka [Firebase Console](https://console.firebase.google.com)
2. Pilih project "edukids-app-ed103"
3. Ke **Firestore Database** → **Rules**
4. **HAPUS semua** yang ada
5. **COPY-PASTE ini:**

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

6. Klik **Publish** (penting!)

### Step 2: Clean Old Test Data

1. Firebase Console → **Firestore**
2. Delete collection: `users` (jika ada)
3. Firebase Console → **Authentication**
4. Delete semua test users

### Step 3: Rebuild App

```bash
flutter clean
flutter pub get
flutter run
```

### Step 4: Test Register

1. Register dengan email: `test@test.com`, password: `123456`, name: `Anak Test`, age: `5`
2. Watch console - harus lihat:
   - `🔧 Creating profile for userId: ...`
   - `🔧 Step 1: Creating user document...`
   - `✅ User document created`
   - (6 steps total)
   - `✅ Profile creation completed`
3. Navigate to Home screen
4. Lihat greeting dengan nama "Anak Test"

### Step 5: Verify Firestore

1. Firebase Console → **Firestore**
2. Open collection: `users`
3. Click new document - should see:
   - `name: "Anak Test"`
   - `age: 5`
   - `avatar: "default"`
   - `createdAt: [timestamp]`
4. Expand subcollections:
   - `progress` → `huruf`, `angka`
   - `quiz` → `stats`
   - `achievements` → `stats`
   - `settings` → `preferences`

## Expected Result ✅

```
Register sukses → Navigate to Home → Greeting "Halo Anak Test!" → Document ada di Firestore
```

## If Still Not Working

- Check internet connection
- Restart emulator/device
- Clear browser cache (Firebase Console)
- Try incognito mode on Firebase Console
- Wait 30 seconds between publish and first register attempt
