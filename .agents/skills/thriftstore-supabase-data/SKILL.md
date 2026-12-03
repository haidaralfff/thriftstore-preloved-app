---
name: thriftstore-supabase-data
description: Desain skema PostgreSQL, model Dart, CRUD Supabase Database, Supabase Auth 2 role (pembeli & penjual), upload/hapus foto di Supabase Storage, dan Row Level Security (RLS) untuk aplikasi ThriftStore / PreLovedApp. Gunakan skill ini saat membuat tabel SQL, model barang/user, repository Supabase, integrasi upload foto_barang, atau menangani operasi simpan/ubah/hapus katalog barang bekas.
---

# ThriftStore / PreLovedApp — Data & Supabase Layer

Skill ini mengatur seluruh interaksi data aplikasi **ThriftStore / PreLovedApp** dengan **Supabase** (**Supabase Auth**, **PostgreSQL Database**, dan **Supabase Storage**) agar konsisten, aman lewat **Row Level Security (RLS)**, dan bebas file yatim (*orphan files*).

## 1. Skema PostgreSQL (Siap Jalankan di Supabase SQL Editor)

Gunakan penamaan kolom **snake_case persis** sesuai kriteria aplikasi (`nama_barang`, `harga`, `stok`, `foto_barang`), dilengkapi constraint `CHECK` di level database untuk memperkuat validasi angka positif:

```sql
-- 1. Tabel Profil & Role Pengguna (terhubung ke auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nama text not null check (char_length(trim(nama)) > 0),
  email text not null,
  role text not null check (role in ('pembeli', 'penjual')),
  created_at timestamptz not null default now()
);

-- 2. Tabel Katalog Barang Preloved
create table if not exists public.barang (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  nama_barang text not null check (char_length(trim(nama_barang)) > 0),
  harga integer not null check (harga > 0),
  stok integer not null check (stok > 0),
  foto_barang text not null check (char_length(trim(foto_barang)) > 0),
  kategori text not null default 'Pakaian' check (kategori in ('Pakaian', 'Sepatu', 'Aksesoris')),
  kondisi text,
  storage_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indeks untuk mempercepat filter rentang harga & urutan terbaru
create index if not exists idx_barang_harga on public.barang (harga);
create index if not exists idx_barang_kategori on public.barang (kategori);
create index if not exists idx_barang_created_at on public.barang (created_at desc);

-- Trigger otomatis memperbarui updated_at
create or replace function public.handle_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_barang_updated_at on public.barang;
create trigger trg_barang_updated_at
before update on public.barang
for each row execute function public.handle_updated_at();

-- Trigger otomatis membuat baris di public.profiles saat user signUp
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, nama, email, role)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data->>'nama'), ''), split_part(new.email, '@', 1)),
    new.email,
    case
      when new.raw_user_meta_data->>'role' in ('pembeli', 'penjual')
        then new.raw_user_meta_data->>'role'
      else 'pembeli'
    end
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();
```

## 2. Row Level Security (RLS) — 2 Role (`pembeli` & `penjual`)

Aktifkan RLS agar proteksi role berjalan di sisi server, bukan hanya di UI Flutter:

```sql
alter table public.profiles enable row level security;
alter table public.barang enable row level security;

-- Helper cek role penjual
create or replace function public.is_penjual()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'penjual'
  );
$$;

-- Policies untuk profiles
create policy "Users can view own profile"
on public.profiles for select
to authenticated
using (auth.uid() = id);

create policy "Users can insert own profile"
on public.profiles for insert
to authenticated
with check (auth.uid() = id and role in ('pembeli', 'penjual'));

create policy "Users can update own profile"
on public.profiles for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

-- Policies untuk barang
create policy "Authenticated users can read catalog"
on public.barang for select
to authenticated
using (true);

create policy "Only penjual can insert barang"
on public.barang for insert
to authenticated
with check (public.is_penjual() and seller_id = auth.uid());

create policy "Only owner penjual can update barang"
on public.barang for update
to authenticated
using (public.is_penjual() and seller_id = auth.uid())
with check (public.is_penjual() and seller_id = auth.uid());

create policy "Only owner penjual can delete barang"
on public.barang for delete
to authenticated
using (public.is_penjual() and seller_id = auth.uid());
```

## 3. Supabase Storage Bucket (`foto-barang`)

Buat bucket publik bernama `foto-barang` (atau jalankan SQL berikut) agar URL `foto_barang` dapat langsung dimuat oleh `CachedNetworkImage`:

```sql
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'foto-barang',
  'foto-barang',
  true,
  3145728, -- maks 3 MB
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

create policy "Public read foto-barang"
on storage.objects for select
to public
using (bucket_id = 'foto-barang');

create policy "Only penjual can upload foto-barang"
on storage.objects for insert
to authenticated
with check (bucket_id = 'foto-barang' and public.is_penjual());

create policy "Only penjual can delete own foto-barang"
on storage.objects for delete
to authenticated
using (bucket_id = 'foto-barang' and public.is_penjual() and owner = auth.uid());
```

*(Opsional: aktifkan Supabase Realtime pada tabel `public.barang` melalui Dashboard → Database → Publications → `supabase_realtime` bila ingin memakai `.stream(primaryKey: ['id'])`.)*

## 4. Kontrak Model Dart (`BarangModel` & `UserProfileModel`)

### `BarangModel`
```dart
class BarangModel {
  final String id;
  final String sellerId;
  final String namaBarang;
  final int harga;
  final int stok;
  final String fotoBarang;
  final String kategori;
  final String? kondisi;
  final String? storagePath;
  final DateTime? createdAt;

  const BarangModel({
    required this.id,
    required this.sellerId,
    required this.namaBarang,
    required this.harga,
    required this.stok,
    required this.fotoBarang,
    this.kategori = 'Pakaian',
    this.kondisi,
    this.storagePath,
    this.createdAt,
  });

  factory BarangModel.fromJson(Map<String, dynamic> json) {
    return BarangModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String? ?? '',
      namaBarang: (json['nama_barang'] as String? ?? '').trim(),
      harga: (json['harga'] as num?)?.toInt() ?? 0,
      stok: (json['stok'] as num?)?.toInt() ?? 0,
      fotoBarang: json['foto_barang'] as String? ?? '',
      kategori: json['kategori'] as String? ?? 'Pakaian',
      kondisi: json['kondisi'] as String?,
      storagePath: json['storage_path'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toPayload({bool includeSellerId = false}) {
    return {
      if (includeSellerId) 'seller_id': sellerId,
      'nama_barang': namaBarang.trim(),
      'harga': harga,
      'stok': stok,
      'foto_barang': fotoBarang,
      'kategori': kategori,
      'kondisi': (kondisi != null && kondisi!.trim().isNotEmpty)
          ? kondisi!.trim()
          : null,
      if (storagePath != null) 'storage_path': storagePath,
    };
  }
}
```

### `UserProfileModel`
```dart
enum UserRole { pembeli, penjual }

class UserProfileModel {
  final String id;
  final String nama;
  final String email;
  final UserRole role;

  const UserProfileModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
  });

  bool get isPenjual => role == UserRole.penjual;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      nama: (json['nama'] as String? ?? '').trim(),
      email: json['email'] as String? ?? '',
      role: json['role'] == 'penjual' ? UserRole.penjual : UserRole.pembeli,
    );
  }
}
```

## 5. Pola Repository & Transaksi Aman (`supabase_flutter`)

### Autentikasi 2 Role (`AuthRepository`)
- Saat **Daftar**, kirim `nama` dan `role` (`'pembeli'` atau `'penjual'`) melalui `data` pada `supabase.auth.signUp(...)` agar trigger `handle_new_user()` otomatis mengisi tabel `public.profiles`.
- Saat **Login**, panggil `supabase.auth.signInWithPassword(...)`, lalu ambil profil user dari `supabase.from('profiles').select().eq('id', user.id).single()`.

### Upload Foto & Rollback (`BarangRepository`)
1. Validasi ulang di repository: `namaBarang.trim().isNotEmpty`, `harga > 0`, `stok > 0`, dan file foto eksis.
2. Upload file hasil kompresi ke bucket `foto-barang` di path `'{userId}/{timestampMs}.jpg'`:
   ```dart
   final storagePath = '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
   await supabase.storage.from('foto-barang').upload(
     storagePath,
     photoFile,
     fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
   );
   final fotoUrl = supabase.storage.from('foto-barang').getPublicUrl(storagePath);
   ```
3. Insert baris ke tabel `barang` via `supabase.from('barang').insert(...)`.
4. **Rollback jika insert gagal**: tangkap error lalu panggil `await supabase.storage.from('foto-barang').remove([storagePath]);` agar tidak ada file yatim.

### Update & Hapus Barang
- **Update dengan foto baru**: Upload foto baru dulu → `update()` baris di tabel `barang` → hapus `storage_path` lama via `.remove([oldPath])`.
- **Hapus barang**: `delete()` baris di tabel `barang` → hapus file di bucket `foto-barang` menggunakan `storage_path` (bungkus dalam `try/catch` agar tidak memblokir UX).

### Query Katalog & Filter Rentang Harga di PostgreSQL
PostgreSQL di Supabase mendukung gabungan filter langsung tanpa perlu membuat *composite index* manual seperti Firestore:
```dart
var query = supabase.from('barang').select();
if (kategori != null && kategori != 'Semua') {
  query = query.eq('kategori', kategori);
}
if (minPrice != null) {
  query = query.gte('harga', minPrice);
}
if (maxPrice != null) {
  query = query.lte('harga', maxPrice);
}
if (searchQuery != null && searchQuery.trim().isNotEmpty) {
  query = query.ilike('nama_barang', '%${searchQuery.trim()}%');
}
final rows = await query.order('created_at', ascending: false);
```

## Checklist Verifikasi Data Layer Supabase

- [ ] Tabel `public.profiles` dan `public.barang` sudah dibuat beserta constraint `CHECK (harga > 0)` dan `CHECK (stok > 0)`.
- [ ] Kolom persis `nama_barang`, `harga`, `stok`, `foto_barang` ada di tabel `public.barang`.
- [ ] Bucket Storage `foto-barang` aktif dengan policy baca publik & tulis khusus `penjual`.
- [ ] Akun `pembeli` tidak dapat `insert`/`update`/`delete` tabel `barang` baik di UI maupun RLS PostgreSQL.
- [ ] Menghapus atau mengganti foto barang ikut menghapus file lama di bucket `foto-barang`.
- [ ] Kunci `SUPABASE_URL` dan `SUPABASE_ANON_KEY` tidak di-hardcode di repo publik (gunakan `--dart-define` atau `.env` yang masuk `.gitignore`).
