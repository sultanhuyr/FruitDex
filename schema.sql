-- FruitDex database schema for Supabase
-- Run this entire file in Supabase Dashboard > SQL Editor.

create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null check (category in ('Fruits','Gamepasses','Skins','Mutations','Limited Items')),
  value text not null default 'TBD',
  demand text not null default 'Unrated' check (demand in ('Low','Medium','High','Unrated')),
  icon text not null default '◇',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.votes (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.items(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  choice text not null check (choice in ('increase','decrease')),
  created_at timestamptz not null default now(),
  constraint one_vote_per_user_per_item unique (item_id, user_id)
);

create unique index if not exists items_name_category_unique on public.items (name, category);

alter table public.items enable row level security;
alter table public.votes enable row level security;

grant select on public.items to anon, authenticated;
grant select, insert on public.votes to authenticated;

drop policy if exists "Anyone can read items" on public.items;
create policy "Anyone can read items" on public.items for select using (true);

drop policy if exists "Users can read their own votes" on public.votes;
create policy "Users can read their own votes" on public.votes for select to authenticated using (auth.uid() = user_id);

drop policy if exists "Users can cast their own vote" on public.votes;
create policy "Users can cast their own vote" on public.votes for insert to authenticated with check (auth.uid() = user_id);

-- Public aggregate counts without exposing individual voters.
create or replace function public.get_vote_counts()
returns table (item_id uuid, increase_count bigint, decrease_count bigint)
language sql
security definer
set search_path = public
stable
as $$
  select i.id,
    count(v.id) filter (where v.choice = 'increase') as increase_count,
    count(v.id) filter (where v.choice = 'decrease') as decrease_count
  from public.items i
  left join public.votes v on v.item_id = i.id
  group by i.id;
$$;
revoke all on function public.get_vote_counts() from public;
grant execute on function public.get_vote_counts() to anon, authenticated;

-- Initial catalogue entries are examples only. Replace with verified values.
insert into public.items (name, category, value, demand, icon, notes) values
('Dragon','Fruits','180M','High','🐉','Example value — verify before publishing.'),
('Kitsune','Fruits','115M','High','🦊','Example value — verify before publishing.'),
('Leopard','Fruits','55M','Medium','🐆','Example value — verify before publishing.'),
('Dark Blade','Gamepasses','90M','High','⚔️','Example value — verify before publishing.'),
('Fruit Storage','Gamepasses','45M','High','📦','Example value — verify before publishing.'),
('Aura Skin','Skins','TBD','Medium','✨','Placeholder catalogue entry.'),
('Dragon Mutation','Mutations','TBD','Medium','🧬','Placeholder catalogue entry.'),
('Limited Collectible','Limited Items','TBD','Low','💎','Placeholder catalogue entry.')
on conflict (name, category) do nothing;

-- NOTE: No public insert/update/delete policy is created for items.
-- Manage catalogue values from the Supabase dashboard for this first MVP.
