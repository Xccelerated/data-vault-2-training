-- business key: product.EAN
create table if not exists raw_vault.hub_product (
    product_hash_key   char(32)     not null primary key,
    product_bk         varchar      not null,
    load_date           timestamp    not null default now(),
    record_source        varchar      not null,
    unique (product_bk)
);

insert into raw_vault.hub_product (product_hash_key, product_bk, load_date, record_source)
select
    md5(upper(trim(p."EAN")))     as product_hash_key,
    trim(p."EAN")                 as product_bk,
    now()                         as load_date,
    'webshop.product'             as record_source
from public.product p
where not exists (
    select 1 from raw_vault.hub_product h
    where h.product_hash_key = md5(upper(trim(p."EAN")))
);
