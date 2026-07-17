# Advanced Link Patterns

## Same-As Links

- Records that two business keys refer to the **same real-world thing** - e.g. two customer records created because someone signed up twice with slightly different emails
- Modeled as a link between two instances of the same hub
- This is a **business rule** (a human or a matching algorithm decided these are the same), so same-as links live in the Business Vault, never the raw vault
- Raw data is never deleted or merged - the same-as link just tells downstream consumers "treat these as one"

## Hierarchical Links

- A relationship from a hub back to **itself** - e.g. `category.parent` in the webshop schema
- The link table has two foreign keys to the same hub, aliased so it's clear which is which:

```sql
create table raw_vault.link_category_hierarchy (
    category_hierarchy_hash_key  char(32)  not null primary key,
    parent_category_hash_key     char(32)  not null references raw_vault.hub_category,
    child_category_hash_key      char(32)  not null references raw_vault.hub_category,
    load_date                    timestamp not null default now(),
    record_source                varchar   not null
);
```

- These hierarchies can be ragged (different depths per branch), skip-level, or in bad source data, even circular - your queries walking the hierarchy need to be resilient to that

## Effectivity Satellites

- A special-purpose satellite (usually on a **link**) that tracks the validity period of a relationship, rather than descriptive attributes: `effective_from`, `effective_to`
- Answers "was this relationship active on this date", not "what did it look like"
- Example: a `customerpaymentprovider` relationship ending because a customer removed a payment method - the link row itself is never deleted, but an effectivity satellite records when it stopped being valid

```sql
create table raw_vault.eff_sat_customer_payment_provider (
    customer_payment_provider_hash_key  char(32)  not null references raw_vault.link_customer_payment_provider,
    load_date        timestamp  not null,
    record_source    varchar    not null,
    effective_from   timestamp  not null,
    effective_to     timestamp
);
```

## Links

- [Modelling a hierarchy in Data Vault](https://roelantvos.com/blog/modelling-a-hierarchy-in-data-vault/)
- [Effectivity Satellites on Links](https://www.scalefree.com/knowledge/webinars/data-vault-friday/effectivity-satellites-on-links/)
- [Resolving Re-Used Business Keys with the Business Vault](https://xebia.com/blog/resolving-re-used-business-keys-in-data-vault-2-0-with-the-business-vault/)
