-- connects hub_customer <-> hub_order
create table if not exists raw_vault.link_customer_order (
    customer_order_hash_key   char(32)   not null primary key,
    customer_hash_key          char(32)   not null references raw_vault.hub_customer,
    order_hash_key              char(32)   not null references raw_vault.hub_order,
    load_date                    timestamp  not null default now(),
    record_source                 varchar    not null
);

insert into raw_vault.link_customer_order (customer_order_hash_key, customer_hash_key, order_hash_key, load_date, record_source)
select
    md5(concat_ws('|', upper(trim(c.email)), o.id::text))  as customer_order_hash_key,
    md5(upper(trim(c.email)))                              as customer_hash_key,
    md5(o.id::text)                                        as order_hash_key,
    now(),
    'webshop.orders'
from public.orders o
join public.customer c on c.id = o.customer
where not exists (
    select 1 from raw_vault.link_customer_order l
    where l.customer_order_hash_key = md5(concat_ws('|', upper(trim(c.email)), o.id::text))
);
