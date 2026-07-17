-- business vault: precomputes, for today's snapshot, which sat_customer row
-- is the currently-active one per customer - a lookup instead of a scan.
-- PIT tables are derived/recomputed, so upsert (not insert-only) is correct here.
create table if not exists business_vault.pit_customer (
    customer_hash_key   char(32)   not null,
    snapshot_date         date       not null,
    sat_customer_load_date  timestamp,
    primary key (customer_hash_key, snapshot_date)
);

insert into business_vault.pit_customer (customer_hash_key, snapshot_date, sat_customer_load_date)
select
    s.customer_hash_key,
    current_date        as snapshot_date,
    max(s.load_date)     as sat_customer_load_date
from raw_vault.sat_customer s
where s.load_date <= now()
group by s.customer_hash_key
on conflict (customer_hash_key, snapshot_date)
do update set sat_customer_load_date = excluded.sat_customer_load_date;
