-- Instagram Content Collector — one-time database setup.
-- Paste this whole file into the Supabase SQL Editor (SQL Editor → New query) and click Run.
-- Safe to re-run: every statement is idempotent (create-if-not-exists / drop-if-exists).

-- pgcrypto (for gen_random_uuid()) is enabled by default on Supabase projects.
-- Uncomment the line below only if you see an error that gen_random_uuid() does not exist.
-- create extension if not exists pgcrypto;

create table if not exists public.categories (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  name       text not null check (char_length(trim(name)) > 0),
  icon       text not null default '📌',
  created_at timestamptz not null default now()
);

create table if not exists public.items (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  category_id   uuid not null references public.categories(id) on delete cascade,
  source_url    text not null,
  type          text not null check (type in ('reel', 'carousel', 'post')),
  thumbnail_url text,
  caption       text,
  created_at    timestamptz not null default now()
);

create table if not exists public.creators (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references auth.users(id) on delete cascade,
  profile_url     text not null,
  username        text,
  display_name    text,
  profile_pic_url text,
  follower_count  bigint,
  note            text not null default '',
  created_at      timestamptz not null default now()
);

create index if not exists categories_user_id_idx on public.categories(user_id);
create index if not exists items_user_id_idx on public.items(user_id);
create index if not exists items_category_id_idx on public.items(category_id);
create index if not exists creators_user_id_idx on public.creators(user_id);

alter table public.categories enable row level security;
alter table public.items enable row level security;
alter table public.creators enable row level security;

-- Each table gets a single "owner-only" policy covering select/insert/update/delete.
-- auth.uid() is the current session's user id (an anonymous Supabase session still has one).

drop policy if exists "categories_all_own" on public.categories;
create policy "categories_all_own" on public.categories
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "items_all_own" on public.items;
create policy "items_all_own" on public.items
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "creators_all_own" on public.creators;
create policy "creators_all_own" on public.creators
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
