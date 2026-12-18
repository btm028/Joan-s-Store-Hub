# Supabase account provisioning notes

The included SQL schema is a starter. For the first cloud-auth test:

1. Create the store row in `public.stores` and copy its UUID.
2. In Supabase Authentication, create three users with email/password credentials (one admin and two cashiers).
3. Copy each Auth user's UUID.
4. Insert a matching profile row, using the same store UUID for all three users.

If your database already has the starter schema and login returns
`Cannot coerce the result to a single JSON object`, run
`database/FIX-PROFILE-POLICY.sql` in the Supabase SQL Editor before signing in.

Example (replace every placeholder):

```sql
insert into public.profiles (id, store_id, full_name, role, active)
values
  ('ADMIN_AUTH_UUID', 'STORE_UUID', 'Store Admin', 'admin', true),
  ('CASHIER1_AUTH_UUID', 'STORE_UUID', 'Cashier 1', 'cashier', true),
  ('CASHIER2_AUTH_UUID', 'STORE_UUID', 'Cashier 2', 'cashier', true);
```

Use unique strong passwords for every account. The application does not store or authenticate local demo accounts; all account credentials must be managed in Supabase Authentication.
