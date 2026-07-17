create table if not exists raw_vault.sat_payment_provider (
    payment_provider_hash_key   char(32)   not null references raw_vault.hub_payment_provider,
    load_date                     timestamp  not null,
    hash_diff                        char(32)   not null,
    record_source                       varchar    not null,
    fixed_payment_costs                    numeric,
    percentage_payment_costs                 numeric,
    primary key (payment_provider_hash_key, load_date)
);

with source as (
    select
        md5(upper(trim(pp.name)))                                              as payment_provider_hash_key,
        md5(concat_ws('|', pp.fixed_payment_costs::text, pp.percentage_payment_costs::text)) as hash_diff,
        pp.fixed_payment_costs, pp.percentage_payment_costs,
        now()                        as load_date,
        'webshop.paymentprovider'   as record_source
    from public.paymentprovider pp
),
latest as (
    select distinct on (payment_provider_hash_key)
        payment_provider_hash_key, hash_diff
    from raw_vault.sat_payment_provider
    order by payment_provider_hash_key, load_date desc
)
insert into raw_vault.sat_payment_provider (payment_provider_hash_key, load_date, hash_diff, record_source, fixed_payment_costs, percentage_payment_costs)
select s.payment_provider_hash_key, s.load_date, s.hash_diff, s.record_source, s.fixed_payment_costs, s.percentage_payment_costs
from source s
left join latest l on l.payment_provider_hash_key = s.payment_provider_hash_key
where l.payment_provider_hash_key is null or l.hash_diff <> s.hash_diff;
