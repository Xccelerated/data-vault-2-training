# Links

- A Link records a **relationship** between two or more hubs - always modeled as many-to-many, even if today it looks one-to-one or one-to-many (relationships change; the model shouldn't have to)
- A Link is just a set of hash keys pointing to hubs, plus its own hash key
- Standard columns:
  - `<link>_hash_key` - hash of the combined business keys of everything it connects
  - `<hub_a>_hash_key`, `<hub_b>_hash_key`, ... - foreign keys to the hubs involved
  - `load_date`, `record_source`
- A Link never carries descriptive attributes itself - if the relationship has attributes (like `orderitem.quantity`), those live in a satellite **on the link**

## Example: `link_customer_order`

Connects `hub_customer` and `hub_order`:

```sql
create table raw_vault.link_customer_order (
    customer_order_hash_key  char(32)  not null primary key,
    customer_hash_key        char(32)  not null references raw_vault.hub_customer,
    order_hash_key           char(32)  not null references raw_vault.hub_order,
    load_date                timestamp not null default now(),
    record_source            varchar   not null
);
```

```sql
insert into raw_vault.link_customer_order (customer_order_hash_key, customer_hash_key, order_hash_key, load_date, record_source)
select
    md5(concat(upper(trim(c.email)), '|', o.id::text))  as customer_order_hash_key,
    md5(upper(trim(c.email)))              as customer_hash_key,
    md5(o.id::text)                        as order_hash_key,
    now(),
    'webshop.orders'
from public.orders o
join public.customer c on c.id = o.customer
where not exists (
    select 1 from raw_vault.link_customer_order l
    where l.customer_order_hash_key = md5(concat(c.email, '|', o.id::text))
);
```

## Example: a link that also needs a satellite - `link_order_item`

`orderitem` connects `orders` and `product`, but it also carries `quantity` and `price` - those are transactional attributes of the relationship, not of either hub, so they belong in a satellite hanging off this link (see next chapter).

## Try it yourself

Sketch the links for:

- `link_customer_payment_provider` (from `customerpaymentprovider`) - note `customerpaymentprovider.provider` is a plain string, not a foreign key to `paymentprovider.id`, so you'll need to join on `paymentprovider.name` to find the right hash key
- `link_product_category` (from `productcategory`) - note a product can have several categories, and a category can have several products
- `link_order_item` (connecting `hub_order` and `hub_product`, from `orderitem`)

## Links

- [Data Vault Links](https://www.scalefree.com/data-vault/data-vault-series-link-entities/)
