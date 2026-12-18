# Joan's Store — Store Management & POS (MVP starter)

A responsive React + TypeScript application for a traditional sari-sari store. Includes a local-first demo with IndexedDB persistence, product management, stock adjustments, POS, payment methods, customer credit ledger, expenses, reports, PDF and spreadsheet-compatible CSV exports, activity history, and camera barcode scanning.

## Important implementation status

This package is a **working local MVP/demo**, not yet a production multi-device store system.

- Account credentials and profiles are managed in Supabase Authentication and the `profiles` table. The app does not contain local demo accounts.
- Operational records are stored in the current browser's IndexedDB. They persist in that browser but are not automatically shared with another laptop/phone.
- The Supabase environment option currently enables Supabase Auth sign-in and reads `profiles`; the app's operational CRUD is still local IndexedDB. A cloud data sync engine and conflict-resolution process are not yet implemented.
- `database/schema.sql` provides the relational schema, RLS policies, and atomic PostgreSQL RPCs for cloud checkout, credit payments, payment verification/archive/restore, and admin sale voids. The current React app still performs operational CRUD in local IndexedDB; it does not yet call these RPCs or sync operational records across devices.
- Offline mode currently means local browser storage and local transactions. It does not yet provide cross-device offline synchronization.
- The language switch currently changes the greeting only; full translation is a follow-up task.

Do not use demo mode for real customer or financial records. Do not deploy with demo credentials. Back up any demo data before clearing browser storage.

## Requirements

- Node.js LTS (includes npm)
- Windows 10/11, macOS or Linux
- Modern Chrome/Edge/Firefox
- Camera permission for barcode scanning; use `localhost` or HTTPS

## Windows quick start

1. Install Node.js LTS from https://nodejs.org/ if `node` and `npm` are not recognized.
2. Extract this ZIP.
3. Double-click `START-JOANS-STORE.bat` or run the following commands in PowerShell from this folder:

```powershell
npm install
npm run dev
```

4. Open the local URL printed by Vite, usually http://localhost:5173.

Local development authentication and sample data are for development only. Production builds require Supabase Auth configuration; never use demo credentials for real accounts.

## Included modules

- Dashboard and low-stock alerts
- Product creation/editing and barcode registration; admin product deletion archives items so sale and stock history stays intact, with restore support
- Manual stock-in / stock-out with remarks and movement history
- Image-first POS product tiles, product search, cart, cash/GCash/Maya/bank transfer/credit/split payment
- Persistent light/dark theme and a forest-green-and-white sari-sari awning-inspired page header spanning the app
- Digital receipt and print-friendly receipt
- Automatic local stock deduction on checkout
- Sales history and admin-authorized void action
- Customer registration (no customer login), duplicate checks, searchable POS customer selection, active/inactive accounts, credit purchase profiles, and chronological ledgers
- POS credit and split tender that records only the unpaid sale balance as customer credit; admin voids add auditable credit reversals
- Credit payments recorded as pending verification, admin verification, cash-received confirmation, optional payment references/proof, and admin archive/restore with reason and audit trail
- Store supplies/product-related expenses
- Basic sales, estimated gross profit, net profit and best-seller reports
- PDF and CSV sales exports (CSV files open in spreadsheet applications)
- Activity log
- Browser camera barcode scanner using ZXing Browser

## Supabase setup (authentication/schema starter)

1. Create a Supabase project.
2. Run `database/schema.sql` in the SQL Editor on a new project.
3. Create the store row and three Auth users in Supabase Auth.
4. Add a `profiles` row for each Auth user with the same Auth UUID, the store UUID, full name, role (`admin` or `cashier`) and `active=true`.
5. Copy `.env.example` to `.env.local` and fill in the project URL and publishable/anon key.
6. Restart the Vite server.

The SQL is a starter and must be reviewed and tested against the target Supabase project before production. Do not expose the Supabase service-role key in browser code.

## Camera barcode scanning

- Use the Scan barcode button in POS.
- Allow camera permission.
- A scanned code must already match a product's barcode field.
- Camera APIs require localhost or HTTPS in modern browsers.
- Manual search remains available if lighting or camera focus makes scanning unreliable.

## Build for production

```powershell
npm install
npm run build
npm run preview
```

The compiled site is written to `dist/`.

## Deploy to GitHub Pages

The included `.github/workflows/deploy.yml` builds and deploys the site when code is pushed to the `main` branch.

1. Push this project to a GitHub repository. Keep `.env.local` private; it is excluded by `.gitignore`.
2. In the repository, open **Settings → Secrets and variables → Actions** and add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` as repository secrets.
3. GitHub Pages is enabled automatically by the workflow. If your repository permissions prevent the workflow from enabling it, set the source to **GitHub Actions** in **Settings → Pages**.
4. Push to `main` or run the workflow manually from the **Actions** tab. GitHub will show the published URL in the Pages deployment environment.

The workflow handles the base URL for both project pages and `username.github.io` sites. The browser app only uses the Supabase publishable/anon key; never put the service-role key in GitHub Actions or frontend code.

**Important:** GitHub Pages only hosts the frontend. In this version, operational records still use browser-local IndexedDB and do not synchronize across devices, even when Supabase Auth is configured. Do not use the published app for live multi-device sales or customer financial records until the operational Supabase data layer is implemented and tested.

## Backups

The local demo database lives in the browser's IndexedDB under `joans-store-local`. The current MVP does not include a database export/restore tool. Do not clear browser site data if you need to preserve local test records.

## Suggested next engineering tasks

1. Implement a secure Supabase data layer for all operational tables.
2. Implement atomic checkout and void RPC functions.
3. Implement outbox-based offline synchronization with idempotency keys and conflict review.
4. Add admin-created cashier accounts and secure session audit logging.
5. Add data backup/restore and full bilingual UI.
6. Add tests for payment splits, stock race conditions, credit reversals and profit calculations.
