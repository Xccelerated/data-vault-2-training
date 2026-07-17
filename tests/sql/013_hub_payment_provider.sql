-- business key: paymentprovider.name
-- customerpaymentprovider.provider is a plain string, not a numeric FK to
-- paymentprovider.id, so `name` is the only usable business key here.
create table if not exists raw_vault.hub_payment_provider (
    payment_provider_hash_key   char(32)     not null primary key,
    payment_provider_bk         varchar      not null,
    load_date                    timestamp    not null default now(),
    record_source                 varchar      not null,
    unique (payment_provider_bk)
);

insert into raw_vault.hub_payment_provider (payment_provider_hash_key, payment_provider_bk, load_date, record_source)
select
    md5(upper(trim(pp.name)))     as payment_provider_hash_key,
    trim(pp.name)                  as payment_provider_bk,
    now()                          as load_date,
    'webshop.paymentprovider'      as record_source
from public.paymentprovider pp
where not exists (
    select 1 from raw_vault.hub_payment_provider h
    where h.payment_provider_hash_key = md5(upper(trim(pp.name)))
);
