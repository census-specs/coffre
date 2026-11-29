-- ============================================================
-- MON COFFRE — configuration Supabase complète
-- À exécuter dans Supabase > SQL Editor > New query > Run
-- (peut être relancé sans risque : le script est idempotent)
-- ============================================================

-- 1. Table des métadonnées des documents
create table if not exists public.documents (
  id uuid primary key,
  user_id uuid not null default auth.uid(),
  title text not null,
  category text not null default 'autres',
  file_name text,
  mime text,
  size bigint not null default 0,
  issue_date date,
  expiry_date date,
  notes text,
  storage_path text,
  deleted boolean not null default false,
  version bigint not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Complète une table préexistante si elle est déjà créée.
alter table public.documents add column if not exists user_id uuid default auth.uid();
alter table public.documents add column if not exists title text;
alter table public.documents add column if not exists category text not null default 'autres';
alter table public.documents add column if not exists file_name text;
alter table public.documents add column if not exists mime text;
alter table public.documents add column if not exists size bigint not null default 0;
alter table public.documents add column if not exists issue_date date;
alter table public.documents add column if not exists expiry_date date;
alter table public.documents add column if not exists notes text;
alter table public.documents add column if not exists storage_path text;
alter table public.documents add column if not exists deleted boolean not null default false;
alter table public.documents add column if not exists version bigint not null default 1;
alter table public.documents add column if not exists created_at timestamptz not null default now();
alter table public.documents add column if not exists updated_at timestamptz not null default now();

create index if not exists documents_user_updated_idx
  on public.documents (user_id, updated_at);

-- 2. Droits SQL : aucun accès anonyme ; CRUD réservé aux comptes connectés.
alter table public.documents enable row level security;
revoke all on table public.documents from public, anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.documents to authenticated;

-- 3. Politiques RLS : chaque compte ne manipule que ses propres documents.
drop policy if exists documents_select_own on public.documents;
drop policy if exists documents_insert_own on public.documents;
drop policy if exists documents_update_own on public.documents;
drop policy if exists documents_delete_own on public.documents;

create policy documents_select_own
  on public.documents for select to authenticated
  using ((select auth.uid()) = user_id);

create policy documents_insert_own
  on public.documents for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy documents_update_own
  on public.documents for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy documents_delete_own
  on public.documents for delete to authenticated
  using ((select auth.uid()) = user_id);

-- 4. Bucket privé pour les fichiers (jamais accessible publiquement).
insert into storage.buckets (id, name, public)
values ('mon-coffre-documents', 'mon-coffre-documents', false)
on conflict (id) do update set public = false;

-- 5. Politiques Storage : les fichiers sont rangés dans
--    <identifiant_utilisateur>/<identifiant_document>/<nom_fichier>.
--    SELECT + INSERT + UPDATE sont nécessaires à l'upload avec upsert.
-- Nettoyage des anciens noms de politiques de la première version du SQL.
drop policy if exists storage_own_select on storage.objects;
drop policy if exists storage_own_insert on storage.objects;
drop policy if exists storage_own_update on storage.objects;
drop policy if exists storage_own_delete on storage.objects;
drop policy if exists mon_coffre_storage_select_own on storage.objects;
drop policy if exists mon_coffre_storage_insert_own on storage.objects;
drop policy if exists mon_coffre_storage_update_own on storage.objects;
drop policy if exists mon_coffre_storage_delete_own on storage.objects;

create policy mon_coffre_storage_select_own
  on storage.objects for select to authenticated
  using (
    bucket_id = 'mon-coffre-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy mon_coffre_storage_insert_own
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'mon-coffre-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy mon_coffre_storage_update_own
  on storage.objects for update to authenticated
  using (
    bucket_id = 'mon-coffre-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'mon-coffre-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy mon_coffre_storage_delete_own
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'mon-coffre-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- 6. Réglages synchronisés (arborescence des dossiers) : une ligne par compte.
create table if not exists public.app_settings (
  user_id uuid primary key default auth.uid(),
  folders jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.app_settings enable row level security;
revoke all on table public.app_settings from public, anon;
grant select, insert, update, delete on table public.app_settings to authenticated;

drop policy if exists app_settings_own on public.app_settings;
create policy app_settings_own
  on public.app_settings for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Fin du script. Les utilisateurs doivent créer un compte dans MON COFFRE.
