# Supabase

Local configuration, versioned SQL migrations (`migrations/`) and database tests (`tests/`). The first migration arrives in P0-05.

Start the local services only with `scripts/local_supabase.sh`, as described in [SETUP.md](../docs/SETUP.md). Services that the project does not use are disabled in `config.jsonc`. Never edit a migration that has already been deployed.
