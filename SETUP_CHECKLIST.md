# ✅ Supabase Integration Checklist

## Setup Completed ✅

### Code Changes:
- [x] Added `supabase_flutter` dependency
- [x] Added `flutter_dotenv` dependency
- [x] Created `lib/services/supabase_service.dart`
- [x] Updated `lib/services/auth_service.dart` to use Supabase
- [x] Updated `lib/main.dart` to initialize Supabase
- [x] Updated `lib/controllers/auth_controller.dart`
- [x] Updated `pubspec.yaml` with assets (.env)
- [x] Dependencies installed with `flutter pub get`

---

## TODO: Setup di Supabase Dashboard

### ⚠️ IMPORTANT - Execute SQL to Create Database Tables

1. **Buka Supabase Dashboard**
   - URL: https://supabase.com/dashboard
   - Login dengan akun Anda

2. **Navigate to SQL Editor**
   - Klik menu "SQL Editor"
   - Klik "+ New Query"

3. **Copy-Paste SQL Script**
   - Buka file: `SUPABASE_SETUP.sql` di project ini
   - Copy seluruh SQL code
   - Paste ke Supabase SQL Editor

4. **Run Query**
   - Klik tombol "RUN" (atau Ctrl+Enter)
   - Tunggu hingga selesai

5. **Verify**
   - Pergi ke "Table Editor"
   - Pastikan table `profiles` sudah ada

### ✅ Expected Result:
- Table `profiles` dengan columns: id, email, name, phone, created_at, updated_at
- RLS Policies sudah aktif
- Trigger untuk auto-create profile sudah berfungsi

---

## Test Application

### Langkah 1: Rebuild App
```bash
flutter clean
flutter pub get
flutter run
```

### Langkah 2: Test Signup
1. Klik tombol Signup
2. Isi form dengan:
   - Email: `test@example.com`
   - Password: `password123`
   - Name: `Test User`
   - Phone: `081234567890`
3. Klik "Daftar"
4. Harapan: Berhasil dan navigate ke login page

### Langkah 3: Verify di Supabase
1. Buka Supabase Dashboard
2. Pergi ke "Authentication" → "Users"
3. Lihat user baru dengan email Anda
4. Pergi ke "Table Editor" → "profiles"
5. Lihat user profile data

### Langkah 4: Test Login
1. Di login page, isi:
   - Email: `test@example.com`
   - Password: `password123`
2. Klik "Masuk"
3. Harapan: Berhasil login dan navigate ke home page

---

## Files Reference

| File | Purpose |
|------|---------|
| `.env` | Environment variables (sudah ada) |
| `pubspec.yaml` | Dependencies (sudah diupdate) |
| `lib/main.dart` | App entry point + Supabase init (sudah diupdate) |
| `lib/services/supabase_service.dart` | Supabase service (BARU) |
| `lib/services/auth_service.dart` | Auth logic (sudah diupdate) |
| `lib/controllers/auth_controller.dart` | Auth controller (sudah diupdate) |
| `SUPABASE_SETUP.sql` | Database schema (BARU - gunakan di dashboard) |
| `SUPABASE_INTEGRATION_GUIDE.md` | Panduan lengkap (BARU) |

---

## Troubleshooting

### Error: "dotenv.load() failed"
- Pastikan `.env` file ada di root project
- Verify format sudah benar (SUPABASE_URL=...)

### Error: "Supabase initialization failed"
- Check internet connection
- Verify SUPABASE_URL dan SUPABASE_ANON_KEY di .env
- Pastikan Supabase project status aktif

### Error: "Table profiles not found"
- SQL script belum dijalankan di Supabase dashboard
- Buka SUPABASE_SETUP.sql dan jalankan di SQL Editor

### Error saat Sign Up: "Email sudah terdaftar"
- Gunakan email yang berbeda
- Atau delete user di Supabase Dashboard → Authentication

---

## Next: Run the App!

```bash
flutter run
```

**Selamat! Email dan password akan tersimpan di Supabase Database** 🎉
