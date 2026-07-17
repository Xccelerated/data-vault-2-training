# Loading Patterns

- **Insert-only, always**: raw vault tables never get an `UPDATE` or a `DELETE`. History is built by inserting new rows, never by mutating old ones
- **Hubs**: insert the business key + hash key if the hash key doesn't already exist. That's it - one check, one insert
- **Links**: same pattern as hubs - insert the relationship's hash key if it doesn't already exist. A relationship, once it existed, always existed (even if it's since ended - see effectivity satellites)
- **Satellites**: insert a new row only when the `hash_diff` for a given parent hash key has changed since the last load. This is what keeps satellites from growing a new row every single load even when nothing changed
- **Everything can load in parallel**: because hash keys are deterministic and don't require coordination, hubs, links, and satellites for the same batch can all be loaded concurrently, and different source systems can load independently of each other
- **Never re-load history**: because business rules aren't applied until the Business Vault / marts layer, a change in business logic never requires reprocessing the raw vault - only the layer above it

## A typical load order (safe, not strictly required given the above)

1. Hubs
2. Links
3. Satellites (on hubs and on links)

## Try it yourself

Go back to your `hub_product`, `link_order_item`, and `sat_product` sketches from the last two chapters and actually create + load them into `raw_vault`, following the insert-only pattern shown for `hub_customer`/`sat_customer`. Re-run your load statements a second time - confirm nothing duplicates.

## Links

- [Data Vault Loading Patterns](https://makingdatameaningful.com/data-vault-hubs-links-and-satellites-with-associated-loading-patterns/)
