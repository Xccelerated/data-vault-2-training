-- effectivity satellite on link_customer_payment_provider: tracks whether a
-- customer<->payment-provider relationship is currently valid, not what it
-- looks like. Insert-only, same as any other satellite: "closing" a
-- relationship is a new row with effective_to populated, never an update.
create table if not exists raw_vault.eff_sat_customer_payment_provider (
    customer_payment_provider_hash_key   char(32)   not null references raw_vault.link_customer_payment_provider,
    load_date                              timestamp  not null,
    hash_diff                                 char(32)   not null,
    record_source                                varchar    not null,
    effective_from                                 timestamp  not null,
    effective_to                                     timestamp,
    primary key (customer_payment_provider_hash_key, load_date)
);

-- open (or keep open) every relationship currently present in source
with latest as (
    select distinct on (customer_payment_provider_hash_key)
        customer_payment_provider_hash_key, effective_from, effective_to
    from raw_vault.eff_sat_customer_payment_provider
    order by customer_payment_provider_hash_key, load_date desc
),
currently_active as (
    select md5(cpp.id::text) as customer_payment_provider_hash_key
    from public.customerpaymentprovider cpp
),
to_open as (
    select ca.customer_payment_provider_hash_key
    from currently_active ca
    left join latest l on l.customer_payment_provider_hash_key = ca.customer_payment_provider_hash_key
    where l.customer_payment_provider_hash_key is null
)
insert into raw_vault.eff_sat_customer_payment_provider
    (customer_payment_provider_hash_key, load_date, hash_diff, record_source, effective_from, effective_to)
select
    customer_payment_provider_hash_key,
    now(),
    md5(concat_ws('|', now()::text, 'NULL')),
    'webshop.customerpaymentprovider',
    now(),
    null
from to_open;

-- close any relationship whose latest row is still open but no longer
-- exists in the current source extract
with latest as (
    select distinct on (customer_payment_provider_hash_key)
        customer_payment_provider_hash_key, effective_from, effective_to
    from raw_vault.eff_sat_customer_payment_provider
    order by customer_payment_provider_hash_key, load_date desc
),
currently_active as (
    select md5(cpp.id::text) as customer_payment_provider_hash_key
    from public.customerpaymentprovider cpp
),
to_close as (
    select l.customer_payment_provider_hash_key, l.effective_from
    from latest l
    where l.effective_to is null
    and not exists (
        select 1 from currently_active ca
        where ca.customer_payment_provider_hash_key = l.customer_payment_provider_hash_key
    )
)
insert into raw_vault.eff_sat_customer_payment_provider
    (customer_payment_provider_hash_key, load_date, hash_diff, record_source, effective_from, effective_to)
select
    customer_payment_provider_hash_key,
    now(),
    md5(concat_ws('|', effective_from::text, now()::text)),
    'webshop.customerpaymentprovider',
    effective_from,
    now()
from to_close;
