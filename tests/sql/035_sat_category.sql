-- only the descriptive `name` lives here - the parent/child structure is
-- handled by link_category_hierarchy, not by a satellite attribute.
create table if not exists raw_vault.sat_category (
    category_hash_key   char(32)   not null references raw_vault.hub_category,
    load_date              timestamp  not null,
    hash_diff                 char(32)   not null,
    record_source                varchar    not null,
    name                           varchar,
    primary key (category_hash_key, load_date)
);

with source as (
    select
        md5(upper(trim(c.name)))     as category_hash_key,
        md5(c.name)                   as hash_diff,
        c.name,
        now()                         as load_date,
        'webshop.category'            as record_source
    from public.category c
),
latest as (
    select distinct on (category_hash_key)
        category_hash_key, hash_diff
    from raw_vault.sat_category
    order by category_hash_key, load_date desc
)
insert into raw_vault.sat_category (category_hash_key, load_date, hash_diff, record_source, name)
select s.category_hash_key, s.load_date, s.hash_diff, s.record_source, s.name
from source s
left join latest l on l.category_hash_key = s.category_hash_key
where l.category_hash_key is null or l.hash_diff <> s.hash_diff;
