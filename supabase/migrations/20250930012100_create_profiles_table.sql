create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  display_name text,
  avatar_url text,
  updated_at timestamp with time zone default now()
);

alter table public.profiles enable row level security;

create policy "Profiles are viewable by authenticated users" on public.profiles
  for select
  using (auth.role() = 'authenticated');

create policy "Authenticated users can upsert their profile" on public.profiles
  for insert
  with check (auth.uid() = id);

create policy "Authenticated users can update their profile" on public.profiles
  for update
  using (auth.uid() = id)
  with check (auth.uid() = id);
