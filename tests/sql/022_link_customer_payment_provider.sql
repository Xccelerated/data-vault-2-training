-- connects hub_customer <-> hub_payment_provider
-- driven by customerpaymentprovider.id; joins to hub_payment_provider by
-- matching provider *name* since customerpaymentprovider.provider is a string,
-- not a foreign key to paymentprovider.id.
create table if not exists raw_vault.link_customer_payment_provider (
    customer_payment_provider_hash_key   char(32)   not null primary key,
    customer_hash_key                      char(32)   not null references raw_vault.hub_customer,
    payment_provider_hash_key               char(32)   not null references raw_vault.hub_payment_provider,
    load_date                                 timestamp  not null default now(),
    record_source                              varchar    not null
);

insert into raw_vault.link_customer_payment_provider (customer_payment_provider_hash_key, customer_hash_key, payment_provider_hash_key, load_date, record_source)
select
    md5(cpp.id::text)              as customer_payment_provider_hash_key,
    md5(upper(trim(c.email)))      as customer_hash_key,
    md5(upper(trim(cpp.provider))) as payment_provider_hash_key,
    now(),
    'webshop.customerpaymentprovider'
from public.customerpaymentprovider cpp
join public.customer c on c.id = cpp.customer
-- defensive inner join: only build the link when the provider name actually
-- resolves to a real paymentprovider row (guards against a dangling/misspelled
-- provider string, which is a real risk with a string-typed FK)
join public.paymentprovider pp on pp.name = cpp.provider
where not exists (
    select 1 from raw_vault.link_customer_payment_provider l
    where l.customer_payment_provider_hash_key = md5(cpp.id::text)
);
