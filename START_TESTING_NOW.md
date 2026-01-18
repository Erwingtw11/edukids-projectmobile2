# 🚀 MULAI TEST SEKARANG!

## Step 1: Prepare (30 detik)

```powershell
cd "d:\Semester 5\Mobile II\mobile_projek\edukids_projek"
flutter clean
flutter pub get
```

Wait sampai selesai (lihat "Got dependencies!")

---

## Step 2: Run App (20 detik)

```powershell
flutter run
```

Wait sampai app terbuka di device/emulator.

---

## Step 3: Test Register (2 menit)

**Screen muncul:**

- 🎓 EduKids logo di atas
- Tab "Masuk" & "Daftar" di tengah
- Form fields di bawah

**Action:**

1. ✅ Tap tab "Daftar" (pastikan active)
2. ✅ Isi form dengan data BARU:
   ```
   Nama Anak:        "Anak Saya"
   Email Orang Tua:  "test@email.com"  ← HARUS BEDA dari sebelumnya!
   Password:         "Test1234"        ← Min 6 karakter
   Umur:             5 tahun
   ```
3. ✅ Tap tombol "Daftar" (putih)
4. ⏳ Wait 2-3 detik...

**Expected Result:**

- ✅ Screen berubah ke Home (3 tab: Home, Progress, Profile)
- ✅ Greeting message: "Halo, Anak Saya!"
- ✅ Cards: "Belajar Huruf" & "Belajar Angka"
- ✅ NO ERROR MESSAGES
- ✅ NO APP CRASH

**If Failed:**

- ❌ Tulisan merah error muncul di atas form
- → Baca error message
- → Tap "Daftar" lagi, coba email BERBEDA

---

## Step 4: Verify di Firebase (1 menit)

**Di browser buka:** https://console.firebase.google.com

1. Click project Anda
2. Go to: **Firestore Database** (kiri bawah)
3. Buka collection: **users**
4. Lihat document dengan ID random (user ID)
5. **Harus ada data:**
   ```
   profile
   ├── name: "Anak Saya"
   ├── age: 5
   └── avatar: ""
   createdAt: [timestamp]
   ```

✅ **Kalau ada, Register berhasil!**

---

## Step 5: Test Login (1 menit)

**Back ke app:**

1. ✅ Go to Profile tab (paling kanan)
2. ✅ Tap tombol "LOGOUT" (merah)
3. ✅ Dialog muncul "Yakin logout?"
4. ✅ Tap "Ya"
5. ⏳ Wait 1-2 detik...

**Expected:** Back to Login screen

**Now Login:**

1. ✅ Tab "Masuk" should be active
2. ✅ Isi form dengan email & password yang sama:
   ```
   Email:    "test@email.com"
   Password: "Test1234"
   ```
3. ✅ Tap "Masuk"
4. ⏳ Wait 2 detik...

**Expected Result:**

- ✅ Back to Home screen
- ✅ Greeting: "Halo, Anak Saya!"
- ✅ NO ERROR
- ✅ NO CRASH

---

## Step 6: Test Error Message - Wrong Password (1 menit)

**Still in app:**

1. ✅ Go to Profile tab
2. ✅ Tap "LOGOUT"
3. ✅ Confirm
4. ✅ Now back to Login screen

**Test wrong password:**

1. ✅ Tab "Masuk"
2. ✅ Isi:
   ```
   Email:    "test@email.com"
   Password: "WrongPassword" ← SALAH!
   ```
3. ✅ Tap "Masuk"
4. ⏳ Wait...

**Expected:**

- ✅ Error message muncul (merah):
  ```
  "Password salah. Coba lagi atau gunakan "Lupa Password"."
  ```
- ✅ Tetap di login form (bisa edit)
- ✅ NO CRASH
- ✅ NO device disconnect

---

## Step 7: Test Error Message - Duplicate Email (1 menit)

**Still in app:**

**Try register dengan email yang sudah ada:**

1. ✅ Tab "Daftar"
2. ✅ Isi form:
   ```
   Nama Anak:   "Nama Lain"
   Email:       "test@email.com" ← SAMA dengan sebelumnya!
   Password:    "Test1234"
   Umur:        6
   ```
3. ✅ Tap "Daftar"
4. ⏳ Wait...

**Expected:**

- ✅ Error message muncul (merah):
  ```
  "Email sudah terdaftar. Silakan login atau gunakan email lain."
  ```
- ✅ Tetap di register form
- ✅ Form fields masih terisi (bisa edit)
- ✅ NO CRASH

---

## Step 8: Test Belajar Huruf (1 menit)

**Siap-siap:**

1. ✅ Make sure logged in (kalau error, logout & login lagi)
2. ✅ Go to Home tab
3. ✅ Tap card "Belajar Huruf 🅰️" (kartu putih besar)

**Expected:**

- ✅ New screen: "Belajar Huruf"
- ✅ Large letter "A" (biru circle)
- ✅ Progress: "1 / 26"
- ✅ Example word: "Apple 🍎"
- ✅ 4 buttons: Dengar, Tulis, Quiz, Latihan
- ✅ 2 buttons: ◄ Previous, Next ►

**Test navigation:**

1. ✅ Tap "Next ►" button
2. ⏳ Wait 1 detik...
3. ✅ Letter berubah ke "B"
4. ✅ Progress: "2 / 26"
5. ✅ Letter animated (besar ke kecil)

**Verify di Firebase:**

1. Browser: Firebase Console
2. Firestore → users → [userId] → progress → huruf
3. **Harus ada:**
   ```
   completed: ["A", "B"]
   lastLearned: "B"
   totalTime: 2
   ```

✅ **Kalau ada, Progress update berhasil!**

---

## Step 9: Test Persistence (2 menit)

**Back to app:**

1. ✅ Tap "Profile" tab
2. ✅ Tap "LOGOUT"
3. ✅ Confirm
4. ✅ Login lagi dengan email yang sama
5. ⏳ Wait...
6. ✅ Go to Home tab
7. ✅ Tap "Belajar Huruf" card

**Expected:**

- ✅ Letter should be "B" (last learned)
- ✅ Progress: "2 / 26"
- ✅ Data persists across logout/login!

---

## Step 10: Cek Error Recovery (1 menit)

**Test offline:**

1. ✅ Emulator/Device: Turn OFF internet (airplane mode)
2. ✅ Try login
3. ✅ Should show error (network error)
4. ✅ Turn ON internet
5. ✅ Try login again
6. ✅ Should work!
7. ✅ NO crash, NO device disconnect

---

## 📋 CHECKLIST - Semua Harus ✅

- [ ] Step 1-2: App bisa dijalankan tanpa crash
- [ ] Step 3: Register dengan email baru berhasil
- [ ] Step 4: Data appear di Firebase Firestore
- [ ] Step 5: Login dengan email/password sama berhasil
- [ ] Step 6: Wrong password → error message jelas, app tetap stabil
- [ ] Step 7: Duplicate email → error message jelas, app tetap stabil
- [ ] Step 8: Belajar Huruf buka, navigasi bekerja
- [ ] Step 9: Progress persist di Firestore
- [ ] Step 10: App recover dari offline gracefully
- [ ] BONUS: NO crashes, NO device disconnects di step apapun

---

## ✅ Kesimpulan

| Aspek                   | Status     |
| ----------------------- | ---------- |
| Register berhasil?      | ✅ atau ❌ |
| Login berhasil?         | ✅ atau ❌ |
| Error messages jelas?   | ✅ atau ❌ |
| Firestore sync bekerja? | ✅ atau ❌ |
| App stabil (no crash)?  | ✅ atau ❌ |

---

## 🚨 Kalau Ada Error

**Screenshot error message & share:**

1. Error text
2. What you did before error
3. Device/emulator type (Android/iOS)

**Debugging:**

```powershell
flutter run -v    # Lihat verbose logs
```

---

## 🎉 Selamat!

Kalau semua ✅, maka:

- ✅ Semua fixes berhasil
- ✅ App ready untuk production
- ✅ Bisa lanjut ke Phase 2 (Belajar Angka, Quiz, Audio)

---

**MULAI TEST SEKARANG! 🚀**

Butuh bantuan? Baca:

- TESTING_GUIDE.md (detail)
- FIXES_SUMMARY.md (technical)
- TROUBLESHOOTING_FIXES.md (advanced)
