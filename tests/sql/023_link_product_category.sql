-- connects hub_product <-> hub_category, driven by productcategory.id
create table if not exists raw_vault.link_product_category (
    product_category_hash_key   char(32)   not null primary key,
    product_hash_key              char(32)   not null references raw_vault.hub_product,
    category_hash_key              char(32)   not null references raw_vault.hub_category,
    load_date                        timestamp  not null default now(),
    record_source                     varchar    not null
);

insert into raw_vault.link_product_category (product_category_hash_key, product_hash_key, category_hash_key, load_date, record_source)
select
    md5(pc.id::text)          as product_category_hash_key,
    md5(upper(trim(p."EAN"))) as product_hash_key,
    md5(upper(trim(cat.name))) as category_hash_key,
    now(),
    'webshop.productcategory'
from public.productcategory pc
join public.product p on p.id = pc.product
join public.category cat on cat.id = pc.category
where not exists (
    select 1 from raw_vault.link_product_category l
    where l.product_category_hash_key = md5(pc.id::text)
);
