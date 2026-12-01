-- Luzern tracker: shared data for the live site.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.

create table if not exists public.marks (
  listing_id text not null,
  kind       text not null check (kind in ('fav', 'removed')),
  created_at timestamptz not null default now(),
  created_by text default auth.email(),
  primary key (listing_id, kind)
);

create table if not exists public.listings (
  id         text primary key,
  data       jsonb not null,
  created_at timestamptz not null default now(),
  created_by text default coalesce(auth.email(), 'scout')
);

alter table public.marks    enable row level security;
alter table public.listings enable row level security;

-- Max and Mile (signed in) can read and change everything.
create policy "signed in: all on marks"    on public.marks    for all to authenticated using (true) with check (true);
create policy "signed in: all on listings" on public.listings for all to authenticated using (true) with check (true);

-- The scout (no login) may only ADD new listings. It can't read, change or delete anything.
create policy "scout: insert listings" on public.listings for insert to anon with check (true);

-- Live updates between browsers.
alter publication supabase_realtime add table public.marks, public.listings;

-- Table permissions (newer Supabase projects don't grant these automatically).
grant select, insert, update, delete on public.marks, public.listings to authenticated;
grant insert on public.listings to anon;

-- Follow-ups for shortlisted flats (added 1 Dec 2026).
create table if not exists public.actions (
  id         uuid primary key default gen_random_uuid(),
  listing_id text not null,
  text       text not null,
  owner      text,
  due        date,
  done       boolean not null default false,
  created_at timestamptz not null default now(),
  created_by text default auth.email()
);
alter table public.actions enable row level security;
create policy "signed in: all on actions" on public.actions for all to authenticated using (true) with check (true);
grant select, insert, update, delete on public.actions to authenticated;
alter publication supabase_realtime add table public.actions;
