# Panduan Integrasi Supabase untuk Aplikasi Flutter

## Ringkasan Perubahan

Aplikasi Anda telah diintegrasikan dengan **Supabase Authentication & Database** untuk menyimpan email dan password pengguna secara aman ke cloud.

---

## ✅ File yang Telah Diubah/Ditambahkan

### 1. **pubspec.yaml** - Dependency Baru
- ✅ `supabase_flutter: ^1.0.0` - Untuk Firebase alternative
- ✅ `flutter_dotenv: ^5.0.0` - Untuk load environment variables

### 2. **lib/main.dart** - Inisialisasi Supabase
- ✅ Menambahkan inisialisasi Supabase saat app startup
- ✅ Load environment variables dari file `.env`

### 3. **lib/services/supabase_service.dart** - SERVICE BARU
- ✅ Mengelola koneksi dengan Supabase
- ✅ Menangani authentication (sign up, sign in, sign out)
- ✅ Menyimpan dan retrieve user profile dari database

### 4. **lib/services/auth_service.dart** - DIPERBARUI
- ✅ Menggunakan Supabase Authentication (bukan simulated)
- ✅ Menyimpan profile user ke database
- ✅ Restore session saat app dibuka

### 5. **lib/controllers/auth_controller.dart** - DIPERBARUI
- ✅ Menambahkan session check saat startup

### 6. **.env** - SUDAH ADA
- ✅ Sudah berisi SUPABASE_URL dan SUPABASE_ANON_KEY

### 7. **SUPABASE_SETUP.sql** - SCRIPT DATABASE BARU
- ✅ SQL untuk membuat tabel `profiles` di Supabase
- ✅ Konfigurasi RLS (Row Level Security)
- ✅ Automatic trigger untuk create profile saat user sign up

---

## 🚀 Langkah-Langkah Setup

### Step 1: Update Dependencies
Jalankan perintah di terminal:
```bash
flutter pub get
```

### Step 2: Setup Database di Supabase
1. Buka dashboard Supabase: https://supabase.com
2. Login ke project Anda
3. Pergi ke **SQL Editor** → **New Query**
4. Copy-paste seluruh isi file `SUPABASE_SETUP.sql` ke editor
5. Klik **Run** untuk execute

Atau langsung copy-paste SQL berikut:

```sql
-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id uuid NOT NULL PRIMARY KEY,
  email text NOT NULL UNIQUE,
  name text NOT NULL,
  phone text,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  CONSTRAINT profiles_id_fk FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own profile" ON profiles
  FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, name)
  VALUES (new.id, new.email, '');
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();
```

### Step 3: Verifikasi .env File
Pastikan file `.env` sudah benar:
```env
SUPABASE_URL=https://xqbmvwwlqsmvouzjkuwm.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhxYm12d3dscXNtdm91emprdXdtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM5Njk3OTYsImV4cCI6MjA3OTU0NTc5Nn0.l99juZUD5Tc8aItUGe7Ldl5l0l8DDzNlyUNQb_LuyAg
```

---

## 🧪 Test Aplikasi

### Test Signup
1. Buka aplikasi
2. Klik ke halaman **Signup**
3. Isi form:
   - Email: `test@example.com`
   - Password: `123456` (minimal 6 karakter)
   - Name: `Test User`
   - Phone: `081234567890` (opsional)
4. Klik **Daftar**
5. Jika berhasil, akan navigate ke login

### Verifikasi di Supabase
1. Buka dashboard Supabase
2. Pergi ke **Authentication** → **Users**
3. Anda akan melihat email baru yang terdaftar
4. Pergi ke **Table Editor** → **profiles**
5. Anda akan melihat data user: id, email, name, phone, created_at

### Test Login
1. Kembali ke halaman **Login**
2. Isi dengan email & password yang tadi didaftar
3. Klik **Masuk**
4. Jika berhasil, akan navigate ke home page

---

## 📋 Struktur Database

### Tabel: `profiles`
| Column | Type | Notes |
|--------|------|-------|
| id | uuid | Primary key, linked ke auth.users |
| email | text | Email unik user |
| name | text | Nama lengkap user |
| phone | text | Nomor telepon (optional) |
| created_at | timestamp | Waktu dibuat |
| updated_at | timestamp | Waktu diupdate |

---

## 🔒 Security Notes

1. **RLS Enabled**: Users hanya bisa melihat data mereka sendiri
2. **Passwords Hashed**: Supabase secara otomatis hash password
3. **JWT Token**: Session management dengan JWT tokens
4. **Anon Key**: Hanya untuk operasi publik, production gunakan service role key untuk admin

---

## 🐛 Troubleshooting

### Problem: "SUPABASE_URL not found"
**Solusi:** 
- Pastikan file `.env` ada di root project
- Jalankan `flutter pub get` ulang
- Rebuild app: `flutter clean && flutter pub get && flutter run`

### Problem: "Failed to initialize Supabase"
**Solusi:**
- Verifikasi SUPABASE_URL dan SUPABASE_ANON_KEY sudah benar
- Cek internet connection
- Pastikan Supabase project status aktif

### Problem: "Email already registered"
**Solusi:**
- Di Supabase Dashboard → Authentication → Users, hapus user yang lama
- Atau gunakan email berbeda untuk test

### Problem: "Login berhasil tapi user data tidak terload"
**Solusi:**
- Pastikan SQL script sudah dijalankan (tabel profiles sudah ada)
- Cek di Supabase → Table Editor → profiles sudah ada data

---

## 📱 Features yang Sudah Implemented

✅ **Sign Up dengan Supabase Auth**
- Email validation
- Password strength check (min 6 karakter)
- User profile saved ke database
- Error handling

✅ **Login dengan Supabase Auth**
- Email & password verification
- Automatic profile loading
- Session persistence

✅ **Logout**
- Clear session dari Supabase
- Clear local user data

✅ **Auto Login Detection**
- Saat app dibuka, check apakah user masih logged in
- Restore session dari Supabase

---

## 🔗 Referensi Dokumentasi

- **Supabase Flutter**: https://supabase.com/docs/reference/flutter/introduction
- **Supabase Auth**: https://supabase.com/docs/guides/auth
- **Supabase Database**: https://supabase.com/docs/guides/database

---

## 💡 Next Steps (Optional)

Untuk menambah fitur:

1. **Email Verification**
   - Supabase kirim verification email saat sign up

2. **Password Reset**
   - User bisa reset password via email

3. **Profile Picture**
   - Upload foto ke Supabase Storage

4. **Social Login**
   - Sign in dengan Google, GitHub, dll

---

**Selesai! Email dan password user sekarang tersimpan di Supabase Database** 🎉
