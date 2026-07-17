create table if not exists raw_vault.sat_order (
    order_hash_key   char(32)   not null references raw_vault.hub_order,
    load_date          timestamp  not null,
    hash_diff             char(32)   not null,
    record_source           varchar    not null,
    status                    varchar,
    primary key (order_hash_key, load_date)
);

with source as (
    select
        md5(o.id::text)          as order_hash_key,
        md5(o.status::text)      as hash_diff,
        o.status::text            as status,
        now()             as load_date,
        'webshop.orders' as record_source
    from public.orders o
),
latest as (
    select distinct on (order_hash_key)
        order_hash_key, hash_diff
    from raw_vault.sat_order
    order by order_hash_key, load_date desc
)
insert into raw_vault.sat_order (order_hash_key, load_date, hash_diff, record_source, status)
select s.order_hash_key, s.load_date, s.hash_diff, s.record_source, s.status
from source s
left join latest l on l.order_hash_key = s.order_hash_key
where l.order_hash_key is null or l.hash_diff <> s.hash_diff;
