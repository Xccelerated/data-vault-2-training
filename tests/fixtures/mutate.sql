-- Applied between the 2nd and 3rd load pass in smoke_test.sh to prove:
--   - a genuinely new source row produces a new hub row (hub_customer grows)
--   - a changed descriptive attribute produces a new satellite row
--     (sat_product grows) without touching the hub (hub_product stays put)

insert into public.customer (id, name, email, phone_number) values
    (3, 'Cara Lopez', 'cara@example.com', '555-0102')
on conflict (id) do nothing;

update public.product set price = 109.90 where "EAN" = 'EAN-TEST-0001';
