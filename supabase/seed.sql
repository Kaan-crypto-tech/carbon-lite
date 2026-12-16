-- Local and CI databases only. Enables login for the API role with a fixed,
-- well-known password. Never run this file against a hosted database.
alter role carbonlite_api with login password 'carbonlite-local-only';
