-- Food catalog, scientific registry, food logging and results (P1-02).
-- REQ-FOOD-001, 003, REQ-LOG-002, REQ-ACCOUNT-003, REQ-DATA-006, REQ-CALC-001, 007, 010,
-- REQ-SCI-005, 006, 008; MET-006, 007; DB-001, 003, 006.
--
-- This migration contains no emission factor. Approved factors arrive in their
-- own migration; until then every result is "uncomputable", never zero.

create schema science;
grant usage on schema science to carbonlite_api;

-- science: sources, factors and portions -------------------------------------

create table science.sources (
  id uuid primary key default gen_random_uuid(),
  key text not null unique check (key ~ '^[a-z][a-z0-9_]*$'),
  title text not null check (title <> ''),
  publisher text not null check (publisher <> ''),
  url text not null check (url <> ''),
  license text not null check (license <> ''),
  publication_year integer,
  retrieved_on date not null
);

-- Only reviewed factors are stored. "synthetic" is for tests, and the API
-- refuses it in every other environment. Uncertainty may be unknown.
create table science.factor_versions (
  id uuid primary key default gen_random_uuid(),
  factor_key text not null check (factor_key ~ '^[a-z][a-z0-9_.]*$'),
  version integer not null check (version > 0),
  value numeric not null check (value >= 0 and value < 'Infinity'::numeric),
  unit text not null,
  activity text not null check (activity <> ''),
  status text not null check (status in ('approved', 'synthetic')),
  geography text not null check (geography <> ''),
  reference_year integer not null,
  source_id uuid not null references science.sources (id),
  source_locator text not null check (source_locator <> ''),
  boundary text not null check (boundary <> ''),
  gwp_basis text not null check (gwp_basis = 'AR6 GWP100'),
  methodology text not null check (methodology <> ''),
  limitations text not null check (limitations <> ''),
  uncertainty text,
  approved_by text not null check (approved_by <> ''),
  approved_on date not null,
  unique (factor_key, version),
  unique (id, factor_key)
);

create table science.factor_sets (
  id uuid primary key default gen_random_uuid(),
  key text not null unique check (key <> ''),
  approved_by text not null check (approved_by <> ''),
  approved_on date not null
);

create table science.factor_set_members (
  factor_set_id uuid not null references science.factor_sets (id),
  factor_key text not null,
  factor_version_id uuid not null,
  primary key (factor_set_id, factor_key),
  foreign key (factor_version_id, factor_key) references science.factor_versions (id, factor_key)
);

-- Approval is separate from use: the newest row names the set in use, and a
-- null set means that none is.
create table science.factor_set_activations (
  id bigint generated always as identity primary key,
  factor_set_id uuid references science.factor_sets (id),
  activated_at timestamptz not null default now()
);

create table science.portion_versions (
  id uuid primary key default gen_random_uuid(),
  portion_key text not null check (portion_key ~ '^[a-z][a-z0-9_]*$'),
  version integer not null check (version > 0),
  mass_g numeric not null check (mass_g > 0 and mass_g < 'Infinity'::numeric),
  source_id uuid not null references science.sources (id),
  source_locator text not null check (source_locator <> ''),
  approved_by text,
  approved_on date,
  unique (portion_key, version),
  check ((approved_by is null) = (approved_on is null))
);

create table science.food_groups (
  key text primary key,
  sort_order integer not null unique,
  name_tr text not null check (name_tr <> ''),
  name_en text not null check (name_en <> '')
);

-- `basis` is the state in which the food is weighed. It must match the factor,
-- so a raw factor can never be applied to a cooked mass (MET-007).
create table science.foods (
  key text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  group_key text not null references science.food_groups (key),
  sort_order integer not null unique,
  name_tr text not null check (name_tr <> ''),
  name_en text not null check (name_en <> ''),
  basis text not null check (basis in ('raw', 'cooked', 'as_sold')),
  portion_key text,
  factor_key text
);
comment on column science.foods.portion_key is 'Null: no sourced portion, so grams only.';
comment on column science.foods.factor_key is 'Null: too unspecific to calculate.';

create trigger immutable before update or delete on science.factor_versions
  for each row execute function private.reject_change();
create trigger immutable before update or delete on science.factor_sets
  for each row execute function private.reject_change();
create trigger immutable before update or delete on science.factor_set_members
  for each row execute function private.reject_change();
create trigger immutable before update or delete on science.factor_set_activations
  for each row execute function private.reject_change();
create trigger kept before delete on science.portion_versions
  for each row execute function private.reject_change();
-- A portion may be approved once. Everything else about it is fixed.
create trigger immutable before update on science.portion_versions
  for each row
  when (
    old.approved_on is not null
    or (old.id, old.portion_key, old.version, old.mass_g, old.source_id, old.source_locator)
      is distinct from
      (new.id, new.portion_key, new.version, new.mass_g, new.source_id, new.source_locator)
  )
  execute function private.reject_change();

alter table science.sources enable row level security;
alter table science.factor_versions enable row level security;
alter table science.factor_sets enable row level security;
alter table science.factor_set_members enable row level security;
alter table science.factor_set_activations enable row level security;
alter table science.portion_versions enable row level security;
alter table science.food_groups enable row level security;
alter table science.foods enable row level security;

create policy reference_data on science.sources for select to carbonlite_api using (true);
create policy reference_data on science.factor_versions for select to carbonlite_api using (true);
create policy reference_data on science.factor_sets for select to carbonlite_api using (true);
create policy reference_data on science.factor_set_members
  for select to carbonlite_api using (true);
create policy reference_data on science.factor_set_activations
  for select to carbonlite_api using (true);
create policy reference_data on science.portion_versions for select to carbonlite_api using (true);
create policy reference_data on science.food_groups for select to carbonlite_api using (true);
create policy reference_data on science.foods for select to carbonlite_api using (true);

grant select on all tables in schema science to carbonlite_api;

insert into science.food_groups (key, sort_order, name_tr, name_en)
values
  ('beef', 1, 'Sığır eti', 'Beef'),
  ('lamb', 2, 'Kuzu / koyun eti', 'Lamb or mutton'),
  ('chicken', 3, 'Tavuk', 'Chicken'),
  ('fish_seafood', 4, 'Balık ve deniz ürünleri', 'Fish and seafood'),
  ('eggs', 5, 'Yumurta', 'Eggs'),
  ('cheese', 6, 'Peynir', 'Cheese'),
  ('milk_yogurt', 7, 'Süt ve yoğurt', 'Milk and yoghurt'),
  ('legumes', 8, 'Baklagiller (mercimek, nohut, fasulye)', 'Pulses (lentils, chickpeas, beans)'),
  ('grains', 9, 'Ekmek, pirinç, makarna, bulgur', 'Bread, rice, pasta, bulgur'),
  ('vegetables', 10, 'Sebzeler', 'Vegetables'),
  ('fruit', 11, 'Meyveler', 'Fruit');

insert into science.sources (key, title, publisher, url, license, publication_year, retrieved_on)
values (
  'tuber_2015_en',
  'Turkey Dietary Guidelines 2015 (TÜBER), publication 1046',
  'Ministry of Health of Türkiye',
  'https://hsgm.saglik.gov.tr/depo/birimler/saglikli-beslenme-ve-hareketli-hayat-db/Dokumanlar/Kitaplar/Turkiye-Beslenme-Rehberi-ingilizce.pdf',
  'Quotation with reference allowed, reproduction not allowed',
  2016,
  '2026-12-21'
);

-- Page numbers are those of the PDF file. Read once; a second check is pending,
-- so approved_by and approved_on stay empty.
insert into science.portion_versions (portion_key, version, mass_g, source_locator, source_id)
select v.portion_key, v.version, v.mass_g, v.locator, s.id
from (values
  ('meat_cooked', 1, 80, 'pp. 181, 208'),
  ('fish_cooked', 1, 150, 'pp. 181, 208'),
  ('egg', 1, 50, 'p. 138, Table 9.5: one egg'),
  ('white_cheese', 1, 60, 'pp. 149, 208'),
  ('kashar', 1, 40, 'pp. 149, 208'),
  ('yogurt', 1, 240, 'p. 139, Table 9.7'),
  ('legumes_cooked', 1, 130, 'pp. 149, 181'),
  ('bread', 1, 50, 'p. 183, Appendix 2.1.5'),
  ('rice_cooked', 1, 90, 'p. 183, Appendix 2.1.5'),
  ('pasta_cooked', 1, 75, 'p. 183, Appendix 2.1.5'),
  ('bulgur_cooked', 1, 90, 'p. 183, Appendix 2.1.5'),
  ('vegetables', 1, 150, 'p. 151'),
  ('vegetables_leafy_raw', 1, 75, 'p. 151'),
  ('potato', 1, 90, 'p. 151'),
  ('fruit', 1, 150, 'pp. 151, 208')
) as v (portion_key, version, mass_g, locator)
cross join (select id from science.sources where key = 'tuber_2015_en') as s;

-- Kashar uses the Gouda factor as an accepted proxy. Unspecified foods have no
-- factor until a sourced Turkish consumption mix exists.
insert into science.foods
  (key, group_key, sort_order, name_tr, name_en, basis, portion_key, factor_key)
values
  ('beef_steak', 'beef', 10, 'Dana eti (parça, biftek)', 'Beef (pieces, steak)', 'cooked', 'meat_cooked', 'food.beef_steak'),
  ('beef_mince', 'beef', 20, 'Dana kıyma, köfte', 'Minced beef, meatballs', 'cooked', 'meat_cooked', 'food.beef_mince'),
  ('lamb_leg', 'lamb', 30, 'Kuzu but', 'Leg of lamb', 'cooked', 'meat_cooked', 'food.lamb_leg'),
  ('lamb_shoulder', 'lamb', 40, 'Kuzu kol', 'Lamb shoulder', 'cooked', 'meat_cooked', 'food.lamb_shoulder'),
  ('chicken_with_skin', 'chicken', 50, 'Tavuk (derili)', 'Chicken (with skin)', 'cooked', 'meat_cooked', 'food.chicken_with_skin'),
  ('chicken_breast', 'chicken', 60, 'Tavuk göğsü (derisiz)', 'Chicken breast (no skin)', 'cooked', 'meat_cooked', 'food.chicken_breast'),
  ('anchovy', 'fish_seafood', 70, 'Hamsi', 'Anchovy', 'raw', null, 'food.anchovy'),
  ('horse_mackerel', 'fish_seafood', 80, 'İstavrit', 'Horse mackerel', 'raw', null, 'food.horse_mackerel'),
  ('mackerel', 'fish_seafood', 90, 'Uskumru', 'Mackerel', 'cooked', 'fish_cooked', 'food.mackerel'),
  ('bonito', 'fish_seafood', 100, 'Palamut', 'Bonito', 'raw', null, 'food.bonito'),
  ('sea_bream', 'fish_seafood', 110, 'Çipura', 'Sea bream', 'raw', null, 'food.sea_bream'),
  ('salmon', 'fish_seafood', 120, 'Somon', 'Salmon', 'cooked', 'fish_cooked', 'food.salmon'),
  ('mussel', 'fish_seafood', 130, 'Midye', 'Mussels', 'raw', null, 'food.mussel'),
  ('shrimp', 'fish_seafood', 140, 'Karides', 'Shrimp', 'raw', null, 'food.shrimp'),
  ('egg_raw', 'eggs', 150, 'Yumurta (çiğ, tarifte)', 'Egg (raw, in a recipe)', 'raw', 'egg', 'food.egg_raw'),
  ('egg_boiled', 'eggs', 160, 'Yumurta (haşlanmış)', 'Egg (boiled)', 'cooked', 'egg', 'food.egg_boiled'),
  ('white_cheese_cow', 'cheese', 170, 'Beyaz peynir (inek)', 'White cheese (cow)', 'as_sold', 'white_cheese', 'food.white_cheese_cow'),
  ('white_cheese_sheep', 'cheese', 180, 'Beyaz peynir (koyun)', 'White cheese (sheep)', 'as_sold', 'white_cheese', 'food.white_cheese_sheep'),
  ('kashar', 'cheese', 190, 'Kaşar', 'Kashar cheese', 'as_sold', 'kashar', 'food.gouda'),
  ('mozzarella', 'cheese', 200, 'Mozzarella', 'Mozzarella', 'as_sold', null, 'food.mozzarella'),
  ('milk_whole', 'milk_yogurt', 210, 'Süt (tam yağlı)', 'Milk (whole)', 'as_sold', null, 'food.milk_whole'),
  ('milk_semi_skimmed', 'milk_yogurt', 220, 'Süt (yarım yağlı)', 'Milk (semi-skimmed)', 'as_sold', null, 'food.milk_semi_skimmed'),
  ('yogurt', 'milk_yogurt', 230, 'Yoğurt (sade)', 'Yoghurt (plain)', 'as_sold', 'yogurt', 'food.yogurt'),
  ('lentils_red', 'legumes', 240, 'Kırmızı mercimek', 'Red lentils', 'cooked', 'legumes_cooked', 'food.lentils_red'),
  ('chickpeas', 'legumes', 250, 'Nohut', 'Chickpeas', 'cooked', 'legumes_cooked', 'food.chickpeas'),
  ('white_beans', 'legumes', 260, 'Kuru fasulye', 'White beans', 'cooked', 'legumes_cooked', 'food.white_beans'),
  ('kidney_beans', 'legumes', 270, 'Barbunya', 'Kidney beans', 'cooked', 'legumes_cooked', 'food.kidney_beans'),
  ('bread_white', 'grains', 280, 'Beyaz ekmek', 'White bread', 'as_sold', 'bread', 'food.bread_white'),
  ('bread_wholemeal', 'grains', 290, 'Tam buğday ekmeği', 'Wholemeal bread', 'as_sold', 'bread', 'food.bread_wholemeal'),
  ('flatbread', 'grains', 300, 'Pide, yassı ekmek', 'Flatbread, pita', 'as_sold', 'bread', 'food.flatbread'),
  ('rice', 'grains', 310, 'Pirinç pilavı', 'Rice', 'cooked', 'rice_cooked', 'food.rice'),
  ('pasta', 'grains', 320, 'Makarna', 'Pasta', 'cooked', 'pasta_cooked', 'food.pasta'),
  ('bulgur', 'grains', 330, 'Bulgur pilavı', 'Bulgur', 'cooked', 'bulgur_cooked', 'food.bulgur'),
  ('tomato', 'vegetables', 340, 'Domates', 'Tomato', 'raw', 'vegetables', 'food.tomato'),
  ('onion', 'vegetables', 350, 'Soğan', 'Onion', 'raw', 'vegetables', 'food.onion'),
  ('cucumber', 'vegetables', 360, 'Salatalık', 'Cucumber', 'raw', 'vegetables', 'food.cucumber'),
  ('sweet_pepper', 'vegetables', 370, 'Biber', 'Sweet pepper', 'raw', 'vegetables', 'food.sweet_pepper'),
  ('carrot', 'vegetables', 380, 'Havuç', 'Carrot', 'raw', 'vegetables', 'food.carrot'),
  ('eggplant', 'vegetables', 390, 'Patlıcan', 'Aubergine', 'raw', 'vegetables', 'food.eggplant'),
  ('zucchini', 'vegetables', 400, 'Kabak', 'Courgette', 'raw', 'vegetables', 'food.zucchini'),
  ('lettuce', 'vegetables', 410, 'Marul', 'Lettuce', 'raw', 'vegetables_leafy_raw', 'food.lettuce'),
  ('spinach', 'vegetables', 420, 'Ispanak', 'Spinach', 'raw', 'vegetables_leafy_raw', 'food.spinach'),
  ('cabbage', 'vegetables', 430, 'Lahana', 'Cabbage', 'raw', null, 'food.cabbage'),
  ('potato', 'vegetables', 440, 'Patates', 'Potato', 'raw', 'potato', 'food.potato'),
  ('apple', 'fruit', 450, 'Elma', 'Apple', 'raw', 'fruit', 'food.apple'),
  ('orange', 'fruit', 460, 'Portakal', 'Orange', 'raw', 'fruit', 'food.orange'),
  ('banana', 'fruit', 470, 'Muz', 'Banana', 'raw', 'fruit', 'food.banana'),
  ('grape', 'fruit', 480, 'Üzüm', 'Grapes', 'raw', 'fruit', 'food.grape'),
  ('watermelon', 'fruit', 490, 'Karpuz', 'Watermelon', 'raw', 'fruit', 'food.watermelon'),
  ('peach', 'fruit', 500, 'Şeftali', 'Peach', 'raw', 'fruit', 'food.peach'),
  ('apricot', 'fruit', 510, 'Kayısı', 'Apricot', 'raw', 'fruit', 'food.apricot'),
  ('strawberry', 'fruit', 520, 'Çilek', 'Strawberries', 'raw', 'fruit', 'food.strawberry'),
  ('lemon', 'fruit', 530, 'Limon', 'Lemon', 'raw', null, 'food.lemon'),
  ('mandarin', 'fruit', 540, 'Mandalina', 'Mandarin', 'raw', 'fruit', 'food.mandarin'),
  ('fish_unspecified', 'fish_seafood', 910, 'Balık (türünü bilmiyorum)', 'Fish (type unknown)', 'as_sold', null, null),
  ('vegetables_unspecified', 'vegetables', 920, 'Sebze (karışık veya bilmiyorum)', 'Vegetables (mixed or unknown)', 'as_sold', null, null),
  ('fruit_unspecified', 'fruit', 930, 'Meyve (karışık veya bilmiyorum)', 'Fruit (mixed or unknown)', 'as_sold', null, null);

-- app: activities ------------------------------------------------------------

create table app.activities (
  id uuid primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  category text not null check (category in ('food')),
  local_date date not null,
  timezone text not null check (char_length(timezone) between 1 and 64),
  -- As entered. The normalized mass is in the detail table.
  quantity numeric not null check (quantity > 0 and quantity < 'Infinity'::numeric),
  unit_code text not null check (unit_code in ('g', 'portion')),
  provenance text not null check (provenance in ('user_reported', 'approximate')),
  revision integer not null default 1 check (revision > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id)
);
create index on app.activities (user_id, local_date);

create table app.food_details (
  activity_id uuid primary key,
  user_id uuid not null,
  food_key text not null references science.foods (key),
  meal text not null check (meal in ('breakfast', 'lunch', 'dinner', 'snack', 'whole_day')),
  portion_version_id uuid references science.portion_versions (id),
  mass_g numeric not null check (mass_g > 0 and mass_g < 'Infinity'::numeric),
  foreign key (activity_id, user_id) references app.activities (id, user_id) on delete cascade
);
create index on app.food_details (user_id, food_key);

-- What an entry said before each edit (DB-003). Removed with the entry.
create table app.activity_revisions (
  activity_id uuid not null,
  user_id uuid not null,
  revision integer not null check (revision > 0),
  previous jsonb not null check (jsonb_typeof(previous) = 'object'),
  replaced_at timestamptz not null default now(),
  primary key (activity_id, revision),
  foreign key (activity_id, user_id) references app.activities (id, user_id) on delete cascade
);

-- One row per calculation. Older results stay, marked as not current.
create table app.calculation_runs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  activity_id uuid not null,
  activity_revision integer not null check (activity_revision > 0),
  method_version integer not null check (method_version > 0),
  factor_set_id uuid references science.factor_sets (id),
  is_current boolean not null default true,
  calculated_at timestamptz not null default now(),
  unique (id, user_id),
  foreign key (activity_id, user_id) references app.activities (id, user_id) on delete cascade
);
create unique index one_current_run on app.calculation_runs (activity_id) where is_current;
create index on app.calculation_runs (activity_id, user_id);

create table app.emission_components (
  run_id uuid not null,
  user_id uuid not null,
  component_key text not null,
  category text not null check (category in ('food')),
  local_date date not null,
  quantity numeric not null check (quantity >= 0),
  unit text not null,
  share numeric not null check (share between 0 and 1),
  provenance text not null check (provenance in ('user_reported', 'approximate')),
  factor_version_id uuid references science.factor_versions (id),
  kg_co2e numeric check (kg_co2e >= 0 and kg_co2e < 'Infinity'::numeric),
  uncomputable text check (
    uncomputable in ('missing_factor', 'unspecified_food', 'unapproved_portion')
  ),
  primary key (run_id, component_key),
  foreign key (run_id, user_id) references app.calculation_runs (id, user_id) on delete cascade,
  -- A result or a reason, never both and never neither (REQ-CALC-010).
  check ((kg_co2e is null) = (uncomputable is not null)),
  check ((kg_co2e is null) = (factor_version_id is null))
);

-- Receipts for safe retries. They hold a hash, not the content.
create table private.operations (
  user_id uuid not null references auth.users (id),
  operation_id uuid not null,
  request_hash text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, operation_id)
);

alter table app.activities enable row level security;
alter table app.food_details enable row level security;
alter table app.activity_revisions enable row level security;
alter table app.calculation_runs enable row level security;
alter table app.emission_components enable row level security;
alter table private.operations enable row level security;

create policy owner_access on app.activities to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on app.food_details to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on app.activity_revisions to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on app.calculation_runs to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on app.emission_components to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on private.operations to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));

grant select, insert, delete on app.activities to carbonlite_api;
grant update (local_date, timezone, quantity, unit_code, provenance, revision, updated_at)
  on app.activities to carbonlite_api;
grant select, insert on app.food_details to carbonlite_api;
grant update (food_key, meal, portion_version_id, mass_g) on app.food_details to carbonlite_api;
grant select, insert on app.activity_revisions, app.emission_components to carbonlite_api;
grant select, insert, update (is_current) on app.calculation_runs to carbonlite_api;
grant select, insert on private.operations to carbonlite_api;

-- Account deletion now also removes logged activities.
create or replace function private.delete_current_account()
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
  delete from private.operations where user_id = target;
  -- Details, revisions and results go with their activity.
  delete from app.activities where user_id = target;
  delete from app.survey_answers where user_id = target;
  delete from app.survey_responses where user_id = target;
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

revoke execute on all functions in schema app, private, science from public;
grant execute on function private.delete_current_account() to carbonlite_api;
