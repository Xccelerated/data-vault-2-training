create table if not exists raw_vault.sat_product (
    product_hash_key   char(32)   not null references raw_vault.hub_product,
    load_date            timestamp  not null,
    hash_diff             char(32)   not null,
    record_source           varchar    not null,
    name                      varchar,
    description                 varchar,
    price                        numeric,
    discount_percent               numeric,
    inventory                       int,
    published                        boolean,
    primary key (product_hash_key, load_date)
);

with source as (
    select
        md5(upper(trim(p."EAN")))                                                                       as product_hash_key,
        md5(concat_ws('|', p.name, p.description, p.price::text, p.discount_percent::text, p.inventory::text, p.published::text)) as hash_diff,
        p.name, p.description, p.price, p.discount_percent, p.inventory, p.published,
        now()             as load_date,
        'webshop.product' as record_source
    from public.product p
),
latest as (
    select distinct on (product_hash_key)
        product_hash_key, hash_diff
    from raw_vault.sat_product
    order by product_hash_key, load_date desc
)
insert into raw_vault.sat_product (product_hash_key, load_date, hash_diff, record_source, name, description, price, discount_percent, inventory, published)
select s.product_hash_key, s.load_date, s.hash_diff, s.record_source, s.name, s.description, s.price, s.discount_percent, s.inventory, s.published
from source s
left join latest l on l.product_hash_key = s.product_hash_key
where l.product_hash_key is null or l.hash_diff <> s.hash_diff;
