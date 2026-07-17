-- hierarchical link: hub_category back to itself, via category.parent (a
-- string holding the *parent's name*, not category.id)
create table if not exists raw_vault.link_category_hierarchy (
    category_hierarchy_hash_key   char(32)   not null primary key,
    parent_category_hash_key        char(32)   not null references raw_vault.hub_category,
    child_category_hash_key          char(32)   not null references raw_vault.hub_category,
    load_date                          timestamp  not null default now(),
    record_source                       varchar    not null
);

insert into raw_vault.link_category_hierarchy (category_hierarchy_hash_key, parent_category_hash_key, child_category_hash_key, load_date, record_source)
select
    md5(concat_ws('|', upper(trim(c.parent)), upper(trim(c.name))))  as category_hierarchy_hash_key,
    md5(upper(trim(c.parent)))                                       as parent_category_hash_key,
    md5(upper(trim(c.name)))                                          as child_category_hash_key,
    now(),
    'webshop.category'
from public.category c
-- defensive inner join: only build the link when the parent name actually
-- resolves to a real category row (guards against dangling/misspelled
-- parent references in source, which is a real risk with a string-typed FK)
join public.category parent_cat on parent_cat.name = c.parent
where c.parent is not null
and not exists (
    select 1 from raw_vault.link_category_hierarchy l
    where l.category_hierarchy_hash_key = md5(concat_ws('|', upper(trim(c.parent)), upper(trim(c.name))))
);
