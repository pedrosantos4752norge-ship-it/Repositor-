-- WORLD DOMINION 3D schema.
-- Isolated wd3d_ prefix intentionally preserves other apps/tables in this Supabase project.
create extension if not exists pgcrypto;
create table if not exists public.wd3d_countries(id text primary key,name text not null,region text,treasury numeric(20,2) not null default 0,gdp numeric(20,2) not null default 0,inflation numeric(8,3) not null default 0,created_at timestamptz not null default now());
create table if not exists public.wd3d_player_profiles(id uuid primary key references auth.users(id) on delete cascade,display_name text not null check(char_length(display_name) between 2 and 32),created_at timestamptz not null default now());
create table if not exists public.wd3d_country_memberships(id uuid primary key default gen_random_uuid(),player_id uuid not null references public.wd3d_player_profiles(id) on delete cascade,country_id text not null references public.wd3d_countries(id),career text not null default 'military' check(career in('military','civilian','political')),rank text not null default 'Recruta',experience integer not null default 0 check(experience>=0),joined_at timestamptz not null default now(),unique(player_id,country_id));
create table if not exists public.wd3d_governments(id uuid primary key default gen_random_uuid(),country_id text not null references public.wd3d_countries(id),president_id uuid references public.wd3d_player_profiles(id),term_start timestamptz not null,term_end timestamptz not null,status text not null default 'active' check(status in('active','ended')),created_at timestamptz not null default now(),check(term_end>term_start));
create table if not exists public.wd3d_government_positions(id uuid primary key default gen_random_uuid(),government_id uuid not null references public.wd3d_governments(id) on delete cascade,player_id uuid not null references public.wd3d_player_profiles(id),position text not null,appointed_at timestamptz not null default now(),unique(government_id,position),unique(government_id,player_id));
create table if not exists public.wd3d_elections(id uuid primary key default gen_random_uuid(),country_id text not null references public.wd3d_countries(id),opens_at timestamptz not null,closes_at timestamptz not null,status text not null default 'scheduled' check(status in('scheduled','open','closed')),created_at timestamptz not null default now(),check(closes_at>opens_at));
create table if not exists public.wd3d_election_votes(election_id uuid not null references public.wd3d_elections(id) on delete cascade,voter_id uuid not null references public.wd3d_player_profiles(id),candidate_id uuid not null references public.wd3d_player_profiles(id),created_at timestamptz not null default now(),primary key(election_id,voter_id));
alter table public.wd3d_countries enable row level security;
alter table public.wd3d_player_profiles enable row level security;
alter table public.wd3d_country_memberships enable row level security;
alter table public.wd3d_governments enable row level security;
alter table public.wd3d_government_positions enable row level security;
alter table public.wd3d_elections enable row level security;
alter table public.wd3d_election_votes enable row level security;
create policy wd3d_countries_read on public.wd3d_countries for select using(true);
create policy wd3d_profiles_read on public.wd3d_player_profiles for select to authenticated using(true);
create policy wd3d_profiles_insert_own on public.wd3d_player_profiles for insert to authenticated with check(auth.uid()=id);
create policy wd3d_profiles_update_own on public.wd3d_player_profiles for update to authenticated using(auth.uid()=id) with check(auth.uid()=id);
create policy wd3d_memberships_read on public.wd3d_country_memberships for select to authenticated using(true);
create policy wd3d_governments_read on public.wd3d_governments for select using(true);
create policy wd3d_positions_read on public.wd3d_government_positions for select to authenticated using(true);
create policy wd3d_elections_read on public.wd3d_elections for select using(true);
create policy wd3d_votes_read_own on public.wd3d_election_votes for select to authenticated using(auth.uid()=voter_id);
create policy wd3d_votes_insert_own on public.wd3d_election_votes for insert to authenticated with check(auth.uid()=voter_id);
-- Economy, promotions, election counting and government powers must be validated server-side.
-- Never expose the Supabase service_role key in browser code.
