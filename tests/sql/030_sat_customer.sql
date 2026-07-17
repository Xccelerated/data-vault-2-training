create table if not exists raw_vault.sat_customer (
    customer_hash_key   char(32)   not null references raw_vault.hub_customer,
    load_date             timestamp  not null,
    hash_diff              char(32)   not null,
    record_source            varchar    not null,
    name                       varchar,
    phone_number                varchar,
    primary key (customer_hash_key, load_date)
);

with source as (
    select
        md5(upper(trim(c.email)))                    as customer_hash_key,
        md5(concat_ws('|', c.name, c.phone_number))  as hash_diff,
        c.name,
        c.phone_number,
        now()                                        as load_date,
        'webshop.customer'                           as record_source
    from public.customer c
),
latest as (
    select distinct on (customer_hash_key)
        customer_hash_key, hash_diff
    from raw_vault.sat_customer
    order by customer_hash_key, load_date desc
)
insert into raw_vault.sat_customer (customer_hash_key, load_date, hash_diff, record_source, name, phone_number)
select s.customer_hash_key, s.load_date, s.hash_diff, s.record_source, s.name, s.phone_number
from source s
left join latest l on l.customer_hash_key = s.customer_hash_key
where l.customer_hash_key is null or l.hash_diff <> s.hash_diff;
