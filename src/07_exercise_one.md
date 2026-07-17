# Exercise One

## Model the Raw Vault

Using the `webshop` source schema explored in [Database Setup](./05_db_setup.md), design and load a raw vault covering the customer/product/order domain.

Required entities:

- Hubs: `hub_customer`, `hub_product`, `hub_order`, `hub_payment_provider`, `hub_category`
- Links: `link_customer_order`, `link_order_item` (order <-> product), `link_customer_payment_provider`, `link_product_category`
- Satellites: `sat_customer`, `sat_product`, `sat_order` (status), `sat_order_item` (quantity, price), `sat_payment_provider`, `sat_category` (name)

> `customerpaymentprovider.provider` is a plain string, not a foreign key to `paymentprovider.id` - so `hub_payment_provider`'s business key has to be `paymentprovider.name`, and the join from `customerpaymentprovider` to `paymentprovider` happens by matching that name. This kind of "soft" reference (correct in practice, not enforced by the schema) is common in real source systems - Data Vault just captures it as-is via the business key, warts and all.

Steps:

1. For each hub, identify a sensible business key (not just the source's `id` column) - write it down before writing any SQL
2. Create the tables in the `raw_vault` schema
3. Write insert-only load statements for each hub, then each link, then each satellite (see [Loading Patterns](./065_loading_patterns.md))
4. Re-run all your load statements a second time against the same source data - confirm hubs/links don't duplicate, and confirm satellites only add a new row when something actually changed

- keep hash key generation consistent (same standardization rules) everywhere a business key is hashed
- a diagram of your model (hubs, links, satellites and how they connect) is a good sanity check before you start writing DDL

Stretch Goal:

- Let the simulator keep producing new orders/customers in the background (it already is, once `task deploy` is running) and re-run your loads on a timer - confirm your raw vault picks up new records and new satellite versions without any manual intervention
