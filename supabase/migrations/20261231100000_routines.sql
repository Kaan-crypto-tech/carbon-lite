-- Favourites and weekly routines (REQ-LOG-006, REQ-TRANS-008, REQ-DATA-003).
-- A routine is a template. It counts for nothing until the user logs it.

create table app.routines (
  id uuid primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 60),
  category text not null check (category in ('food', 'transport')),
  -- The entry as the API validated it. It is validated again when it is logged.
  entry jsonb not null check (jsonb_typeof(entry) = 'object'),
  provenance text not null check (provenance in ('user_reported', 'approximate')),
  -- ISO weekdays, 1 = Monday. Empty: a favourite that is never suggested.
  weekdays smallint[] not null default '{}'
    check (weekdays <@ '{1,2,3,4,5,6,7}'::smallint[] and cardinality(weekdays) <= 7),
  revision integer not null default 1 check (revision > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id)
);
create index on app.routines (user_id);

alter table app.routines enable row level security;
create policy owner_access on app.routines to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
grant select, insert, delete on app.routines to carbonlite_api;
grant update (name, entry, provenance, weekdays, revision, updated_at)
  on app.routines to carbonlite_api;

-- Which suggestion an entry answered. Deleting the routine keeps the entry.
alter table app.activities
  add column routine_id uuid,
  add constraint activities_routine_fkey foreign key (routine_id, user_id)
    references app.routines (id, user_id) on delete set null (routine_id);
grant update (routine_id) on app.activities to carbonlite_api;
-- One answer per routine and day, however often "Save" is pressed.
create unique index one_entry_per_routine_and_day
  on app.activities (routine_id, local_date) where routine_id is not null;
