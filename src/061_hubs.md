# Hubs

- A Hub holds **only** the list of unique business keys for one business concept - nothing descriptive
- Standard columns:
  - `<entity>_hash_key` - hash of the business key(s), used for joins everywhere else in the model
  - `<entity>_business_key` (or the natural key columns themselves) - the real-world identifier
  - `load_date` (or `load_dts`) - when this key was first seen
  - `record_source` - which source system/table it came from
- One row per unique business key, **ever**. A hub never shrinks and a row is never updated - once a business key shows up, it's there forever
- Business keys should be things the *business* would recognize and reuse across systems - an auto-increment `id` from one table is rarely a good business key on its own

## Example: `hub_customer`

Using the `customer` table from webshop, `email` is a much better business key than the internal `id` - if this customer ever shows up in a second source system (e.g. a marketing platform), `email` is likely how you'd match them, `id` is not.

```sql
create table raw_vault.hub_customer (
    customer_hash_key   char(32)     not null primary key,
    customer_bk         varchar      not null,  -- business key: email
    load_date           timestamp    not null default now(),
    record_source       varchar      not null,
    unique (customer_bk)
);
```

Loading it (insert-only, skip anything already present):

```sql
insert into raw_vault.hub_customer (customer_hash_key, customer_bk, load_date, record_source)
select
    md5(upper(trim(c.email)))     as customer_hash_key,
    c.email                       as customer_bk,
    now()                         as load_date,
    'webshop.customer'            as record_source
from public.customer c
where not exists (
    select 1 from raw_vault.hub_customer h
    where h.customer_hash_key = md5(upper(trim(c.email)))
);
```

## Try it yourself

Identify the business key and sketch (don't load yet) a hub for:

- `hub_product` (hint: `EAN` is a much better business key than `product.id`)
- `hub_order` (hint: sometimes the surrogate `id` genuinely *is* the business key - when does that happen?)
- `hub_payment_provider`

## Links

- [Data Vault Hubs](https://www.scalefree.com/data-vault/data-vault-series-hub-entities/)
