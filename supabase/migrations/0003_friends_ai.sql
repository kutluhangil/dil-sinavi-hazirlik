-- Phase 8: Friends (by generated invite code, no free text) and AI word explanations (opt-in, cached, daily quota).

-- ---------- Friend codes & friendships ----------
create function private.random_friend_code() returns text
language plpgsql volatile set search_path = '' as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  out_code text := '';
  i integer;
begin
  for i in 1..8 loop
    out_code := out_code || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
  end loop;
  return out_code;
end;
$$;

alter table public.profiles add column friend_code text not null default private.random_friend_code();
alter table public.profiles add column ai_consent boolean not null default false;
alter table public.profiles add constraint profiles_friend_code_check check (friend_code ~ '^[A-Z2-9]{8}$');
create unique index profiles_friend_code_uidx on public.profiles (friend_code);

grant insert (ai_consent), update (ai_consent) on public.profiles to authenticated;

create table public.friendships (
  user_id uuid not null references auth.users on delete cascade,
  friend_id uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);
create index on public.friendships (friend_id);
alter table public.friendships enable row level security;
create policy "own friendships read" on public.friendships for select to authenticated using (user_id = (select auth.uid()));
revoke all on public.friendships from public, anon, authenticated;
grant select on public.friendships to authenticated;

create function public.my_friend_code() returns text
language sql stable security definer set search_path = '' as $$
  select p.friend_code from public.profiles p where p.user_id = (select auth.uid());
$$;

create function public.roll_friend_code() returns text
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  code text;
begin
  if uid is null then raise exception 'not authenticated' using errcode = '42501'; end if;
  loop
    code := private.random_friend_code();
    begin
      update public.profiles set friend_code = code where user_id = uid;
      if not found then return null; end if;
      return code;
    exception when unique_violation then
      -- Retry on collision.
    end;
  end loop;
end;
$$;

create function public.add_friend(p_code text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  clean text := upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
  target_id uuid;
  target_nick text;
  cnt integer;
begin
  if uid is null then raise exception 'not authenticated' using errcode = '42501'; end if;
  if clean !~ '^[A-Z2-9]{8}$' then raise exception 'invalid code' using errcode = '22023'; end if;
  select p.user_id, p.nickname into target_id, target_nick from public.profiles p where p.friend_code = clean;
  if target_id is null then raise exception 'friend not found' using errcode = 'P0002'; end if;
  if target_id = uid then raise exception 'cannot add self' using errcode = '22023'; end if;
  select count(*) into cnt from public.friendships f where f.user_id = uid;
  if cnt >= 50 then raise exception 'friend limit reached' using errcode = '22023'; end if;
  insert into public.friendships (user_id, friend_id) values (uid, target_id), (target_id, uid) on conflict do nothing;
  return target_nick;
end;
$$;

create function public.remove_friend(p_code text) returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  clean text := upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
  target_id uuid;
begin
  if uid is null then raise exception 'not authenticated' using errcode = '42501'; end if;
  select p.user_id into target_id from public.profiles p where p.friend_code = clean;
  if target_id is null then return false; end if;
  delete from public.friendships where (user_id = uid and friend_id = target_id) or (user_id = target_id and friend_id = uid);
  return found;
end;
$$;

-- Friend leaderboard: shows caller + friends for the current week. Never leaks user_ids or emails.
create function public.friends_table() returns table (place bigint, nickname text, friend_code text, xp integer, is_me boolean, tier smallint)
language sql stable security definer set search_path = '' as $$
  with me as (select (select auth.uid()) as uid),
  members as (
    select uid as user_id from me where uid is not null
    union
    select f.friend_id from public.friendships f join me on me.uid = f.user_id
  ),
  board as (
    select p.user_id, p.nickname, p.friend_code,
      coalesce(w.xp, 0)::int as xp,
      coalesce(w.tier, 0)::smallint as tier
    from members m
    join public.profiles p on p.user_id = m.user_id
    left join public.weekly_xp w on w.user_id = m.user_id and w.week_start = private.this_week()
  )
  select rank() over (order by b.xp desc, b.nickname asc),
    b.nickname, b.friend_code, b.xp, b.user_id = (select auth.uid()), b.tier
  from board b
  order by b.xp desc, b.nickname asc limit 51;
$$;

-- ---------- AI explanations (cached + daily quota) ----------
create table public.word_ai_notes (
  word_id bigint primary key references public.words on delete cascade,
  note_tr text not null check (char_length(note_tr) between 20 and 1200),
  model text not null,
  updated_at timestamptz not null default now()
);
alter table public.word_ai_notes enable row level security;
create policy "read ai notes for visible words" on public.word_ai_notes for select to authenticated
  using (private.can_read_word(word_id));
revoke all on public.word_ai_notes from public, anon, authenticated;
grant select on public.word_ai_notes to authenticated;

create table public.ai_usage (
  user_id uuid not null references auth.users on delete cascade,
  day date not null,
  used integer not null default 0 check (used >= 0),
  primary key (user_id, day)
);
alter table public.ai_usage enable row level security;
create policy "own ai usage read" on public.ai_usage for select to authenticated using (user_id = (select auth.uid()));
revoke all on public.ai_usage from public, anon, authenticated;
grant select on public.ai_usage to authenticated;

-- Atomically checks and increments a user's daily AI quota. Callable only by service_role (Edge Function).
create function public.consume_ai_quota(p_user uuid, p_limit integer) returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  today_tr date := (now() at time zone 'Europe/Istanbul')::date;
  current_used integer;
begin
  if p_limit <= 0 or p_limit > 100 then raise exception 'invalid limit' using errcode = '22023'; end if;
  insert into public.ai_usage (user_id, day, used) values (p_user, today_tr, 0) on conflict do nothing;
  update public.ai_usage set used = used + 1
    where user_id = p_user and day = today_tr and used < p_limit
    returning used into current_used;
  return found;
end;
$$;

-- Saves a generated AI note. Callable only by service_role (Edge Function).
create function public.save_word_ai_note(p_word_id bigint, p_note text, p_model text) returns void
language sql security definer set search_path = '' as $$
  insert into public.word_ai_notes (word_id, note_tr, model, updated_at)
  values (p_word_id, p_note, p_model, now())
  on conflict (word_id) do update set note_tr = excluded.note_tr, model = excluded.model, updated_at = now();
$$;

revoke all on function private.random_friend_code() from public, anon, authenticated;
grant execute on function private.random_friend_code() to authenticated;

revoke all on function public.my_friend_code(), public.roll_friend_code(), public.add_friend(text), public.remove_friend(text), public.friends_table(), public.consume_ai_quota(uuid, integer), public.save_word_ai_note(bigint, text, text) from public, anon, authenticated;
grant execute on function public.my_friend_code(), public.roll_friend_code(), public.add_friend(text), public.remove_friend(text), public.friends_table() to authenticated;

do $$ begin
  if exists (select 1 from pg_roles where rolname = 'service_role') then
    grant execute on function public.consume_ai_quota(uuid, integer), public.save_word_ai_note(bigint, text, text) to service_role;
  end if;
end $$;
