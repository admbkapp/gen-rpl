-- =============================================================================
-- SCHEMA DATABASE SUPABASE UNTUK APLIKASI RPL-BK PRO
-- Jalankan seluruh skrip ini di Supabase -> SQL Editor -> New Query -> Run
-- =============================================================================

-- 1. Aktifkan ekstensi UUID jika belum aktif
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Tabel Pengguna (Superadmin & Guru BK)
CREATE TABLE IF NOT EXISTS public.rpl_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  username TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'guru' CHECK (role IN ('superadmin', 'guru')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  updated_by TEXT DEFAULT 'system',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Tabel Workspace Data Sekolah & Kumpulan RPL Per User (Isolasi Data)
CREATE TABLE IF NOT EXISTS public.rpl_user_workspace (
  user_id UUID PRIMARY KEY REFERENCES public.rpl_users(id) ON DELETE CASCADE,
  school_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  rpl_list JSONB NOT NULL DEFAULT '[]'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Index untuk mempercepat pencarian username saat login
CREATE INDEX IF NOT EXISTS idx_rpl_users_username ON public.rpl_users(username);

-- 5. Pengaturan Row Level Security (RLS) agar aplikasi web statis (GitHub Pages) dapat mengakses
ALTER TABLE public.rpl_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rpl_user_workspace ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow full access rpl_users" ON public.rpl_users;
CREATE POLICY "Allow full access rpl_users"
  ON public.rpl_users
  FOR ALL
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow full access rpl_user_workspace" ON public.rpl_user_workspace;
CREATE POLICY "Allow full access rpl_user_workspace"
  ON public.rpl_user_workspace
  FOR ALL
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

-- 6. Seed Akun Superadmin Awal
INSERT INTO public.rpl_users (username, password, full_name, role, is_active, updated_by)
VALUES ('superadmin', 'AdminBK#2026', 'Superadmin Koordinator BK', 'superadmin', TRUE, 'system')
ON CONFLICT (username) DO NOTHING;

-- 7. Seed 55 Akun Guru BK (gurubk01 s.d. gurubk55)
INSERT INTO public.rpl_users (username, password, full_name, role, is_active, updated_by)
SELECT
  'gurubk' || LPAD(i::TEXT, 2, '0') AS username,
  'BK2026#' || LPAD(i::TEXT, 2, '0') AS password,
  'Guru BK ' || LPAD(i::TEXT, 2, '0') AS full_name,
  'guru' AS role,
  TRUE AS is_active,
  'system' AS updated_by
FROM generate_series(1, 55) AS s(i)
ON CONFLICT (username) DO NOTHING;

-- 8. Inisialisasi baris workspace kosong untuk seluruh akun yang terdaftar
INSERT INTO public.rpl_user_workspace (user_id, school_data, rpl_list)
SELECT id, '{}'::jsonb, '[]'::jsonb
FROM public.rpl_users
ON CONFLICT (user_id) DO NOTHING;