-- satellite on a link: quantity/price describe the relationship between an
-- order and a product, not either hub on its own.
create table if not exists raw_vault.sat_order_item (
    order_item_hash_key   char(32)   not null references raw_vault.link_order_item,
    load_date               timestamp  not null,
    hash_diff                  char(32)   not null,
    record_source                 varchar    not null,
    quantity                        int,
    price                             numeric,
    primary key (order_item_hash_key, load_date)
);

with source as (
    select
        md5(oi.id::text)                                as order_item_hash_key,
        md5(concat_ws('|', oi.quantity::text, oi.price::text)) as hash_diff,
        oi.quantity, oi.price,
        now()                as load_date,
        'webshop.orderitem' as record_source
    from public.orderitem oi
),
latest as (
    select distinct on (order_item_hash_key)
        order_item_hash_key, hash_diff
    from raw_vault.sat_order_item
    order by order_item_hash_key, load_date desc
)
insert into raw_vault.sat_order_item (order_item_hash_key, load_date, hash_diff, record_source, quantity, price)
select s.order_item_hash_key, s.load_date, s.hash_diff, s.record_source, s.quantity, s.price
from source s
left join latest l on l.order_item_hash_key = s.order_item_hash_key
where l.order_item_hash_key is null or l.hash_diff <> s.hash_diff;
