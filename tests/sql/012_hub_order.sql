-- business key: orders.id - webshop has no separate order number, so the
-- surrogate genuinely doubles as the business key here (see Getting Setup / Hubs).
create table if not exists raw_vault.hub_order (
    order_hash_key   char(32)     not null primary key,
    order_bk         varchar      not null,
    load_date         timestamp    not null default now(),
    record_source      varchar      not null,
    unique (order_bk)
);

insert into raw_vault.hub_order (order_hash_key, order_bk, load_date, record_source)
select
    md5(o.id::text)   as order_hash_key,
    o.id::text        as order_bk,
    now()             as load_date,
    'webshop.orders'  as record_source
from public.orders o
where not exists (
    select 1 from raw_vault.hub_order h
    where h.order_hash_key = md5(o.id::text)
);
