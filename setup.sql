-- Run this once in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.movie_rooms (
  id uuid primary key default gen_random_uuid(),
  invite_code text unique not null default upper(substr(encode(gen_random_bytes(6),'hex'),1,10)),
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.room_members (
  room_id uuid not null references public.movie_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key(room_id,user_id),
  unique(user_id,room_id)
);
create table if not exists public.movie_items (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.movie_rooms(id) on delete cascade,
  title text not null,
  item_type text not null default 'Film',
  genre text not null default 'Other',
  mood text not null default 'Easy watching',
  notes text not null default '',
  status text not null default 'watchlist' check (status in ('watchlist','watched')),
  favourite boolean not null default false,
  ratings jsonb not null default '{}'::jsonb,
  watched_at timestamptz,
  created_at timestamptz not null default now()
);

create or replace function public.create_movie_room()
returns uuid language plpgsql security definer set search_path=public as $$
declare new_room uuid;
begin
  if auth.uid() is null then raise exception 'Sign in first'; end if;
  insert into movie_rooms(created_by) values(auth.uid()) returning id into new_room;
  insert into room_members(room_id,user_id) values(new_room,auth.uid());
  return new_room;
end; $$;

create or replace function public.join_movie_room(invite_code text)
returns uuid language plpgsql security definer set search_path=public as $$
declare target_room uuid;
begin
  if auth.uid() is null then raise exception 'Sign in first'; end if;
  select id into target_room from movie_rooms where movie_rooms.invite_code=upper(trim(join_movie_room.invite_code));
  if target_room is null then raise exception 'Invite code not found'; end if;
  insert into room_members(room_id,user_id) values(target_room,auth.uid()) on conflict do nothing;
  return target_room;
end; $$;

alter table public.movie_rooms enable row level security;
alter table public.room_members enable row level security;
alter table public.movie_items enable row level security;

drop policy if exists "Members can read their rooms" on public.movie_rooms;
create policy "Members can read their rooms" on public.movie_rooms for select to authenticated using (exists(select 1 from room_members m where m.room_id=id and m.user_id=auth.uid()));
drop policy if exists "Members can read room membership" on public.room_members;
create policy "Users can read their own membership" on public.room_members for select to authenticated using (user_id=auth.uid());
drop policy if exists "Members can read items" on public.movie_items;
create policy "Members can read items" on public.movie_items for select to authenticated using (exists(select 1 from room_members m where m.room_id=movie_items.room_id and m.user_id=auth.uid()));
drop policy if exists "Members can add items" on public.movie_items;
create policy "Members can add items" on public.movie_items for insert to authenticated with check (exists(select 1 from room_members m where m.room_id=movie_items.room_id and m.user_id=auth.uid()));
drop policy if exists "Members can update items" on public.movie_items;
create policy "Members can update items" on public.movie_items for update to authenticated using (exists(select 1 from room_members m where m.room_id=movie_items.room_id and m.user_id=auth.uid())) with check (exists(select 1 from room_members m where m.room_id=movie_items.room_id and m.user_id=auth.uid()));
drop policy if exists "Members can delete items" on public.movie_items;
create policy "Members can delete items" on public.movie_items for delete to authenticated using (exists(select 1 from room_members m where m.room_id=movie_items.room_id and m.user_id=auth.uid()));

grant usage on schema public to authenticated;
grant select on public.movie_rooms, public.room_members to authenticated;
grant select,insert,update,delete on public.movie_items to authenticated;
grant execute on function public.create_movie_room() to authenticated;
grant execute on function public.join_movie_room(text) to authenticated;

-- Enable Realtime for live shared updates.
alter publication supabase_realtime add table public.movie_items;
