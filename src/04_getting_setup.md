# Getting Setup

## Tooling

Everything here runs locally, no data warehouse account needed:

1. [Docker](https://docs.docker.com/desktop/) - runs Postgres (our stand-in source system) and the webshop simulator
2. [Task](https://taskfile.dev/installation/) - runs the same `Taskfile.yaml` commands used in dbt-training
3. A SQL client - `psql` is enough, but DBeaver/TablePlus/etc. work fine too
   1. `psql --version`

## Initializing our Project

1. `task get/webshop` - pulls down the webshop simulator source code (sparse-checkout of the `simulator/` folder)
2. `task build/webshop` - builds the simulator's Docker image
3. `task deploy` - starts Postgres + the simulator, which begins producing realistic webshop activity (customers, orders, payments, page views) into the `webshop` database
4. Connect and confirm:

   ```bash
   psql -h localhost -p 5432 -U webshop -d webshop
   ```

5. `\dt` to list the source tables that the simulator is populating

We will treat this `webshop` database as our **source system**. Everything you build in the exercises (hubs, links, satellites) will live in the same Postgres instance, in a separate `raw_vault` schema, so you can query source and vault side by side.

```sql
create schema if not exists raw_vault;
create schema if not exists business_vault;
```

## Links

- [Installing Docker](https://docs.docker.com/desktop/)
- [Installing Task](https://taskfile.dev/installation/)
- [psql docs](https://www.postgresql.org/docs/current/app-psql.html)
