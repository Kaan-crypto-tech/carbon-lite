-- Flights, cabin classes and the comparison for walking and cycling (P1-03b).
-- REQ-TRANS-006, 007, REQ-CALC-008, REQ-SCI-005, 008; MET-013, 014.
--
-- No emission factor is added here. The airports follow in the next migration.

-- science: airports and cabins -----------------------------------------------

create table science.airports (
  iata text primary key check (iata ~ '^[A-Z]{3}$'),
  name text not null check (name <> ''),
  city text check (city <> ''),
  region text check (region <> ''),
  country_code text not null check (country_code ~ '^[A-Z]{2}$'),
  latitude numeric not null check (latitude between -90 and 90),
  longitude numeric not null check (longitude between -180 and 180),
  size smallint not null check (size between 1 and 3),
  -- Lower case without accents, as the API folds a query.
  search_text text not null check (search_text <> ''),
  source_id uuid not null references science.sources (id)
);
comment on column science.airports.size is '3 = large. Only orders search results.';

-- A null factor key means that the class is not offered on such flights.
create table science.cabin_classes (
  key text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  sort_order integer not null unique,
  name_tr text not null check (name_tr <> ''),
  name_en text not null check (name_en <> ''),
  domestic_factor_key text,
  international_factor_key text not null
);

alter table science.airports enable row level security;
alter table science.cabin_classes enable row level security;
create policy reference_data on science.airports for select to carbonlite_api using (true);
create policy reference_data on science.cabin_classes for select to carbonlite_api using (true);
grant select on science.airports, science.cabin_classes to carbonlite_api;

insert into science.cabin_classes
  (key, sort_order, name_tr, name_en, domestic_factor_key, international_factor_key)
values
  ('economy', 10, 'Ekonomi', 'Economy',
    'transport.flight_domestic_economy', 'transport.flight_international_economy'),
  ('premium_economy', 20, 'Premium ekonomi', 'Premium economy',
    null, 'transport.flight_international_premium_economy'),
  ('business', 30, 'Business', 'Business',
    'transport.flight_domestic_business', 'transport.flight_international_business'),
  ('first', 40, 'First', 'First',
    null, 'transport.flight_international_first');

alter table science.transport_modes drop constraint transport_modes_kind_check;
alter table science.transport_modes add constraint transport_modes_kind_check
  check (kind in ('car', 'vehicle', 'passenger', 'active', 'flight'));
alter table science.transport_modes
  add column comparable boolean not null default false;
comment on column science.transport_modes.comparable is
  'Offered as what a walk or a bicycle trip may have replaced.';
update science.transport_modes set comparable = true
  where key in ('car', 'motorcycle', 'taxi', 'bus');
insert into science.transport_modes
  (key, sort_order, name_tr, name_en, kind, max_occupants, factor_key)
values ('plane', 95, 'Uçak', 'Plane', 'flight', null, null);

-- app: flight and comparison details -----------------------------------------

alter table app.transport_details
  add column origin text references science.airports (iata),
  add column destination text references science.airports (iata),
  add column cabin text references science.cabin_classes (key),
  add column alternative text references science.transport_modes (key),
  add column alternative_fuel text references science.car_fuels (key),
  add column alternative_consumption numeric
    check (alternative_consumption > 0 and alternative_consumption < 'Infinity'::numeric),
  add constraint flight_complete check (
    (mode = 'plane') = (origin is not null)
    and (mode = 'plane') = (destination is not null)
    and (mode = 'plane') = (cabin is not null)
    and (origin is distinct from destination) = (mode = 'plane')
  ),
  add constraint alternative_complete check (
    (alternative is null or mode in ('walking', 'cycling'))
    and (alternative is not distinct from 'car') = (alternative_fuel is not null)
    and (alternative_fuel is not null or alternative_consumption is null)
  );
comment on column app.transport_details.distance_km is
  'Typed by the user, or for a flight the great-circle distance at the time of logging.';
grant update (origin, destination, cabin, alternative, alternative_fuel, alternative_consumption)
  on app.transport_details to carbonlite_api;

-- What the same distance would have caused another way. It is kept apart from
-- app.emission_components, so no total can include or subtract it (REQ-CALC-008).
create table app.scenario_estimates (
  run_id uuid primary key,
  user_id uuid not null,
  alternative text not null references science.transport_modes (key),
  factor_version_id uuid references science.factor_versions (id),
  kg_co2e numeric check (kg_co2e >= 0 and kg_co2e < 'Infinity'::numeric),
  uncomputable text check (uncomputable in (
    'missing_factor', 'missing_fuel_consumption', 'missing_charging_efficiency'
  )),
  foreign key (run_id, user_id) references app.calculation_runs (id, user_id) on delete cascade,
  check ((kg_co2e is null) = (uncomputable is not null)),
  check ((kg_co2e is null) = (factor_version_id is null))
);
alter table app.scenario_estimates enable row level security;
create policy owner_access on app.scenario_estimates to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
grant select, insert on app.scenario_estimates to carbonlite_api;
