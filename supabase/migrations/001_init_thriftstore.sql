-- ============================================================================
-- ThriftStore / PreLovedApp — Supabase Database, Auth 2 Role & Storage Setup
-- Jalankan seluruh skrip ini di Supabase Dashboard -> SQL Editor -> Run
-- Aman dijalankan ulang (idempotent).
-- ============================================================================

-- 1. TABEL PROFIL PENGGUNA (2 ROLE: pembeli & penjual)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nama text not null check (char_length(trim(nama)) > 0),
  email text not null,
  role text not null check (role in ('pembeli', 'penjual')),
  created_at timestamptz not null default now()
);

-- 2. TABEL KATALOG BARANG PRELOVED
-- Field wajib sesuai kriteria: nama_barang, harga, stok, foto_barang
create table if not exists public.barang (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  nama_barang text not null check (char_length(trim(nama_barang)) > 0),
  harga integer not null check (harga > 0),
  stok integer not null check (stok > 0),
  foto_barang text not null check (char_length(trim(foto_barang)) > 0),
  kategori text not null default 'Pakaian'
    check (kategori in ('Pakaian', 'Sepatu', 'Aksesoris')),
  kondisi text,
  storage_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. INDEKS (untuk filter rentang harga, kategori, pencarian, & urutan terbaru)
create index if not exists idx_barang_harga on public.barang (harga);
create index if not exists idx_barang_kategori on public.barang (kategori);
create index if not exists idx_barang_created_at on public.barang (created_at desc);
create index if not exists idx_barang_seller_id on public.barang (seller_id);

-- 4. TRIGGER UPDATED_AT OTOMATIS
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

-- 5. TRIGGER AUTO-CREATE PROFILE SAAT USER DAFTAR VIA SUPABASE AUTH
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
    coalesce(
      nullif(trim(new.raw_user_meta_data->>'nama'), ''),
      split_part(new.email, '@', 1)
    ),
    new.email,
    case
      when new.raw_user_meta_data->>'role' in ('pembeli', 'penjual')
        then new.raw_user_meta_data->>'role'
      else 'pembeli'
    end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- 6. ROW LEVEL SECURITY (RLS) — PROTEKSI 2 ROLE DI SERVER
alter table public.profiles enable row level security;
alter table public.barang enable row level security;

create or replace function public.is_penjual()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid() and role = 'penjual'
  );
$$;

-- Policies: public.profiles
drop policy if exists "Authenticated users can read profiles" on public.profiles;
create policy "Authenticated users can read profiles"
on public.profiles for select
to authenticated
using (true);

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
on public.profiles for insert
to authenticated
with check (auth.uid() = id and role in ('pembeli', 'penjual'));

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
on public.profiles for update
to authenticated
using (auth.uid() = id)
with check (
  auth.uid() = id
  and role = (select p.role from public.profiles p where p.id = auth.uid())
);

-- Policies: public.barang
drop policy if exists "Authenticated users can read catalog" on public.barang;
create policy "Authenticated users can read catalog"
on public.barang for select
to authenticated
using (true);

drop policy if exists "Only penjual can insert barang" on public.barang;
create policy "Only penjual can insert barang"
on public.barang for insert
to authenticated
with check (public.is_penjual() and seller_id = auth.uid());

drop policy if exists "Only owner penjual can update barang" on public.barang;
create policy "Only owner penjual can update barang"
on public.barang for update
to authenticated
using (public.is_penjual() and seller_id = auth.uid())
with check (public.is_penjual() and seller_id = auth.uid());

drop policy if exists "Only owner penjual can delete barang" on public.barang;
create policy "Only owner penjual can delete barang"
on public.barang for delete
to authenticated
using (public.is_penjual() and seller_id = auth.uid());

-- 7. SUPABASE STORAGE BUCKET: foto-barang (Publik Baca, Tulis Khusus Penjual)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'foto-barang',
  'foto-barang',
  true,
  3145728, -- 3 MB
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public read foto-barang" on storage.objects;
create policy "Public read foto-barang"
on storage.objects for select
to public
using (bucket_id = 'foto-barang');

drop policy if exists "Only penjual can upload foto-barang" on storage.objects;
create policy "Only penjual can upload foto-barang"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'foto-barang'
  and public.is_penjual()
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Only penjual can update own foto-barang" on storage.objects;
create policy "Only penjual can update own foto-barang"
on storage.objects for update
to authenticated
using (
  bucket_id = 'foto-barang'
  and public.is_penjual()
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Only penjual can delete own foto-barang" on storage.objects;
create policy "Only penjual can delete own foto-barang"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'foto-barang'
  and public.is_penjual()
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- 8. AKTIFKAN REALTIME UNTUK TABEL barang (Opsional, aman jika sudah aktif)
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'barang'
  ) then
    alter publication supabase_realtime add table public.barang;
  end if;
end $$;
