-- Joan's Store: Supabase/PostgreSQL starter schema
-- Run in Supabase SQL Editor on a NEW project. Review before using in a live store.
create extension if not exists pgcrypto;

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Joan''s Store',
  currency text not null default 'PHP',
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  store_id uuid references public.stores(id) on delete restrict,
  full_name text not null,
  role text not null check (role in ('admin','cashier')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  name text not null,
  created_at timestamptz not null default now(),
  unique(store_id,name)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  category_id uuid references public.categories(id),
  name text not null,
  barcode text,
  sku text,
  image_url text,
  cost_price numeric(12,2) not null default 0 check(cost_price >= 0),
  selling_price numeric(12,2) not null default 0 check(selling_price >= 0),
  stock_quantity numeric(12,2) not null default 0 check(stock_quantity >= 0),
  reorder_level numeric(12,2) not null default 5 check(reorder_level >= 0),
  active boolean not null default true,
  updated_at timestamptz not null default now(),
  unique(store_id,barcode)
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  customer_number text not null default ('CUS-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))),
  name text not null,
  contact_number text,
  address_notes text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  receipt_number text not null,
  cashier_id uuid references public.profiles(id),
  customer_id uuid references public.customers(id),
  subtotal numeric(12,2) not null check(subtotal >= 0),
  total_amount numeric(12,2) not null check(total_amount >= 0),
  amount_paid numeric(12,2) not null default 0 check(amount_paid >= 0),
  change_amount numeric(12,2) not null default 0 check(change_amount >= 0),
  credit_amount numeric(12,2) not null default 0 check(credit_amount >= 0),
  status text not null default 'completed' check(status in ('completed','voided')),
  voided_by uuid references public.profiles(id),
  void_reason text,
  created_at timestamptz not null default now(),
  unique(store_id,receipt_number)
);

create table if not exists public.sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references public.sales(id) on delete restrict,
  product_id uuid references public.products(id),
  product_name text not null,
  barcode text,
  quantity numeric(12,2) not null check(quantity > 0),
  unit_price numeric(12,2) not null check(unit_price >= 0),
  unit_cost numeric(12,2) not null check(unit_cost >= 0),
  line_total numeric(12,2) not null check(line_total >= 0)
);

create table if not exists public.sale_payments (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references public.sales(id) on delete restrict,
  method text not null check(method in ('Cash','GCash','Maya','Bank Transfer','Credit / Utang')),
  amount numeric(12,2) not null check(amount >= 0),
  recorded_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  product_id uuid references public.products(id),
  movement_type text not null check(movement_type in ('stock-in','stock-out','adjustment','sale','void')),
  quantity numeric(12,2) not null check(quantity >= 0),
  quantity_before numeric(12,2) not null,
  quantity_after numeric(12,2) not null,
  reference_id uuid,
  remarks text,
  actor_id uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.credit_transactions (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  customer_id uuid not null references public.customers(id),
  sale_id uuid references public.sales(id),
  transaction_reference text,
  transaction_type text not null check(transaction_type in ('charge','payment','reversal')),
  amount numeric(12,2) not null check(amount > 0),
  payment_method text,
  payment_status text not null default 'verified' check(payment_status in ('pending_verification','verified','archived')),
  payment_reference text,
  proof_reference text,
  cash_received_confirmed boolean,
  verified_by uuid references public.profiles(id),
  verified_at timestamptz,
  archived_from_status text check(archived_from_status in ('pending_verification','verified')),
  archive_reason text,
  archived_by uuid references public.profiles(id),
  archived_at timestamptz,
  restored_by uuid references public.profiles(id),
  restored_at timestamptz,
  remarks text,
  recorded_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

-- Safe additions for projects that already created the starter tables.
alter table public.customers add column if not exists customer_number text;
alter table public.customers add column if not exists address_notes text;
alter table public.customers add column if not exists active boolean not null default true;
update public.customers
set customer_number = 'CUS-' || upper(substr(replace(id::text, '-', ''), 1, 8))
where customer_number is null;
alter table public.customers alter column customer_number set not null;
alter table public.customers alter column customer_number
  set default ('CUS-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)));
alter table public.sale_payments add column if not exists recorded_by uuid references public.profiles(id);
alter table public.credit_transactions add column if not exists transaction_reference text;
alter table public.credit_transactions add column if not exists payment_status text not null default 'verified';
alter table public.credit_transactions add column if not exists payment_reference text;
alter table public.credit_transactions add column if not exists proof_reference text;
alter table public.credit_transactions add column if not exists cash_received_confirmed boolean;
alter table public.credit_transactions add column if not exists verified_by uuid references public.profiles(id);
alter table public.credit_transactions add column if not exists verified_at timestamptz;
alter table public.credit_transactions add column if not exists archived_from_status text;
alter table public.credit_transactions add column if not exists archive_reason text;
alter table public.credit_transactions add column if not exists archived_by uuid references public.profiles(id);
alter table public.credit_transactions add column if not exists archived_at timestamptz;
alter table public.credit_transactions add column if not exists restored_by uuid references public.profiles(id);
alter table public.credit_transactions add column if not exists restored_at timestamptz;
alter table public.credit_transactions drop constraint if exists credit_transactions_payment_status_check;
alter table public.credit_transactions add constraint credit_transactions_payment_status_check
  check(payment_status in ('pending_verification','verified','archived'));
alter table public.credit_transactions drop constraint if exists credit_transactions_archived_from_status_check;
alter table public.credit_transactions add constraint credit_transactions_archived_from_status_check
  check(archived_from_status is null or archived_from_status in ('pending_verification','verified'));

create unique index if not exists customers_store_customer_number_uq
  on public.customers(store_id, customer_number);
create unique index if not exists customers_store_normalized_contact_uq
  on public.customers(store_id, (regexp_replace(contact_number, '[^0-9]', '', 'g')))
  where contact_number is not null and regexp_replace(contact_number, '[^0-9]', '', 'g') <> '';
create unique index if not exists credit_transactions_store_reference_uq
  on public.credit_transactions(store_id, transaction_reference)
  where transaction_reference is not null;

create table if not exists public.credit_transaction_events (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  credit_transaction_id uuid not null references public.credit_transactions(id) on delete restrict,
  event_type text not null check(event_type in ('recorded','verified','archived','restored')),
  actor_id uuid references public.profiles(id),
  reason text,
  created_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id),
  category text not null check(category in ('Product-related','Store supplies')),
  description text not null,
  amount numeric(12,2) not null check(amount > 0),
  recorded_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  store_id uuid references public.stores(id),
  actor_id uuid references public.profiles(id),
  action text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Helper: authenticated user's store and role. SECURITY DEFINER avoids recursive RLS checks.
create or replace function public.current_store_id() returns uuid
language sql stable security definer set search_path=public
as $$ select store_id from public.profiles where id=auth.uid() and active=true limit 1 $$;
create or replace function public.current_role() returns text
language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() and active=true limit 1 $$;

-- A single server transaction records the sale, its item snapshots, tender,
-- stock movements and any remaining customer credit.
create or replace function public.checkout_sale(
  p_receipt_number text,
  p_items jsonb,
  p_payments jsonb,
  p_customer_id uuid default null,
  p_change_amount numeric default 0
) returns uuid
language plpgsql security definer set search_path=public,pg_temp
as $$
declare
  v_store_id uuid := public.current_store_id();
  v_sale_id uuid := gen_random_uuid();
  v_product public.products%rowtype;
  v_item jsonb;
  v_payment jsonb;
  v_product_id uuid;
  v_quantity numeric(12,2);
  v_total numeric(12,2) := 0;
  v_paid numeric(12,2) := 0;
  v_credit numeric(12,2);
  v_method text;
  v_amount numeric(12,2);
begin
  if v_store_id is null or public.current_role() not in ('admin','cashier') then
    raise exception 'An active store account is required';
  end if;
  if nullif(trim(p_receipt_number), '') is null or p_items is null or jsonb_typeof(p_items) <> 'array' then
    raise exception 'Receipt number and a sale item array are required';
  end if;
  if jsonb_array_length(p_items) = 0 then raise exception 'At least one sale item is required'; end if;
  if exists (
    select 1 from jsonb_array_elements(p_items) as item(value)
    group by item.value->>'product_id' having count(*) > 1
  ) then raise exception 'Duplicate product lines are not allowed'; end if;
  if p_change_amount < 0 then raise exception 'Change cannot be negative'; end if;

  for v_item in select value from jsonb_array_elements(p_items) order by (value->>'product_id')::uuid
  loop
    v_product_id := (v_item->>'product_id')::uuid;
    v_quantity := (v_item->>'quantity')::numeric;
    if v_quantity is null or v_quantity <= 0 then raise exception 'Sale quantities must be positive'; end if;
    select * into v_product
      from public.products
      where id = v_product_id and store_id = v_store_id and active = true
      for update;
    if not found then raise exception 'A sale product is unavailable'; end if;
    if v_product.stock_quantity < v_quantity then raise exception 'Insufficient stock for %', v_product.name; end if;
    v_total := v_total + v_product.selling_price * v_quantity;
  end loop;

  if p_payments is not null and jsonb_typeof(p_payments) <> 'array' then
    raise exception 'Payments must be an array';
  end if;
  for v_payment in select value from jsonb_array_elements(coalesce(p_payments, '[]'::jsonb))
  loop
    v_method := v_payment->>'method';
    v_amount := (v_payment->>'amount')::numeric;
    if v_method is null or v_method not in ('Cash','GCash','Maya','Bank Transfer') or v_amount is null or v_amount <= 0 then
      raise exception 'Invalid tender method or amount';
    end if;
    v_paid := v_paid + v_amount;
  end loop;
  if v_paid > v_total then raise exception 'Tender cannot exceed the sale total'; end if;
  v_credit := v_total - v_paid;
  if v_credit > 0 then
    if p_customer_id is null or not exists (
      select 1 from public.customers
      where id = p_customer_id and store_id = v_store_id and active = true
    ) then raise exception 'A valid active customer is required for credit'; end if;
  end if;

  insert into public.sales(
    id, store_id, receipt_number, cashier_id, customer_id, subtotal,
    total_amount, amount_paid, change_amount, credit_amount
  ) values (
    v_sale_id, v_store_id, p_receipt_number, auth.uid(), p_customer_id, v_total,
    v_total, v_paid, p_change_amount, v_credit
  );

  for v_item in select value from jsonb_array_elements(p_items) order by (value->>'product_id')::uuid
  loop
    v_product_id := (v_item->>'product_id')::uuid;
    v_quantity := (v_item->>'quantity')::numeric;
    select * into v_product from public.products where id = v_product_id and store_id = v_store_id for update;
    update public.products
      set stock_quantity = stock_quantity - v_quantity, updated_at = now()
      where id = v_product_id;
    insert into public.sale_items(
      sale_id, product_id, product_name, barcode, quantity, unit_price, unit_cost, line_total
    ) values (
      v_sale_id, v_product.id, v_product.name, v_product.barcode, v_quantity,
      v_product.selling_price, v_product.cost_price, v_product.selling_price * v_quantity
    );
    insert into public.inventory_movements(
      store_id, product_id, movement_type, quantity, quantity_before,
      quantity_after, reference_id, remarks, actor_id
    ) values (
      v_store_id, v_product.id, 'sale', v_quantity, v_product.stock_quantity,
      v_product.stock_quantity - v_quantity, v_sale_id, 'POS sale ' || p_receipt_number, auth.uid()
    );
  end loop;

  for v_payment in select value from jsonb_array_elements(coalesce(p_payments, '[]'::jsonb))
  loop
    insert into public.sale_payments(sale_id, method, amount, recorded_by)
    values (v_sale_id, v_payment->>'method', (v_payment->>'amount')::numeric, auth.uid());
  end loop;
  if v_credit > 0 then
    insert into public.credit_transactions(
      store_id, customer_id, sale_id, transaction_reference, transaction_type,
      amount, remarks, recorded_by
    ) values (
      v_store_id, p_customer_id, v_sale_id, p_receipt_number, 'charge',
      v_credit, 'Credit from POS sale ' || p_receipt_number, auth.uid()
    );
  end if;
  insert into public.activity_logs(store_id, actor_id, action, details)
  values (v_store_id, auth.uid(), 'sale_completed',
    jsonb_build_object('receipt', p_receipt_number, 'total', v_total, 'credit', v_credit));
  return v_sale_id;
end;
$$;

drop function if exists public.record_credit_payment(uuid,numeric,text,text);
create or replace function public.record_credit_payment(
  p_customer_id uuid,
  p_amount numeric,
  p_method text,
  p_remarks text default null,
  p_payment_reference text default null,
  p_proof_reference text default null,
  p_cash_received_confirmed boolean default false
) returns uuid
language plpgsql security definer set search_path=public,pg_temp
as $$
declare
  v_store_id uuid := public.current_store_id();
  v_customer public.customers%rowtype;
  v_balance numeric(12,2);
  v_pending numeric(12,2);
  v_id uuid := gen_random_uuid();
  v_reference text := 'PAY-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12));
begin
  if v_store_id is null or public.current_role() not in ('admin','cashier') then
    raise exception 'An active store account is required';
  end if;
  if p_amount is null or p_amount <= 0 or p_method is null or p_method not in ('Cash','GCash','Maya','Bank Transfer') then
    raise exception 'Enter a positive amount and supported payment method';
  end if;
  if p_method = 'Cash' and coalesce(p_cash_received_confirmed, false) = false then
    raise exception 'Confirm that cash was physically received';
  end if;
  select * into v_customer from public.customers
    where id = p_customer_id and store_id = v_store_id for update;
  if not found then raise exception 'Customer not found'; end if;
  select coalesce(sum(case
    when transaction_type = 'charge' then amount
    when transaction_type = 'reversal' then -amount
    when transaction_type = 'payment' and payment_status = 'verified' then -amount
    else 0 end), 0),
    coalesce(sum(case when transaction_type = 'payment' and payment_status = 'pending_verification' then amount else 0 end), 0)
    into v_balance, v_pending
    from public.credit_transactions
    where store_id = v_store_id and customer_id = p_customer_id;
  if v_balance <= 0 or p_amount > v_balance - v_pending then
    raise exception 'Payment exceeds the available outstanding customer balance';
  end if;
  insert into public.credit_transactions(
    id, store_id, customer_id, transaction_reference, transaction_type,
    amount, payment_method, payment_status, payment_reference, proof_reference,
    cash_received_confirmed, remarks, recorded_by
  ) values (
    v_id, v_store_id, p_customer_id, v_reference, 'payment',
    p_amount, p_method, 'pending_verification', nullif(trim(p_payment_reference), ''),
    nullif(trim(p_proof_reference), ''), case when p_method='Cash' then p_cash_received_confirmed else null end,
    p_remarks, auth.uid()
  );
  insert into public.credit_transaction_events(store_id, credit_transaction_id, event_type, actor_id)
  values (v_store_id, v_id, 'recorded', auth.uid());
  insert into public.activity_logs(store_id, actor_id, action, details)
  values (v_store_id, auth.uid(), 'credit_payment_pending',
    jsonb_build_object('reference', v_reference, 'customer_id', p_customer_id, 'amount', p_amount, 'method', p_method));
  return v_id;
end;
$$;

create or replace function public.verify_credit_payment(p_credit_transaction_id uuid)
returns void
language plpgsql security definer set search_path=public,pg_temp
as $$
declare
  v_store_id uuid := public.current_store_id();
  v_customer_id uuid;
  v_payment public.credit_transactions%rowtype;
  v_balance numeric(12,2);
begin
  if v_store_id is null or public.current_role() <> 'admin' then
    raise exception 'Admin approval is required to verify payments';
  end if;
  select customer_id into v_customer_id from public.credit_transactions
    where id=p_credit_transaction_id and store_id=v_store_id and transaction_type='payment';
  if not found then raise exception 'Payment record not found'; end if;
  perform 1 from public.customers where id=v_customer_id and store_id=v_store_id for update;
  if not found then raise exception 'Customer not found'; end if;
  select * into v_payment from public.credit_transactions
    where id=p_credit_transaction_id and store_id=v_store_id for update;
  if v_payment.payment_status <> 'pending_verification' then
    raise exception 'Payment is not pending verification';
  end if;
  select coalesce(sum(case
    when transaction_type = 'charge' then amount
    when transaction_type = 'reversal' then -amount
    when transaction_type = 'payment' and payment_status = 'verified' then -amount
    else 0 end), 0)
    into v_balance from public.credit_transactions
    where store_id=v_store_id and customer_id=v_customer_id;
  if v_payment.amount > v_balance then raise exception 'Payment exceeds the remaining balance'; end if;
  update public.credit_transactions set payment_status='verified', verified_by=auth.uid(), verified_at=now()
    where id=v_payment.id;
  insert into public.credit_transaction_events(store_id, credit_transaction_id, event_type, actor_id)
  values (v_store_id, v_payment.id, 'verified', auth.uid());
  insert into public.activity_logs(store_id, actor_id, action, details)
  values (v_store_id, auth.uid(), 'credit_payment_verified',
    jsonb_build_object('reference', v_payment.transaction_reference, 'customer_id', v_customer_id, 'amount', v_payment.amount));
end;
$$;

create or replace function public.archive_credit_payment(p_credit_transaction_id uuid, p_reason text)
returns void
language plpgsql security definer set search_path=public,pg_temp
as $$
declare
  v_store_id uuid := public.current_store_id();
  v_customer_id uuid;
  v_payment public.credit_transactions%rowtype;
begin
  if v_store_id is null or public.current_role() <> 'admin' then
    raise exception 'Admin approval is required to archive payments';
  end if;
  if nullif(trim(p_reason), '') is null then raise exception 'An archive reason is required'; end if;
  select customer_id into v_customer_id from public.credit_transactions
    where id=p_credit_transaction_id and store_id=v_store_id and transaction_type='payment';
  if not found then raise exception 'Payment record not found'; end if;
  perform 1 from public.customers where id=v_customer_id and store_id=v_store_id for update;
  if not found then raise exception 'Customer not found'; end if;
  select * into v_payment from public.credit_transactions
    where id=p_credit_transaction_id and store_id=v_store_id for update;
  if v_payment.payment_status='archived' then raise exception 'Payment is already archived'; end if;
  update public.credit_transactions
    set archived_from_status=payment_status, payment_status='archived',
      archive_reason=trim(p_reason), archived_by=auth.uid(), archived_at=now()
    where id=v_payment.id;
  insert into public.credit_transaction_events(store_id, credit_transaction_id, event_type, actor_id, reason)
  values (v_store_id, v_payment.id, 'archived', auth.uid(), trim(p_reason));
  insert into public.activity_logs(store_id, actor_id, action, details)
  values (v_store_id, auth.uid(), 'credit_payment_archived',
    jsonb_build_object('reference', v_payment.transaction_reference, 'customer_id', v_customer_id, 'amount', v_payment.amount, 'reason', trim(p_reason)));
end;
$$;

create or replace function public.restore_credit_payment(p_credit_transaction_id uuid, p_reason text)
returns void
language plpgsql security definer set search_path=public,pg_temp
as $$
declare
  v_store_id uuid := public.current_store_id();
  v_customer_id uuid;
  v_payment public.credit_transactions%rowtype;
  v_balance numeric(12,2);
  v_pending numeric(12,2);
  v_restore_status text;
begin
  if v_store_id is null or public.current_role() <> 'admin' then
    raise exception 'Admin approval is required to restore payments';
  end if;
  if nullif(trim(p_reason), '') is null then raise exception 'A restoration reason is required'; end if;
  select customer_id into v_customer_id from public.credit_transactions
    where id=p_credit_transaction_id and store_id=v_store_id and transaction_type='payment';
  if not found then raise exception 'Payment record not found'; end if;
  perform 1 from public.customers where id=v_customer_id and store_id=v_store_id for update;
  if not found then raise exception 'Customer not found'; end if;
  select * into v_payment from public.credit_transactions
    where id=p_credit_transaction_id and store_id=v_store_id for update;
  if v_payment.payment_status <> 'archived' then raise exception 'Payment is not archived'; end if;
  v_restore_status := coalesce(v_payment.archived_from_status, 'verified');
  select coalesce(sum(case
    when transaction_type = 'charge' then amount
    when transaction_type = 'reversal' then -amount
    when transaction_type = 'payment' and payment_status = 'verified' then -amount
    else 0 end), 0),
    coalesce(sum(case when transaction_type = 'payment' and payment_status = 'pending_verification' then amount else 0 end), 0)
    into v_balance, v_pending
    from public.credit_transactions
    where store_id=v_store_id and customer_id=v_customer_id;
  if v_payment.amount > v_balance-v_pending then raise exception 'Restoring this payment exceeds the available balance'; end if;
  update public.credit_transactions set payment_status=v_restore_status, restored_by=auth.uid(), restored_at=now()
    where id=v_payment.id;
  insert into public.credit_transaction_events(store_id, credit_transaction_id, event_type, actor_id, reason)
  values (v_store_id, v_payment.id, 'restored', auth.uid(), trim(p_reason));
  insert into public.activity_logs(store_id, actor_id, action, details)
  values (v_store_id, auth.uid(), 'credit_payment_restored',
    jsonb_build_object('reference', v_payment.transaction_reference, 'customer_id', v_customer_id, 'amount', v_payment.amount, 'reason', trim(p_reason)));
end;
$$;

create or replace function public.void_sale(p_sale_id uuid, p_reason text)
returns void
language plpgsql security definer set search_path=public,pg_temp
as $$
declare
  v_store_id uuid := public.current_store_id();
  v_sale public.sales%rowtype;
  v_item record;
  v_balance numeric(12,2);
  v_pending numeric(12,2);
  v_customer_id uuid;
  v_reference text := 'ADJ-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12));
begin
  if v_store_id is null or public.current_role() <> 'admin' then
    raise exception 'Admin approval is required to void a sale';
  end if;
  select * into v_sale from public.sales
    where id = p_sale_id and store_id = v_store_id for update;
  if not found or v_sale.status <> 'completed' then raise exception 'Completed sale not found'; end if;
  if v_sale.credit_amount > 0 then
    v_customer_id := v_sale.customer_id;
    perform id from public.customers
      where id = v_customer_id and store_id = v_store_id for update;
    if not found then raise exception 'Credit customer not found'; end if;
    select coalesce(sum(case
      when transaction_type = 'charge' then amount
      when transaction_type = 'reversal' then -amount
      when transaction_type = 'payment' and payment_status = 'verified' then -amount
      else 0 end), 0),
      coalesce(sum(case
        when transaction_type = 'payment' and payment_status = 'pending_verification' then amount
        else 0 end), 0)
      into v_balance, v_pending from public.credit_transactions
      where store_id = v_store_id and customer_id = v_sale.customer_id;
    if v_sale.credit_amount > v_balance - v_pending then
      raise exception 'Credit has been paid or has pending payments; resolve them before voiding';
    end if;
    insert into public.credit_transactions(
      store_id, customer_id, sale_id, transaction_reference, transaction_type,
      amount, remarks, recorded_by
    ) values (
      v_store_id, v_sale.customer_id, v_sale.id, v_reference, 'reversal',
      v_sale.credit_amount, 'Admin void adjustment: ' || coalesce(nullif(trim(p_reason), ''), v_sale.receipt_number), auth.uid()
    );
  end if;
  update public.sales set status = 'voided', voided_by = auth.uid(),
    void_reason = coalesce(nullif(trim(p_reason), ''), 'Admin void')
    where id = v_sale.id;
  for v_item in
    select product_id, quantity from public.sale_items where sale_id = v_sale.id
  loop
    if v_item.product_id is not null then
      update public.products
        set stock_quantity = stock_quantity + v_item.quantity, updated_at = now()
        where id = v_item.product_id and store_id = v_store_id;
      insert into public.inventory_movements(
        store_id, product_id, movement_type, quantity, quantity_before,
        quantity_after, reference_id, remarks, actor_id
      )
      select v_store_id, p.id, 'void', v_item.quantity,
        p.stock_quantity - v_item.quantity, p.stock_quantity, v_sale.id,
        'Void sale ' || v_sale.receipt_number, auth.uid()
      from public.products p where p.id = v_item.product_id and p.store_id = v_store_id;
    end if;
  end loop;
  insert into public.activity_logs(store_id, actor_id, action, details)
  values (v_store_id, auth.uid(), 'sale_voided',
    jsonb_build_object('receipt', v_sale.receipt_number, 'reason', p_reason, 'credit_reversal_reference', v_reference));
end;
$$;

alter table public.stores enable row level security;
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.customers enable row level security;
alter table public.sales enable row level security;
alter table public.sale_items enable row level security;
alter table public.sale_payments enable row level security;
alter table public.inventory_movements enable row level security;
alter table public.credit_transactions enable row level security;
alter table public.credit_transaction_events enable row level security;
alter table public.expenses enable row level security;
alter table public.activity_logs enable row level security;

-- Store members can read their store. Only admins can edit product/category/customer/expense data.
drop policy if exists "members read own store" on public.stores;
drop policy if exists "members read own profiles" on public.profiles;
drop policy if exists "admin manage profiles" on public.profiles;
drop policy if exists "members read categories" on public.categories;
drop policy if exists "admin manage categories" on public.categories;
drop policy if exists "members read products" on public.products;
drop policy if exists "admin manage products" on public.products;
drop policy if exists "members read customers" on public.customers;
drop policy if exists "members create customers" on public.customers;
drop policy if exists "admin update customers" on public.customers;
drop policy if exists "members read sales" on public.sales;
drop policy if exists "cashiers create sales" on public.sales;
drop policy if exists "admin void sales" on public.sales;
drop policy if exists "members read sale items" on public.sale_items;
drop policy if exists "members add sale items" on public.sale_items;
drop policy if exists "members read payments" on public.sale_payments;
drop policy if exists "members add payments" on public.sale_payments;
drop policy if exists "members read movements" on public.inventory_movements;
drop policy if exists "admin create movements" on public.inventory_movements;
drop policy if exists "members read credits" on public.credit_transactions;
drop policy if exists "members create credits" on public.credit_transactions;
drop policy if exists "admin read credit transaction events" on public.credit_transaction_events;
drop policy if exists "members read expenses" on public.expenses;
drop policy if exists "admin manage expenses" on public.expenses;
drop policy if exists "admin read logs" on public.activity_logs;
drop policy if exists "members write logs" on public.activity_logs;

create policy "members read own store" on public.stores for select to authenticated using(id=public.current_store_id());
create policy "members read own profiles" on public.profiles for select to authenticated using(store_id=public.current_store_id());
create policy "admin manage profiles" on public.profiles for all to authenticated using(store_id=public.current_store_id() and public.current_role()='admin') with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read categories" on public.categories for select to authenticated using(store_id=public.current_store_id());
create policy "admin manage categories" on public.categories for all to authenticated using(store_id=public.current_store_id() and public.current_role()='admin') with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read products" on public.products for select to authenticated using(store_id=public.current_store_id());
create policy "admin manage products" on public.products for all to authenticated using(store_id=public.current_store_id() and public.current_role()='admin') with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read customers" on public.customers for select to authenticated using(store_id=public.current_store_id());
create policy "members create customers" on public.customers for insert to authenticated with check(store_id=public.current_store_id());
create policy "admin update customers" on public.customers for update to authenticated using(store_id=public.current_store_id() and public.current_role()='admin') with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read sales" on public.sales for select to authenticated using(store_id=public.current_store_id());
create policy "cashiers create sales" on public.sales for insert to authenticated with check(store_id=public.current_store_id() and cashier_id=auth.uid());
create policy "admin void sales" on public.sales for update to authenticated using(store_id=public.current_store_id() and public.current_role()='admin') with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read sale items" on public.sale_items for select to authenticated using(exists(select 1 from public.sales s where s.id=sale_id and s.store_id=public.current_store_id()));
create policy "members add sale items" on public.sale_items for insert to authenticated with check(exists(select 1 from public.sales s where s.id=sale_id and s.store_id=public.current_store_id()));
create policy "members read payments" on public.sale_payments for select to authenticated using(exists(select 1 from public.sales s where s.id=sale_id and s.store_id=public.current_store_id()));
create policy "members add payments" on public.sale_payments for insert to authenticated with check(exists(select 1 from public.sales s where s.id=sale_id and s.store_id=public.current_store_id()));
create policy "members read movements" on public.inventory_movements for select to authenticated using(store_id=public.current_store_id());
create policy "admin create movements" on public.inventory_movements for insert to authenticated with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read credits" on public.credit_transactions for select to authenticated using(store_id=public.current_store_id());
create policy "members create credits" on public.credit_transactions for insert to authenticated with check(store_id=public.current_store_id());
create policy "admin read credit transaction events" on public.credit_transaction_events for select to authenticated using(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members read expenses" on public.expenses for select to authenticated using(store_id=public.current_store_id());
create policy "admin manage expenses" on public.expenses for all to authenticated using(store_id=public.current_store_id() and public.current_role()='admin') with check(store_id=public.current_store_id() and public.current_role()='admin');
create policy "admin read logs" on public.activity_logs for select to authenticated using(store_id=public.current_store_id() and public.current_role()='admin');
create policy "members write logs" on public.activity_logs for insert to authenticated with check(store_id=public.current_store_id() and actor_id=auth.uid());

-- All financial writes go through the atomic RPCs above. Do not allow direct
-- inserts/void updates that bypass stock, payment, credit or audit records.
drop policy if exists "cashiers create sales" on public.sales;
drop policy if exists "admin void sales" on public.sales;
drop policy if exists "members add sale items" on public.sale_items;
drop policy if exists "members add payments" on public.sale_payments;
drop policy if exists "members create credits" on public.credit_transactions;

revoke all on function public.checkout_sale(text,jsonb,jsonb,uuid,numeric) from public;
revoke all on function public.record_credit_payment(uuid,numeric,text,text,text,text,boolean) from public;
revoke all on function public.verify_credit_payment(uuid) from public;
revoke all on function public.archive_credit_payment(uuid,text) from public;
revoke all on function public.restore_credit_payment(uuid,text) from public;
revoke all on function public.void_sale(uuid,text) from public;
grant execute on function public.checkout_sale(text,jsonb,jsonb,uuid,numeric) to authenticated;
grant execute on function public.record_credit_payment(uuid,numeric,text,text,text,text,boolean) to authenticated;
grant execute on function public.verify_credit_payment(uuid) to authenticated;
grant execute on function public.archive_credit_payment(uuid,text) to authenticated;
grant execute on function public.restore_credit_payment(uuid,text) to authenticated;
grant execute on function public.void_sale(uuid,text) to authenticated;

-- The browser app currently uses IndexedDB for operational CRUD; configure and
-- test its cloud adapter to call these RPCs before enabling multi-device sales.
-- Never expose the Supabase service-role key in browser code.
