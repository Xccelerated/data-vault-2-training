# Satellites

![Hub, Link and Satellite example](img/hub_link_satellite.svg)

- A Satellite holds the **descriptive, changing** detail about a hub or a link, and keeps full history of every change
- Standard columns:
  - `<parent>_hash_key` - foreign key back to the hub or link it describes
  - `load_date` - when this version of the record became known
  - `load_end_date` (optional but common) - when it stopped being the current version (null = currently active)
  - `hash_diff` - a hash of all the descriptive columns, used to cheaply detect whether anything actually changed
  - `record_source`
  - ...then all the descriptive columns themselves
- One satellite per **source** and per **rate of change** - don't cram everything about a hub into one satellite if it comes from different systems or changes at different frequencies
- Never updated - a change means inserting a **new row** with a new `load_date` (and closing out the previous row's `load_end_date`, if you track it)

## Example: `sat_customer`

```sql
create table raw_vault.sat_customer (
    customer_hash_key  char(32)   not null references raw_vault.hub_customer,
    load_date          timestamp  not null,
    load_end_date      timestamp,
    hash_diff          char(32)   not null,
    record_source      varchar    not null,
    name               varchar,
    phone_number       varchar,
    primary key (customer_hash_key, load_date)
);
```

Loading it - only insert a new row if `hash_diff` changed since the last known version:

```sql
with source as (
    select
        md5(upper(trim(c.email)))                                    as customer_hash_key,
        md5(concat_ws('|', c.name, c.phone_number))                  as hash_diff,
        c.name,
        c.phone_number,
        now()                                                        as load_date,
        'webshop.customer'                                           as record_source
    from public.customer c
),
latest as (
    select distinct on (customer_hash_key)
        customer_hash_key, hash_diff
    from raw_vault.sat_customer
    order by customer_hash_key, load_date desc
)
insert into raw_vault.sat_customer (customer_hash_key, load_date, hash_diff, record_source, name, phone_number)
select s.customer_hash_key, s.load_date, s.hash_diff, s.record_source, s.name, s.phone_number
from source s
left join latest l on l.customer_hash_key = s.customer_hash_key
where l.customer_hash_key is null or l.hash_diff <> s.hash_diff;
```

## A satellite on a link: `sat_order_item`

Since `quantity`/`price` describe the *relationship* between an order and a product, this satellite hangs off `link_order_item`, not off either hub:

```sql
create table raw_vault.sat_order_item (
    order_item_hash_key  char(32)   not null references raw_vault.link_order_item,
    load_date            timestamp  not null,
    hash_diff            char(32)   not null,
    record_source        varchar    not null,
    quantity             int,
    price                numeric,
    primary key (order_item_hash_key, load_date)
);
```

## Try it yourself

- Build `sat_product` off `hub_product` (name, description, price, discount_percent, inventory, published)
- Build `sat_customer_address` - think carefully about whether this hangs off `hub_customer` directly, or whether address deserves its own hub + link (a customer can have multiple addresses - does that change your answer?)

## Links

- [Data Vault Satellites](https://www.scalefree.com/data-vault/data-vault-series-satellite-entities/)
