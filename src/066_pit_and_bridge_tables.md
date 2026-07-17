# PIT & Bridge Tables

Querying the raw vault directly is powerful but slow - to get "what did this customer look like on March 3rd", you'd need to hunt through every satellite for the last row before that date, for every hub/link involved. PIT and Bridge tables are Business Vault structures that pre-compute this, so downstream queries (and data marts) stay fast.

![PIT table example](img/pit_table.svg)

## PIT (Point-In-Time) tables

- One row per (business key x snapshot date), pre-joining the correct satellite `load_date` for each snapshot
- Turns "find the satellite row that was active on this date" (a search) into "look up this date" (a lookup)
- Doesn't duplicate satellite data - it just stores the hash keys and load dates needed to jump straight to the right row

```sql
create table business_vault.pit_customer (
    customer_hash_key   char(32)   not null,
    snapshot_date        date       not null,
    sat_customer_load_date  timestamp,
    primary key (customer_hash_key, snapshot_date)
);
```

## Bridge tables

- Resolve many-to-many relationships (links) the same way PIT tables resolve hubs/satellites - a snapshot of which relationships were valid on a given date
- Especially useful when a query needs to walk through several links/hubs at once (e.g. customer -> order -> product -> category) - the bridge pre-computes the path so you're not joining half the vault every time

## Where they live

- Both live in the **Business Vault** - they're derived/precomputed structures, not raw source data, but they still don't apply business rules, they just improve queryability
- Data marts (the star schemas consumers actually query) are typically built **on top of** PIT and bridge tables, not directly on raw hubs/links/satellites

## Links

- [PIT and Bridge Tables in Business Vault Entities](https://www.scalefree.com/knowledge/webinars/data-vault-friday/using-pit-and-bridge-tables-in-business-vault-entities/)
- [AutomateDV: PITs and Bridges](https://automate-dv.com/2023/06/05/how-automatedv-uses-pits-and-bridges-to-enhance-your-data-vault/)
