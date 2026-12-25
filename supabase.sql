create table if not exists public.questions (
  day date primary key,
  lista jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.scores (
  nickname_key text primary key,
  dan date not null,
  ime text not null,
  poeni integer not null check (poeni between 0 and 1000),
  fastest_ms integer check (fastest_ms is null or fastest_ms >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists scores_dan_poeni_idx
  on public.scores (dan, poeni desc);

create index if not exists scores_dan_fastest_idx
  on public.scores (dan, fastest_ms asc)
  where fastest_ms is not null;

alter table public.questions enable row level security;
alter table public.scores enable row level security;

drop policy if exists "Questions are public" on public.questions;
create policy "Questions are public"
  on public.questions for select
  to anon, authenticated
  using (true);

drop policy if exists "Anyone can manage questions" on public.questions;
create policy "Anyone can manage questions"
  on public.questions for all
  to anon, authenticated
  using (true)
  with check (true);

drop policy if exists "Scores are public" on public.scores;
create policy "Scores are public"
  on public.scores for select
  to anon, authenticated
  using (true);

grant select on public.questions to anon, authenticated;
grant insert, update, delete on public.questions to anon, authenticated;
grant select on public.scores to anon, authenticated;

create or replace function public.submit_score(
  p_nickname_key text,
  p_dan date,
  p_ime text,
  p_poeni integer,
  p_fastest_ms integer default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_nickname_key is null or length(trim(p_nickname_key)) = 0 then
    raise exception 'Nickname key is required';
  end if;
  if p_ime is null or length(trim(p_ime)) = 0 or length(p_ime) > 10 then
    raise exception 'Invalid nickname';
  end if;
  if p_poeni is null or p_poeni < 0 or p_poeni > 1000 then
    raise exception 'Invalid score';
  end if;
  if p_fastest_ms is not null and p_fastest_ms < 0 then
    raise exception 'Invalid fastest time';
  end if;

  insert into public.scores (
    nickname_key,
    dan,
    ime,
    poeni,
    fastest_ms
  )
  values (
    p_nickname_key,
    p_dan,
    trim(p_ime),
    p_poeni,
    p_fastest_ms
  )
  on conflict (nickname_key) do nothing;
end;
$$;

grant execute on function public.submit_score(text, date, text, integer, integer)
  to anon, authenticated;
