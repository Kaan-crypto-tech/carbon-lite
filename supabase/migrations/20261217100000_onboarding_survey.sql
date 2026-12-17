-- Onboarding survey: versioned definitions and submitted answers (P1-01).
-- REQ-CORE-001, REQ-DATA-001, 002, 006, REQ-FOOD-002, REQ-TRANS-001, REQ-LOG-003; DB-005.

-- Published definitions never change. A new question set is a new version,
-- so every response stays linked to the exact questions it answered.
create table app.survey_definitions (
  id uuid primary key default gen_random_uuid(),
  survey_key text not null check (survey_key ~ '^[a-z][a-z0-9_]*$'),
  version integer not null check (version > 0),
  definition jsonb not null check (jsonb_typeof(definition) = 'object'),
  status text not null check (status in ('published')),
  published_at timestamptz not null default now(),
  unique (survey_key, version),
  check (definition ->> 'survey_key' = survey_key and (definition ->> 'version')::integer = version)
);

create trigger immutable before update or delete on app.survey_definitions
  for each row execute function private.reject_change();

-- A submission is never edited. A newer one replaces it as the current
-- answers, and the older one keeps the period it was valid for (REQ-LOG-003).
create table app.survey_responses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  definition_id uuid not null references app.survey_definitions (id),
  status text not null default 'submitted' check (status in ('submitted')),
  submitted_at timestamptz not null default clock_timestamp(),
  unique (id, user_id)
);
create index on app.survey_responses (user_id, submitted_at desc);

-- One row per question as asked; `item` names the option a repeated question
-- is about ('' if none). Exactly one value kind, and "unknown" is not zero.
create table app.survey_answers (
  response_id uuid not null,
  user_id uuid not null,
  question_key text not null,
  item text not null default '',
  answer jsonb not null,
  provenance text not null check (provenance in ('user_reported', 'approximate')),
  primary key (response_id, question_key, item),
  foreign key (response_id, user_id)
    references app.survey_responses (id, user_id) on delete cascade,
  check (
    jsonb_typeof(answer) = 'object'
    -- A check constraint cannot use a subquery, so the keys are counted.
    and (answer ? 'choice')::int + (answer ? 'choices')::int
      + (answer ? 'number')::int + (answer ? 'unknown')::int = 1
    and (not answer ? 'choice' or jsonb_typeof(answer -> 'choice') = 'string')
    and (not answer ? 'choices' or jsonb_typeof(answer -> 'choices') = 'array')
    and (not answer ? 'number' or jsonb_typeof(answer -> 'number') = 'number')
    and (not answer ? 'unknown' or answer -> 'unknown' = 'true'::jsonb)
  )
);

alter table app.survey_definitions enable row level security;
alter table app.survey_responses enable row level security;
alter table app.survey_answers enable row level security;

create policy published on app.survey_definitions for select to carbonlite_api
  using (published_at <= now());
create policy owner_access on app.survey_responses to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));
create policy owner_access on app.survey_answers to carbonlite_api
  using (user_id = (select app.current_user_id()))
  with check (user_id = (select app.current_user_id()));

grant select on app.survey_definitions to carbonlite_api;
grant select, insert on app.survey_responses, app.survey_answers to carbonlite_api;

-- Survey v1. Kept identical to backend/app/modules/onboarding/definitions/onboarding_v1.json
-- (a test compares them).
insert into app.survey_definitions (survey_key, version, definition, status)
values ('onboarding', 1, $survey${
  "survey_key": "onboarding",
  "version": 1,
  "sections": [
    {
      "key": "food",
      "title": {
        "tr": "Yemek",
        "en": "Food"
      },
      "questions": [
        {
          "key": "food.groups",
          "type": "multi_choice",
          "label": {
            "tr": "Genelde hangilerini yersin?",
            "en": "Which of these do you usually eat?"
          },
          "help": {
            "tr": "Bir haftayı düşün. Doğru ya da yanlış cevap yok.",
            "en": "Think of a typical week. There are no right or wrong answers."
          },
          "options": [
            {
              "key": "beef",
              "label": {
                "tr": "Sığır eti",
                "en": "Beef"
              }
            },
            {
              "key": "lamb",
              "label": {
                "tr": "Kuzu / koyun eti",
                "en": "Lamb or mutton"
              }
            },
            {
              "key": "chicken",
              "label": {
                "tr": "Tavuk",
                "en": "Chicken"
              }
            },
            {
              "key": "fish_seafood",
              "label": {
                "tr": "Balık ve deniz ürünleri",
                "en": "Fish and seafood"
              }
            },
            {
              "key": "eggs",
              "label": {
                "tr": "Yumurta",
                "en": "Eggs"
              }
            },
            {
              "key": "cheese",
              "label": {
                "tr": "Peynir",
                "en": "Cheese"
              }
            },
            {
              "key": "milk_yogurt",
              "label": {
                "tr": "Süt ve yoğurt",
                "en": "Milk and yoghurt"
              }
            },
            {
              "key": "legumes",
              "label": {
                "tr": "Baklagiller (mercimek, nohut, fasulye)",
                "en": "Pulses (lentils, chickpeas, beans)"
              }
            },
            {
              "key": "grains",
              "label": {
                "tr": "Ekmek, pirinç, makarna, bulgur",
                "en": "Bread, rice, pasta, bulgur"
              }
            },
            {
              "key": "vegetables",
              "label": {
                "tr": "Sebzeler",
                "en": "Vegetables"
              }
            },
            {
              "key": "fruit",
              "label": {
                "tr": "Meyveler",
                "en": "Fruit"
              }
            }
          ]
        },
        {
          "key": "food.frequency",
          "type": "count",
          "for_each": "food.groups",
          "label": {
            "tr": "Haftada kaç kez yersin?",
            "en": "How many times a week do you eat it?"
          },
          "minimum": 1,
          "maximum": 35,
          "unit": "per_week"
        },
        {
          "key": "food.portion",
          "type": "single_choice",
          "for_each": "food.groups",
          "label": {
            "tr": "Genelde ne kadar yersin?",
            "en": "How much do you usually eat?"
          },
          "help": {
            "tr": "Kendi alışkanlığına göre seç; bu bir hedef değil.",
            "en": "Choose what is usual for you; this is not a target."
          },
          "options": [
            {
              "key": "small",
              "label": {
                "tr": "Az",
                "en": "A small amount"
              }
            },
            {
              "key": "medium",
              "label": {
                "tr": "Orta",
                "en": "A medium amount"
              }
            },
            {
              "key": "large",
              "label": {
                "tr": "Çok",
                "en": "A large amount"
              }
            }
          ]
        }
      ]
    },
    {
      "key": "transport",
      "title": {
        "tr": "Ulaşım",
        "en": "Transport"
      },
      "questions": [
        {
          "key": "transport.modes",
          "type": "multi_choice",
          "label": {
            "tr": "Haftalık olarak hangilerini kullanırsın?",
            "en": "Which of these do you use in a typical week?"
          },
          "options": [
            {
              "key": "car",
              "label": {
                "tr": "Otomobil",
                "en": "Car"
              }
            },
            {
              "key": "motorcycle",
              "label": {
                "tr": "Motosiklet",
                "en": "Motorcycle"
              }
            },
            {
              "key": "taxi",
              "label": {
                "tr": "Taksi",
                "en": "Taxi"
              }
            },
            {
              "key": "bus",
              "label": {
                "tr": "Otobüs",
                "en": "Bus"
              }
            },
            {
              "key": "minibus",
              "label": {
                "tr": "Dolmuş / minibüs",
                "en": "Shared minibus (dolmuş)"
              }
            },
            {
              "key": "metro_tram",
              "label": {
                "tr": "Metro / tramvay",
                "en": "Metro or tram"
              }
            },
            {
              "key": "train",
              "label": {
                "tr": "Tren",
                "en": "Train"
              }
            },
            {
              "key": "ferry",
              "label": {
                "tr": "Vapur / feribot",
                "en": "Ferry"
              }
            },
            {
              "key": "walking",
              "label": {
                "tr": "Yürüme",
                "en": "Walking"
              }
            },
            {
              "key": "cycling",
              "label": {
                "tr": "Bisiklet",
                "en": "Cycling"
              }
            }
          ]
        },
        {
          "key": "transport.trips",
          "type": "count",
          "for_each": "transport.modes",
          "label": {
            "tr": "Haftada kaç yolculuk yaparsın?",
            "en": "How many trips a week?"
          },
          "help": {
            "tr": "Gidiş ve dönüş ayrı yolculuktur.",
            "en": "Going and coming back are two trips."
          },
          "minimum": 1,
          "maximum": 70,
          "unit": "per_week"
        },
        {
          "key": "transport.distance",
          "type": "number",
          "for_each": "transport.modes",
          "label": {
            "tr": "Bir yolculuk ortalama kaç km?",
            "en": "How many km is one trip on average?"
          },
          "minimum": 0.1,
          "maximum": 1000,
          "unit": "km"
        },
        {
          "key": "car.fuel",
          "type": "single_choice",
          "show_if": {
            "question": "transport.modes",
            "any_of": [
              "car"
            ]
          },
          "label": {
            "tr": "Otomobil hangi yakıtla çalışıyor?",
            "en": "What does the car run on?"
          },
          "options": [
            {
              "key": "petrol",
              "label": {
                "tr": "Benzin",
                "en": "Petrol"
              }
            },
            {
              "key": "diesel",
              "label": {
                "tr": "Dizel",
                "en": "Diesel"
              }
            },
            {
              "key": "lpg",
              "label": {
                "tr": "LPG",
                "en": "LPG"
              }
            },
            {
              "key": "hybrid",
              "label": {
                "tr": "Hibrit (şarj edilmeyen)",
                "en": "Hybrid (not plug-in)"
              }
            },
            {
              "key": "electric",
              "label": {
                "tr": "Elektrik",
                "en": "Electric"
              }
            }
          ]
        },
        {
          "key": "car.consumption_litres",
          "type": "number",
          "show_if": {
            "question": "car.fuel",
            "any_of": [
              "petrol",
              "diesel",
              "lpg",
              "hybrid"
            ]
          },
          "label": {
            "tr": "100 km'de ortalama kaç litre yakıyor?",
            "en": "How many litres per 100 km on average?"
          },
          "minimum": 1,
          "maximum": 40,
          "unit": "L_per_100km"
        },
        {
          "key": "car.consumption_kwh",
          "type": "number",
          "show_if": {
            "question": "car.fuel",
            "any_of": [
              "electric"
            ]
          },
          "label": {
            "tr": "100 km'de ortalama kaç kWh harcıyor?",
            "en": "How many kWh per 100 km on average?"
          },
          "minimum": 5,
          "maximum": 60,
          "unit": "kWh_per_100km"
        },
        {
          "key": "car.occupancy",
          "type": "count",
          "show_if": {
            "question": "transport.modes",
            "any_of": [
              "car"
            ]
          },
          "label": {
            "tr": "Otomobilde genelde senin de dahil kaç kişi olur?",
            "en": "Usually, how many people are in the car, including you?"
          },
          "minimum": 1,
          "maximum": 9,
          "unit": "people"
        },
        {
          "key": "flights.short",
          "type": "count",
          "label": {
            "tr": "Son 12 ayda kaç kısa uçuş (3 saatten az) yaptın?",
            "en": "How many short flights (under 3 hours) in the last 12 months?"
          },
          "help": {
            "tr": "Her uçuş ayrı sayılır; gidiş-dönüş iki uçuştur.",
            "en": "Each flight counts once; a return trip is two flights."
          },
          "minimum": 0,
          "maximum": 100,
          "unit": "per_year"
        },
        {
          "key": "flights.long",
          "type": "count",
          "label": {
            "tr": "Son 12 ayda kaç uzun uçuş (3 saat ve üstü) yaptın?",
            "en": "How many long flights (3 hours or more) in the last 12 months?"
          },
          "minimum": 0,
          "maximum": 100,
          "unit": "per_year"
        }
      ]
    }
  ]
}$survey$::jsonb, 'published');

-- Account deletion now also removes survey answers.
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

revoke execute on all functions in schema app, private from public;
grant execute on function private.delete_current_account() to carbonlite_api;
