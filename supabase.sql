create table attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  discord_username text not null,
  solved int not null check (solved >= 0 and solved <= 7),
  time_ms int not null check (time_ms > 0),
  created_at timestamptz default now()
);

alter table attempts enable row level security;

create policy "attempts are publicly readable"
  on attempts for select
  using (true);

create policy "users can insert their own attempts"
  on attempts for insert
  to authenticated
  with check (auth.uid() = user_id);

create view leaderboard as
select distinct on (user_id)
  user_id,
  discord_username,
  solved,
  time_ms,
  created_at
from attempts
order by user_id, solved desc, time_ms asc;
