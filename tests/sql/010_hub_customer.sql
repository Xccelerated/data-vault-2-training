-- business key: customer.email
create table if not exists raw_vault.hub_customer (
    customer_hash_key   char(32)     not null primary key,
    customer_bk         varchar      not null,
    load_date            timestamp    not null default now(),
    record_source         varchar      not null,
    unique (customer_bk)
);

insert into raw_vault.hub_customer (customer_hash_key, customer_bk, load_date, record_source)
select
    md5(upper(trim(c.email)))     as customer_hash_key,
    trim(c.email)                 as customer_bk,
    now()                         as load_date,
    'webshop.customer'            as record_source
from public.customer c
where not exists (
    select 1 from raw_vault.hub_customer h
    where h.customer_hash_key = md5(upper(trim(c.email)))
);
