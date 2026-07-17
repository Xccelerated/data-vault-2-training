# Database Setup

If you tried to connect before running `task deploy`, you'd have gotten a connection error - obviously, because we don't have a database yet. Let's quickly spin one up.

Make sure you have docker installed `docker --version`. [docker desktop](https://docs.docker.com/desktop/install/mac-install/)

From the root of this repo, run `task deploy` (this wraps `docker compose up -d`)

If all went well, you should be able to connect to your local postgres copy of the webshop database at `localhost:5432` with user/password/db `webshop`/`webshop`/`webshop`.

## Explore the source

Before modeling anything, get familiar with what the simulator is actually producing - this is our source system, and understanding its shape (and its quirks) is half of Data Vault modeling:

```sql
\dt public.*
```

You should see (among others):

- `customer`, `customeraddress`, `customerpaymentprovider`, `paymentprovider`
- `product`, `productbrand`, `category`, `productcategory`
- `orders`, `orderitem`
- `event`

Take a few minutes to `select * from <table> limit 10;` on each. Notice:

- `customer` has a natural business key candidate: `email` (its own surrogate `id` is just an auto-increment, not something any other source system would recognize)
- `category` is self-referencing (`parent`) - a hierarchy
- `orderitem` is a pure many-to-many junction between `orders` and `product`, carrying its own attributes (`quantity`, `price`)
- `customerpaymentprovider` links a customer to a `paymentprovider` - a customer can have more than one

Keep this schema open in a second terminal/tab - we'll refer back to it constantly while designing hubs, links, and satellites in the next chapter.
