# Firestore Setup Lengkap - EduKids

> **Status**: Follow guide ini step-by-step untuk setup yang sempurna ✅

## A. Security Rules (KRITIS!)

### Step 1: Buka Firebase Console

1. Go to: https://console.firebase.google.com
2. Select project: **edukids-app-ed103**
3. Left sidebar → **Firestore Database**
4. Top menu → **Rules**

### Step 2: Hapus Semua Rules Lama

Click tombol **Edit** (atas kanan). Pilih SEMUA (Ctrl+A) dan DELETE.

### Step 3: Copy-Paste Rules Ini (EXACT!)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow users to read/write their own profile and subcollections
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Step 4: Publish

Klik tombol **Publish** (warna biru, atas kanan).

✅ Tunggu sampai muncul: "✓ Rules published" (biasanya 5-10 detik)

---

## B. Delete Old Data

Setelah rules published, WAJIB delete old test data.

### Step 1: Delete Old Users Collection

1. Firebase Console → **Firestore Database**
2. Lihat daftar collections sebelah kiri
3. Hover di `users` collection → click **⋮** (tiga titik) → **Delete collection**
4. Type: `users` di dialog → click **Delete**

### Step 2: Delete Old Auth Users

1. Firebase Console → **Authentication** (left sidebar)
2. Tab **Users**
3. Lihat semua users yang ada (test@test.com, dll)
4. Hover di setiap user → click **⋮** → **Delete user**
5. Repeat untuk semua users

✅ Sekarang Firestore dan Auth clean.

---

## C. Rebuild & Test App

### Step 1: Close App

Jika app masih running di device, close/swipe out.

### Step 2: Clean & Rebuild

```bash
cd "D:\Semester 5\Mobile II\mobile_projek\edukids_projek"
flutter clean
flutter pub get
flutter run
```

### Step 3: Wait for App

Tunggu sampai app launch di device (biasanya 30-60 detik).

### Step 4: Register

1. Tap **Register** button
2. **Email**: `budi@test.com` (BARU - bukan test@test.com)
3. **Password**: `123456`
4. **Name**: `Budi`
5. **Age**: `5`
6. Tap **Register**

### Step 5: Watch Console

Open Flutter console (bawah VS Code) dan cari 6 steps ini:

```
🔧 Creating profile for userId: ...
🔧 Step 1: Creating user document...
✅ User document created
🔧 Step 2: Creating progress/huruf...
✅ Progress huruf created
🔧 Step 3: Creating progress/angka...
✅ Progress angka created
🔧 Step 4: Creating quiz...
✅ Quiz created
🔧 Step 5: Creating achievements...
✅ Achievements created
🔧 Step 6: Creating settings...
✅ Settings created
✅ Profile creation completed
```

**SEMUA 6 steps harus ada!** Jika ada yang fail, berhenti dan report error.

### Step 6: Expected Result

Setelah register:

- ✅ App navigate ke Home screen
- ✅ Lihat greeting: **"Halo Budi!"**
- ✅ No red error messages

---

## D. Verify Firestore Data

### Step 1: Firebase Console → Firestore

1. https://console.firebase.google.com → edukids-app-ed103 → Firestore Database

### Step 2: Check Users Collection

1. Lihat **Collections** di sebelah kiri
2. Click `users`
3. Lihat document baru dengan user ID: **budi@...**
4. Click document → cek fields:
   - `name`: "Budi" ✅
   - `age`: 5 ✅
   - `avatar`: "default" ✅
   - `createdAt`: [timestamp] ✅

### Step 3: Check Subcollections

Di dalam user document, lihat **Subcollections**:

1. `progress` (expand) → lihat:

   - `angka`: {count, completed, ...}
   - `huruf`: {count, completed, ...}

2. `quiz` (expand) → lihat:

   - `stats`: {totalQuiz, correct, ...}

3. `achievements` (expand) → lihat:

   - `stats`: {collected, ...}

4. `settings` (expand) → lihat:
   - `preferences`: {sound, notifications, ...}

✅ Semua 4 subcollections harus ada!

---

## E. Test Login

### Step 1: Back to App

1. Tap **Back** atau app sudah di Home
2. Tap profile icon / logout button
3. Back ke Login screen

### Step 2: Login

1. **Email**: `budi@test.com`
2. **Password**: `123456`
3. Tap **Login**

### Step 3: Expected Result

- ✅ Navigate ke Home screen
- ✅ Greeting: **"Halo Budi!"**
- ✅ No errors

---

## F. Troubleshooting

### Problem: "Profil pengguna tidak ditemukan" (Profile not found)

**Solusi:**

1. Check console - ada 6 steps kah?

   - **NO** = Firestore rules masih error

     - Go back to **Step A** dan re-publish rules
     - Wait 30 detik
     - Try register again

   - **YES tapi masih error** = Document write failed
     - Delete collection `users` di Firebase Console
     - Try register lagi

### Problem: Rules publish tidak berhasil

**Solusi:**

1. Clear browser cache (Ctrl+Shift+Del di Chrome)
2. Try incognito mode: Ctrl+Shift+N
3. Refresh page: F5
4. Try publish lagi

### Problem: App crash saat register

**Solusi:**

1. Check logcat untuk error message
2. Verify internet connection di device
3. Restart device
4. `flutter clean && flutter run`

### Problem: Register success tapi login error

**Solusi:**

1. Firestore has document → OK
2. Auth has user → OK
3. Cek email/password exactly match
4. Delete and re-register

---

## G. Success Criteria ✅

```
✅ Rules published in Firebase Console
✅ Old users/collections deleted
✅ App rebuilt (flutter clean && flutter run)
✅ Register dengan email baru
✅ Lihat 6 console logging steps
✅ Navigate to Home screen
✅ Greeting "Halo Budi!" muncul
✅ User document ada di Firestore
✅ 4 subcollections ada (progress, quiz, achievements, settings)
✅ Login dengan akun baru works
✅ No error messages
```

Semua 11 item ✅ = **Firestore Setup COMPLETE!**

---

## H. Catatan Penting

1. **Rules**: `/{document=**}` = allows ALL subcollections (critical!)
2. **Security**: hanya user bisa akses data mereka sendiri (userId == auth.uid)
3. **Collections**: auto-created oleh code, jangan manual buat
4. **Documents**: struktur flat (name, age, avatar di root, BUKAN nested)
5. **Subcollections**: created by firebase_service.dart

---

## Summary

```
Firebase Setup = Rules ✅ + Clean Data ✅ + Code ✅ + Test ✅
```

Jika semua selesai dan dapat greeting "Halo Budi!", maka **DONE!** 🎉

Next step: Test fitur Belajar, Quiz, Achievement (belum diimplementasi).
