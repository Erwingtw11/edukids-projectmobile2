# 📚 Phase 2 - Panduan Penggunaan Screen

## 🏠 Home Screen

### Beranda Tab

Menampilkan menu utama untuk mulai belajar:

- **Belajar Huruf** (🔤) - Pelajari huruf A-Z dengan visual
- **Belajar Angka** (🔢) - Pelajari angka 0-10 dengan counting
- **Quiz Huruf** (🎯) - Tes pengetahuan tentang huruf
- **Quiz Angka** (⭐) - Tes pengetahuan tentang angka

### Progress Tab

Menampilkan progress pembelajaran real-time:

- Progress cards untuk huruf & angka
- Persentase penyelesaian
- Tombol untuk melihat progress detail lengkap

### Profil Tab

Menampilkan profil anak dan akses pengaturan:

- Avatar dan nama anak
- Tombol "Pengaturan Lengkap" untuk akses ke Profile Screen
- Tombol "Keluar" untuk logout

---

## 🔤 Belajar Angka Screen

### Fitur Utama

- **Visual Counting**: Menampilkan animated emojis sesuai angka (0-10)
- **Gradient Background**: Setiap angka memiliki gradient warna berbeda
- **Progress Tracking**: Automatic marking sebagai completed

### Cara Menggunakan

1. Lihat angka besar di atas
2. Lihat emoji counting di bawah (jumlah sesuai angka)
3. Tekan "Berikutnya" untuk ke angka selanjutnya
4. Tekan "Sebelumnya" untuk ke angka sebelumnya
5. Checkmark ✓ akan muncul saat selesai

**Catatan**: Visual ini membantu anak memahami konsep counting dan number recognition!

---

## 🎯 Quiz Screen

### Tipe Quiz

- **Quiz Huruf**: 10 soal tentang identifikasi huruf (A-Z)
- **Quiz Angka**: 10 soal tentang identifikasi angka (0-10)

### Fitur

- Multiple choice dengan 4 pilihan jawaban
- Label A, B, C, D untuk setiap opsi
- Real-time feedback (visual check/cross)
- Score calculation dengan persentase
- Automatic advance ke soal berikutnya setelah 2 detik

### Progress

- Progress bar menunjukkan soal ke berapa
- Counter soal (1/10, 2/10, dst)
- Scoring: Benar/Jumlah Total Soal

### Hasil Quiz

- Dialog menampilkan skor persentase
- Color-coded feedback:
  - 🟢 ≥80% = "Sangat Bagus!"
  - 🟠 <80% = "Coba Lagi!"
- Hasil tersimpan di provider (siap untuk Firebase)

**Tips untuk Orang Tua**: Quiz ini mengukur pemahaman anak terhadap materi yang sudah dipelajari!

---

## 📊 Progress Screen (Enhanced)

### Header Summary

Menampilkan:

- **⏱️ Total Jam**: Total waktu belajar (format: jam menit)
- **🔤 Huruf Dikuasai**: X/26 huruf
- **🔢 Angka Dikuasai**: X/10 angka

### Progress Cards

#### Pembelajaran Huruf

- Progress bar dengan persentase
- Jumlah dikuasai (X/26)
- Huruf terakhir yang dipelajari
- Color: Blue

#### Pembelajaran Angka

- Progress bar dengan persentase
- Jumlah dikuasai (X/10)
- Angka terakhir yang dipelajari
- Color: Green

### Aktivitas Minggu Ini (📅)

- Kalender 7 hari
- Check mark (✓) untuk hari dengan aktivitas
- Border highlight untuk hari ini
- Green background untuk hari aktif

### Badges & Pencapaian (🏆)

Grid dengan 4 badge:

- **Huruf Master** (🔤) - Unlock saat 26/26 huruf
- **Angka Master** (🔢) - Unlock saat 10/10 angka
- **Quiz Pro** (⭐) - Untuk future implementation
- **Week Warrior** (🔥) - Untuk future implementation

Badge yang belum unlock ditampilkan dengan opacity 0.4

**Real-Time Updates**: Screen ini menggunakan StreamBuilder untuk update otomatis!

---

## 👤 Profile Screen (Enhanced)

### Header Profile

- Avatar emoji (👶)
- Nama anak
- Usia dalam tahun
- Tombol "Edit Profil"

### Edit Profile Modal

Modal yang tampil saat tombol edit ditekan:

- **Nama**: TextField untuk mengubah nama
- **Usia**: Number TextField untuk mengubah usia
- Tombol "Simpan Perubahan"

### Pengaturan (⚙️)

Dua toggle switches:

- **🎵 Musik**: On/Off untuk background music
- **🔊 Efek Suara**: On/Off untuk sound effects

Setiap toggle tersimpan di SettingsProvider dan Firestore.

### Laporan Orang Tua (👨‍👩‍👧)

- Card dengan info lengkap
- Tombol navigasi ke LaporanOrangTuaScreen
- Arrow icon untuk menunjukkan navigasi

### Logout (🚪)

- Tombol besar di bawah
- Menampilkan dialog konfirmasi sebelum logout
- Redirect ke login screen setelah logout

---

## 📋 Laporan Orang Tua Screen

### Bagian Utama

#### 1. Header

- Judul "Laporan Pembelajaran"
- Nama anak (besar & bold)
- Usia anak

#### 2. Unduh Tombol

- Button di top-right untuk export report
- Loading state saat processing
- Success snackbar setelah selesai

#### 3. Ringkasan Pembelajaran (📈)

Tiga summary cards:

**Total Waktu Belajar** (⏱️)

- Durasi total dalam jam & menit
- Color: Blue
- Subtitle: "Sejak pendaftaran"

**Huruf yang Dikuasai** (🔤)

- Format: X/26 huruf
- Color: Purple
- Subtitle: Terakhir dipelajari atau "Belum ada"

**Angka yang Dikuasai** (🔢)

- Format: X/10 angka
- Color: Orange
- Subtitle: Terakhir dipelajari atau "Belum ada"

#### 4. Huruf yang Sudah Dikuasai (✓)

- Menampilkan jika ada huruf yang dikuasai
- Tag dengan background purple
- Text white & bold
- Wrap layout untuk responsive

#### 5. Angka yang Sudah Dikuasai (✓)

- Menampilkan jika ada angka yang dikuasai
- Tag dengan background orange
- Text white & bold
- Wrap layout untuk responsive

#### 6. Saran untuk Orang Tua (💡)

Tips dalam kontainer hijau:

1. **Tingkatkan Konsistensi** (🎯)

   - Saran: Belajar setiap hari

2. **Waktu Belajar Optimal** (⏰)

   - Saran: 15-20 menit per hari untuk usia 3-5 tahun

3. **Berikan Pujian** (🎉)
   - Saran: Apresiasi setiap pencapaian

#### 7. Footer

- Tanggal pembuatan laporan (format: dd MMMM yyyy)
- Bahasa Indonesia (intl package)

### Fitur Export

- Button dengan icon download
- Show loading indicator saat processing (2 detik)
- Success snackbar setelah selesai
- Ready untuk PDF integration di future

---

## 🔄 Data Flow & Integration

### Quiz Results Flow

```
QuizScreen
  → Calculate Score
    → saveQuizResult(userId, QuizResultModel)
      → QuizProvider
        → [Ready for Firebase]
```

### Progress Updates Flow

```
BelajarAngkaScreen/QuizScreen
  → updateAngkaProgress(userId, angka)
    → ProgressProvider
      → FirebaseService
        → StreamBuilder di ProgressScreen (Auto Update)
```

### Settings Flow

```
ProfileScreen (Toggle)
  → toggleMusic/toggleSoundEffects(userId)
    → SettingsProvider
      → FirebaseService
        → Persistent in Firestore
```

---

## 💡 Tips Penggunaan

### Untuk Orang Tua 👨‍👩‍👧

1. **Monitor Progres**: Cek Progress Screen secara rutin
2. **Laporan Mingguan**: Buka Laporan Orang Tua setiap minggu
3. **Settingan Audio**: Adjust musik & efek suara sesuai preferensi
4. **Profile Update**: Update usia saat ulang tahun

### Untuk Developer

1. **Quiz Integration**: Quiz results tersimpan di provider, siap push ke Firebase
2. **Real-Time Updates**: Gunakan StreamBuilder untuk live data
3. **Badge System**: BadgeConfig sudah prepared, tinggal trigger unlock logic
4. **Activity Logging**: ActivityModel ready untuk implementasi
5. **Export Feature**: Button functional, tinggal integrate PDF library

---

## 🚀 Fitur Mendatang (Phase 3)

- [ ] Audio playback dalam Quiz
- [ ] PDF export untuk Laporan Orang Tua
- [ ] Badge notification & celebration
- [ ] Activity timeline history
- [ ] Video tutorials per huruf/angka
- [ ] Leaderboard (jika multi-user)
- [ ] Push notifications

---

## 📞 Troubleshooting

### Quiz tidak menyimpan hasil

✓ Check QuizProvider.saveQuizResult() method
✓ Ensure Firebase integration is complete

### Progress tidak update real-time

✓ Verify StreamBuilder is listening to progressProvider.streamProgress()
✓ Check FirebaseService.streamProgress() method

### Settings tidak tersimpan

✓ Check SettingsProvider.toggleMusic/toggleSoundEffects()
✓ Verify Firebase permissions

---

**Dokumentasi dibuat: 2026-01-01**
**Untuk questions atau improvements, lihat PHASE_2_COMPLETE.md**
