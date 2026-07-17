-- business key: category.name
-- category.parent is a plain string holding the *parent's name*, not a numeric
-- FK to category.id, so `name` has to be the business key for the self-join
-- in link_category_hierarchy to work at all.
create table if not exists raw_vault.hub_category (
    category_hash_key   char(32)     not null primary key,
    category_bk          varchar      not null,
    load_date              timestamp    not null default now(),
    record_source           varchar      not null,
    unique (category_bk)
);

insert into raw_vault.hub_category (category_hash_key, category_bk, load_date, record_source)
select
    md5(upper(trim(c.name)))     as category_hash_key,
    trim(c.name)                  as category_bk,
    now()                         as load_date,
    'webshop.category'            as record_source
from public.category c
where not exists (
    select 1 from raw_vault.hub_category h
    where h.category_hash_key = md5(upper(trim(c.name)))
);
