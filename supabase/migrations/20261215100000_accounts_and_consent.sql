-- Accounts, preferences, consent and account deletion (P0-05).
-- REQ-PRIV-001, 002, 004, 005, 006; REQ-NFR-004, 005; DB-009, 012, 013.

-- The API connects as this role. It owns nothing, cannot bypass row level
-- security and has no password here: login is enabled per environment.
do $$
begin
  if not exists (select from pg_roles where rolname = 'carbonlite_api') then
    create role carbonlite_api nologin noinherit nobypassrls;
  end if;
end
$$;

create schema app;
create schema private;

-- Applies to functions added later too. A per-schema revoke would have no effect.
alter default privileges revoke execute on functions from public;

grant usage on schema app, private to carbonlite_api;

-- The signed-in user, set by the API for one transaction only.
-- Returns null, which matches no row, when it is not set.
create function app.current_user_id()
returns uuid
language sql
stable
set search_path = ''
as $$
  select nullif(current_setting('carbonlite.user_id', true), '')::uuid
$$;

-- app: profile and preferences -----------------------------------------------

create table app.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  language text not null check (language in ('tr', 'en')),
  country_code text not null check (country_code ~ '^[A-Z]{2}$'),
  city text check (char_length(city) between 1 and 100),
  timezone text not null check (char_length(timezone) between 1 and 64),
  age_band text not null check (age_band in ('13_17', '18_plus')),
  revision integer not null default 1 check (revision > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
comment on column app.profiles.age_band is
  'Self-declared. The age and permission process needs review before real users.';
comment on column app.profiles.city is 'Typed by the user, never derived from a location.';

create table app.preferences (
  user_id uuid primary key references auth.users (id) on delete cascade,
  theme text not null default 'system' check (theme in ('system', 'light', 'dark')),
  reminder_enabled boolean not null default true,
  reminder_weekday smallint check (reminder_weekday between 1 and 7),
  reminder_time time,
  revision integer not null default 1 check (revision > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
comment on column app.preferences.reminder_weekday is 'ISO weekday, 1 = Monday. Null: not chosen.';

alter table app.profiles enable row level security;
alter table app.preferences enable row level security;

create policy owner_access on app.profiles to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on app.preferences to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));

-- Ownership and creation time cannot be changed, and rows are deleted only
-- together with the account.
grant select, insert on app.profiles, app.preferences to carbonlite_api;
grant update (language, country_code, city, timezone, age_band, revision, updated_at)
  on app.profiles to carbonlite_api;
grant update (theme, reminder_enabled, reminder_weekday, reminder_time, revision, updated_at)
  on app.preferences to carbonlite_api;

-- private: consent -----------------------------------------------------------

create table private.consent_documents (
  id uuid primary key default gen_random_uuid(),
  purpose text not null check (purpose in ('research', 'shared_training', 'telemetry')),
  version integer not null check (version > 0),
  locale text not null check (locale in ('tr', 'en')),
  body text not null check (body <> ''),
  published_at timestamptz not null default now(),
  unique (purpose, version, locale),
  unique (id, purpose)
);

create function private.reject_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'rows in %.% cannot be changed', tg_table_schema, tg_table_name;
end
$$;

create trigger immutable before update or delete on private.consent_documents
  for each row execute function private.reject_change();

-- Consent rows do not cascade from auth.users: they are removed only by the
-- deletion function below, never by accident.
create table private.consent_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id),
  purpose text not null,
  document_id uuid not null,
  event_type text not null check (event_type in ('grant', 'withdraw')),
  occurred_at timestamptz not null default now(),
  foreign key (document_id, purpose) references private.consent_documents (id, purpose),
  unique (id, user_id, purpose)
);
create index on private.consent_events (user_id, purpose);

-- No row means that consent was never given.
create table private.consent_states (
  user_id uuid not null references auth.users (id),
  purpose text not null check (purpose in ('research', 'shared_training', 'telemetry')),
  granted boolean not null default false,
  last_event_id uuid,
  primary key (user_id, purpose),
  foreign key (last_event_id, user_id, purpose)
    references private.consent_events (id, user_id, purpose),
  check (not granted or last_event_id is not null)
);

alter table private.consent_documents enable row level security;
alter table private.consent_events enable row level security;
alter table private.consent_states enable row level security;

create policy published on private.consent_documents for select to carbonlite_api
  using (published_at <= now());
create policy owner_access on private.consent_events to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on private.consent_states to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));

grant select on private.consent_documents to carbonlite_api;
grant select, insert on private.consent_events to carbonlite_api;
grant select, insert, update (granted, last_event_id) on private.consent_states to carbonlite_api;

-- private: sessions and account deletion -------------------------------------

-- Access tokens stay valid until they expire. This check ends access as soon
-- as the user signs out, is banned or deletes the account.
create function private.session_is_active(session_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select
    from auth.sessions s
    join auth.users u on u.id = s.user_id
    where s.id = session_is_active.session_id
      and s.user_id = app.current_user_id()
      and (s.not_after is null or s.not_after > now())
      and (u.banned_until is null or u.banned_until <= now())
      and u.deleted_at is null
  )
$$;

-- Proof that a deletion ran, without any reference to the person.
create table private.deletion_requests (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('account')),
  status text not null check (status in ('completed')),
  requested_at timestamptz not null default now(),
  completed_at timestamptz not null default now()
);
alter table private.deletion_requests enable row level security;

-- Deletes the signed-in user's own account. It takes no argument, so the API
-- role cannot name another account. Provisional policy for synthetic data:
-- consent history is deleted too. Retention must be approved before real use.
create function private.delete_current_account()
returns private.deletion_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  target uuid := app.current_user_id();
  receipt private.deletion_requests;
begin
  if target is null then
    raise exception 'no signed-in user';
  end if;

  delete from private.consent_states where user_id = target;
  delete from private.consent_events where user_id = target;
  delete from app.preferences where user_id = target;
  delete from app.profiles where user_id = target;

  -- These Auth tables have no cascading link to auth.users.
  delete from auth.flow_state where user_id = target;
  delete from auth.refresh_tokens where user_id = target::text;
  delete from auth.audit_log_entries where payload::text like '%' || target::text || '%';

  delete from auth.users where id = target;
  if not found then
    raise exception 'account not found';
  end if;

  insert into private.deletion_requests (kind, status)
  values ('account', 'completed')
  returning * into receipt;
  return receipt;
end
$$;

revoke execute on all functions in schema app, private from public;
grant execute on function
  app.current_user_id(), private.session_is_active(uuid), private.delete_current_account()
  to carbonlite_api;
