-- connects hub_order <-> hub_product
-- driven by orderitem.id, since an order can legitimately contain more than
-- one line for the same product, so (order, product) alone isn't unique.
create table if not exists raw_vault.link_order_item (
    order_item_hash_key   char(32)   not null primary key,
    order_hash_key          char(32)   not null references raw_vault.hub_order,
    product_hash_key         char(32)   not null references raw_vault.hub_product,
    load_date                 timestamp  not null default now(),
    record_source              varchar    not null
);

insert into raw_vault.link_order_item (order_item_hash_key, order_hash_key, product_hash_key, load_date, record_source)
select
    md5(oi.id::text)          as order_item_hash_key,
    md5(oi."order"::text)     as order_hash_key,
    md5(upper(trim(p."EAN"))) as product_hash_key,
    now(),
    'webshop.orderitem'
from public.orderitem oi
join public.product p on p.id = oi.product
where not exists (
    select 1 from raw_vault.link_order_item l
    where l.order_item_hash_key = md5(oi.id::text)
);
