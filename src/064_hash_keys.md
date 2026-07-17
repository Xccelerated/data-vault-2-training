# Hash Keys & Business Keys

## Business Keys

- The real-world identifier the *business* uses - not a database's internal auto-increment
- Must be something that would be recognized/reused if this entity showed up in another source system
- Sometimes a business key is composite (e.g. `order_number` + `store_id`), and sometimes the same conceptual key means different things across systems - that's what `record_source` and, later, same-as links are for

## Why Hash Keys instead of the business key itself, or a sequence?

- **Fixed length, consistent joins**: every hub/link/satellite joins on a fixed-length `char(32)` (MD5) or `char(64)` (SHA-256) value, regardless of how messy or composite the underlying business key is
- **No coordination needed to load in parallel**: with sequence-generated surrogate keys, you need a single authority handing out numbers. A hash is deterministic - any process, anywhere, computes the exact same hash key for the same business key without talking to anything else. This is what lets hubs, links, and satellites load in parallel and independently
- **Portable across platforms**: hashing works identically whether the target is Postgres, Snowflake, Spark, or anything else

## Recipe

1. Standardize first - trim whitespace, fix casing (usually `upper()`), handle nulls consistently. If you hash before standardizing, `Alice@Example.com` and `alice@example.com` will get **different** hash keys for what is really the same customer
2. Concatenate composite keys with a clear, reserved delimiter (`|` is common) so `('AB', 'C')` doesn't collide with `('A', 'BC')`
3. Hash it: `md5(...)` is the most common choice (faster, and collisions are a non-issue at data-warehouse row counts); SHA-256 if your organization has a policy requiring it

```sql
-- standardize, then hash
md5(upper(trim(customer.email)))

-- composite business key (generic example - webshop's own orders don't need this,
-- but many real order systems key on something like store_id + order_number instead of a single column)
md5(concat_ws('|', orders.store_id::text, orders.order_number::text))
```

- Keep the **hash_diff** concept (used in satellites) separate from the hash **key** concept - a hash key identifies *which record*, a hash diff detects *whether it changed*

## Links

- [Hash Keys in Data Vault](https://www.scalefree.com/blog/architecture/hash-keys-in-the-data-vault/)
