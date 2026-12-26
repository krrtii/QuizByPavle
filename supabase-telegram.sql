-- Telegram obaveštenja za Quiz by pavle.
-- Pokreni ceo fajl jednom u Supabase -> SQL Editor (može i više puta).
-- U fajlu nema tajnih podataka; token i chat ID se upisuju posebno.

create extension if not exists pg_net with schema extensions;

-- šema "private" nije dostupna preko API-ja
create schema if not exists private;
revoke all on schema private from anon, authenticated;

create table if not exists private.telegram (
  id boolean primary key default true check (id),
  token text not null,
  chat_id text not null
);

create table if not exists private.lider (
  dan date primary key,
  ime text not null,
  poeni integer not null
);

create table if not exists private.prijave (
  dan date not null,
  ip text not null,
  kljuc text not null,
  ime text not null,
  vreme timestamptz not null default clock_timestamp(),
  primary key (dan, ip, kljuc)
);

create or replace function private.posalji(p_tekst text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  t private.telegram;
begin
  select * into t from private.telegram;
  if not found then
    return;
  end if;
  perform net.http_post(
    url := 'https://api.telegram.org/bot' || t.token || '/sendMessage',
    body := jsonb_build_object('chat_id', t.chat_id, 'text', p_tekst)
  );
end;
$$;

-- pamti koje ime je došlo sa koje IP adrese i javlja preklapanje
create or replace function private.zabelezi_ip(p_ime text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_zaglavlja json := nullif(current_setting('request.headers', true), '')::json;
  v_dan date := (now() at time zone 'Europe/Belgrade')::date;
  v_ime text := trim(p_ime);
  v_ip text;
  v_broj integer;
  v_ostali text;
begin
  v_ip := coalesce(
    nullif(v_zaglavlja ->> 'cf-connecting-ip', ''),
    nullif(trim(split_part(v_zaglavlja ->> 'x-forwarded-for', ',', 1)), '')
  );
  if v_ip is null or v_ime is null or v_ime = '' or length(v_ime) > 10 then
    return;
  end if;

  delete from private.prijave where dan < v_dan - 30;

  perform pg_advisory_xact_lock(hashtext('prijave ' || v_ip));
  select count(*) into v_broj from private.prijave where dan = v_dan and ip = v_ip;
  -- zaštita od spama: najviše 8 imena po adresi dnevno
  if v_broj >= 8 then
    return;
  end if;

  insert into private.prijave (dan, ip, kljuc, ime)
  values (v_dan, v_ip, lower(v_ime), v_ime)
  on conflict do nothing;
  if not found then
    return;
  end if;

  select string_agg(ime, ', ' order by vreme) into v_ostali
  from private.prijave
  where dan = v_dan and ip = v_ip and kljuc <> lower(v_ime);

  if v_ostali is not null then
    perform private.posalji(
      E'⚠️ Više imena sa iste IP adrese\n' ||
      'Novo ime: ' || v_ime || E'\n' ||
      'Preklapa se sa: ' || v_ostali ||
      case when v_broj = 7 then E'\nZa ovu adresu danas više neću javljati.' else '' end
    );
  end if;
end;
$$;

-- igrica ovo poziva kada neko unese nadimak
create or replace function public.prijava(p_ime text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.zabelezi_ip(p_ime);
exception when others then
  raise warning 'prijava: %', sqlerrm;
end;
$$;

revoke all on function public.prijava(text) from public;
grant execute on function public.prijava(text) to anon, authenticated;

-- posle svakog novog rezultata: provera IP adrese i provera lidera
create or replace function private.posle_rezultata()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_dan date := (now() at time zone 'Europe/Belgrade')::date;
  v_prvi public.scores;
  v_stari private.lider;
begin
  -- greška u obaveštenju nikad ne sme da spreči čuvanje rezultata
  begin
    perform private.zabelezi_ip(new.ime);
  exception when others then
    raise warning 'telegram ip: %', sqlerrm;
  end;

  begin
    if new.dan = v_dan then
      perform pg_advisory_xact_lock(hashtext('lider'));

      -- isti redosled kao na top listi u igrici
      select * into v_prvi
      from public.scores
      where dan = v_dan
      order by poeni desc, nullif(fastest_ms, 0) asc nulls last, created_at, nickname_key
      limit 1;

      select * into v_stari from private.lider where dan = v_dan;

      -- javlja samo kada se promeni ko je prvi
      if v_stari.ime is null or lower(v_stari.ime) <> lower(v_prvi.ime) then
        insert into private.lider (dan, ime, poeni)
        values (v_dan, v_prvi.ime, v_prvi.poeni)
        on conflict (dan) do update set ime = excluded.ime, poeni = excluded.poeni;

        perform private.posalji(
          E'🏆 Novi najbolji rezultat danas\n' ||
          'Nadimak: ' || v_prvi.ime || E'\n' ||
          'Poeni: ' || v_prvi.poeni ||
          coalesce(E'\nNajbrži odgovor: ' || nullif(v_prvi.fastest_ms, 0) || ' ms', '') ||
          coalesce(E'\nPrestignut: ' || v_stari.ime || ' (' || v_stari.poeni || ' poena)', '')
        );
      end if;
    end if;
  exception when others then
    raise warning 'telegram lider: %', sqlerrm;
  end;

  return null;
end;
$$;

drop trigger if exists telegram_rezultat on public.scores;
create trigger telegram_rezultat
  after insert on public.scores
  for each row execute function private.posle_rezultata();