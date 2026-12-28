-- Transport modes, car fuels and trip logging (P1-03).
-- REQ-TRANS-002, 003, 004, 005, 007, REQ-CALC-001, 007, 010, REQ-SCI-005, 008;
-- MET-011, 012, 013, 015; DB-001, 003.
--
-- No emission factor is added here. Approved factors arrive in their own migration.

-- science: modes and fuels ---------------------------------------------------

-- `kind` decides the formula (METHODOLOGY.md, section 5):
--   car        litres from distance and consumption, shared by the occupants
--   vehicle    a factor per vehicle-km, shared by the riders
--   passenger  a factor per passenger-km, never divided again (MET-013)
--   active     no operational emissions within the boundary (MET-011)
create table science.transport_modes (
  key text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  sort_order integer not null unique,
  name_tr text not null check (name_tr <> ''),
  name_en text not null check (name_en <> ''),
  kind text not null check (kind in ('car', 'vehicle', 'passenger', 'active')),
  max_occupants integer check (max_occupants between 1 and 9),
  factor_key text,
  check ((kind in ('car', 'vehicle')) = (max_occupants is not null)),
  check (kind not in ('car', 'active') or factor_key is null)
);
comment on column science.transport_modes.factor_key is
  'Null for vehicle and passenger modes without a supported factor.';

create table science.car_fuels (
  key text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  sort_order integer not null unique,
  name_tr text not null check (name_tr <> ''),
  name_en text not null check (name_en <> ''),
  consumption_unit text not null check (consumption_unit in ('L_per_100km', 'kWh_per_100km')),
  factor_key text
);
comment on column science.car_fuels.factor_key is
  'Null for electricity until a sourced charging efficiency exists (MET-015).';

alter table science.transport_modes enable row level security;
alter table science.car_fuels enable row level security;
create policy reference_data on science.transport_modes for select to carbonlite_api using (true);
create policy reference_data on science.car_fuels for select to carbonlite_api using (true);
grant select on science.transport_modes, science.car_fuels to carbonlite_api;

-- Keys match onboarding survey v1, plus the intercity coach.
insert into science.transport_modes
  (key, sort_order, name_tr, name_en, kind, max_occupants, factor_key)
values
  ('car', 10, 'Araba', 'Car', 'car', 9, null),
  ('motorcycle', 20, 'Motosiklet', 'Motorcycle', 'vehicle', 2, 'transport.motorcycle'),
  ('taxi', 30, 'Taksi', 'Taxi', 'passenger', null, 'transport.taxi'),
  ('bus', 40, 'Şehir içi otobüs', 'City bus', 'passenger', null, 'transport.bus'),
  ('coach', 50, 'Şehirlerarası otobüs', 'Intercity coach', 'passenger', null, 'transport.coach'),
  ('minibus', 60, 'Dolmuş, minibüs', 'Shared minibus', 'passenger', null, null),
  ('metro_tram', 70, 'Metro, tramvay', 'Metro, tram', 'passenger', null, null),
  ('train', 80, 'Tren', 'Train', 'passenger', null, null),
  ('ferry', 90, 'Vapur, feribot', 'Ferry', 'passenger', null, 'transport.ferry'),
  ('walking', 100, 'Yürüme', 'Walking', 'active', null, null),
  ('cycling', 110, 'Bisiklet', 'Cycling', 'active', null, null);

-- A non-plug-in hybrid only uses petrol, so it uses the petrol factor.
insert into science.car_fuels (key, sort_order, name_tr, name_en, consumption_unit, factor_key)
values
  ('petrol', 10, 'Benzin', 'Petrol', 'L_per_100km', 'transport.petrol'),
  ('diesel', 20, 'Dizel', 'Diesel', 'L_per_100km', 'transport.diesel'),
  ('lpg', 30, 'LPG', 'LPG', 'L_per_100km', 'transport.lpg'),
  ('hybrid', 40, 'Hibrit (şarj edilmeyen)', 'Hybrid (not plug-in)', 'L_per_100km',
    'transport.petrol'),
  ('electric', 50, 'Elektrik', 'Electric', 'kWh_per_100km', null);

-- app: trips -----------------------------------------------------------------

alter table app.activities drop constraint activities_category_check;
alter table app.activities add constraint activities_category_check
  check (category in ('food', 'transport'));
alter table app.activities drop constraint activities_unit_code_check;
alter table app.activities add constraint activities_unit_code_check
  check (unit_code in ('g', 'portion', 'km'));

create table app.transport_details (
  activity_id uuid primary key,
  user_id uuid not null,
  mode text not null references science.transport_modes (key),
  distance_km numeric not null check (distance_km > 0 and distance_km < 'Infinity'::numeric),
  fuel text references science.car_fuels (key),
  -- Per 100 km, in the fuel's unit. Null: the user does not know it.
  consumption numeric check (consumption > 0 and consumption < 'Infinity'::numeric),
  occupants integer check (occupants between 1 and 9),
  foreign key (activity_id, user_id) references app.activities (id, user_id) on delete cascade,
  check ((mode = 'car') = (fuel is not null)),
  check (mode = 'car' or consumption is null)
);

alter table app.transport_details enable row level security;
create policy owner_access on app.transport_details to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
grant select, insert on app.transport_details to carbonlite_api;
grant update (mode, distance_km, fuel, consumption, occupants)
  on app.transport_details to carbonlite_api;

-- Results: a known zero by method, besides factor results and unknowns -------

alter table app.emission_components drop constraint emission_components_category_check;
alter table app.emission_components add constraint emission_components_category_check
  check (category in ('food', 'transport'));
alter table app.emission_components drop constraint emission_components_uncomputable_check;
alter table app.emission_components add constraint emission_components_uncomputable_check
  check (uncomputable in (
    'missing_factor', 'unspecified_food', 'unapproved_portion',
    'unsupported_mode', 'missing_fuel_consumption', 'missing_charging_efficiency'
  ));
alter table app.emission_components
  add column method text not null default 'emission_factor'
  check (method in ('emission_factor', 'no_operational_emissions'));
alter table app.emission_components drop constraint emission_components_check1;
-- Walking and cycling are zero by the boundary, not by a factor or a guess.
alter table app.emission_components add constraint emission_components_result_check
  check (
    (method = 'emission_factor' and (kg_co2e is null) = (factor_version_id is null))
    or (method = 'no_operational_emissions'
      and kg_co2e = 0 and factor_version_id is null and uncomputable is null)
  );
