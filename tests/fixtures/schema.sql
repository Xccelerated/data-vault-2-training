-- Mirrors the real webshop simulator schema (see dbt-training's
-- webshop/src/simulator/models.py) closely enough to exercise every
-- Data Vault entity in tests/sql/, including its rough edges:
--   - product."EAN" is quoted (mixed-case column name)
--   - orderitem."order" is quoted (reserved word used as a column name)
--   - customerpaymentprovider.provider and category.parent are plain
--     strings, not numeric foreign keys

create table if not exists public.customer (
    id             serial primary key,
    name           varchar,
    email          varchar,
    phone_number   varchar
);

create table if not exists public.customeraddress (
    id            serial primary key,
    customer      int references public.customer(id),
    street        varchar,
    number        varchar,
    city          varchar,
    postal_code   varchar,
    country       varchar
);

create table if not exists public.paymentprovider (
    id                          serial primary key,
    name                        varchar,
    fixed_payment_costs         float,
    percentage_payment_costs    float
);

create table if not exists public.customerpaymentprovider (
    id           serial primary key,
    customer     int references public.customer(id),
    provider     varchar,  -- matched to paymentprovider.name, not paymentprovider.id
    account_no   varchar
);

create table if not exists public.productbrand (
    id     serial primary key,
    name   varchar
);

create table if not exists public.category (
    id       serial primary key,
    name     varchar,
    parent   varchar  -- the *parent's name*, not category.id
);

create table if not exists public.product (
    id                  serial primary key,
    name                varchar,
    description         varchar,
    "EAN"               varchar,
    price               float,
    discount_percent    float default 0,
    brand               int references public.productbrand(id),
    inventory           int,
    published           boolean default true
);

create table if not exists public.productcategory (
    id         serial primary key,
    category   int references public.category(id),
    product    int references public.product(id)
);

create table if not exists public.orders (
    id                 serial primary key,
    customer           int references public.customer(id),
    status             varchar,
    customer_address   int references public.customeraddress(id)
);

create table if not exists public.orderitem (
    id         serial primary key,
    "order"    int references public.orders(id),
    product    int references public.product(id),
    quantity   int,
    price      float
);
