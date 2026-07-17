-- Small, deterministic dataset covering every case the exercises and the
-- reference SQL rely on: a customer with 2 orders, an order with 2 lines for
-- the *same* product (order_hash_key/product_hash_key alone wouldn't be
-- unique), a 3-level category hierarchy, a dangling/misspelled category
-- parent name, a dangling/misspelled payment provider name, and mixed casing
-- on the customer email to exercise hash-key standardization.

insert into public.customer (id, name, email, phone_number) values
    (1, 'Alice King', '  Alice@Example.com', '555-0100'),
    (2, 'Bob Diaz', 'bob@example.com', '555-0101')
on conflict (id) do nothing;

insert into public.customeraddress (id, customer, street, number, city, postal_code, country) values
    (1, 1, 'Main St', '10', 'Springfield', '11111', 'US'),
    (2, 2, 'Oak Ave', '22', 'Shelbyville', '22222', 'US')
on conflict (id) do nothing;

insert into public.paymentprovider (id, name, fixed_payment_costs, percentage_payment_costs) values
    (1, 'Stripe', 0.30, 2.9),
    (2, 'PayPal', 0.49, 3.5)
on conflict (id) do nothing;

insert into public.customerpaymentprovider (id, customer, provider, account_no) values
    (1, 1, 'Stripe', 'acct_111'),
    (2, 2, 'Paypl', 'acct_222')  -- deliberately misspelled: no matching paymentprovider.name
on conflict (id) do nothing;

insert into public.productbrand (id, name) values
    (1, 'Acme')
on conflict (id) do nothing;

insert into public.category (id, name, parent) values
    (1, 'Electronics', null),
    (2, 'Audio', 'Electronics'),
    (3, 'Headphones', 'Audio'),
    (4, 'Orphaned', 'NoSuchParent')  -- deliberately dangling parent name
on conflict (id) do nothing;

insert into public.product (id, name, description, "EAN", price, discount_percent, brand, inventory, published) values
    (1, 'Wireless Headphones', 'Noise cancelling', 'EAN-TEST-0001', 99.90, 0, 1, 50, true),
    (2, 'USB Cable', 'Braided, 1m', 'EAN-TEST-0002', 9.90, 0, 1, 200, true)
on conflict (id) do nothing;

insert into public.productcategory (id, category, product) values
    (1, 3, 1),
    (2, 1, 2)
on conflict (id) do nothing;

insert into public.orders (id, customer, status, customer_address) values
    (1, 1, 'placed', 1),
    (2, 2, 'paid', 2)
on conflict (id) do nothing;

insert into public.orderitem (id, "order", product, quantity, price) values
    (1, 1, 1, 1, 99.90),
    (2, 1, 1, 1, 99.90),  -- same order, same product, second line
    (3, 2, 2, 3, 9.90)
on conflict (id) do nothing;
