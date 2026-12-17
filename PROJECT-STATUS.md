# Joan's Store project status

## Implemented in this package
- Responsive React/TypeScript interface
- Local demo role selection (admin/cashier)
- IndexedDB persistence
- Product CRUD, manual stock adjustment and movement log; admin product deletion archives items with restore support and preserves sale history
- Image-first POS product tiles, product search, and split payments
- Persistent light/dark mode and sari-sari awning-inspired header
- Local stock deduction on checkout
- Digital/printable receipt
- Sales list and admin void action with stock return
- Customer credit module: registration, duplicate checks, searchable POS customer picker, dashboard, profiles, purchase/payment history, and derived balance/status
- Credit payments remain pending until admin verification; cash confirmation, optional proof/reference, admin archive/restore, and audit history
- POS credit and split tender with customer-linked outstanding amounts
- Admin voids add a credit reversal ledger entry; original sales and payments remain visible
- Expenses
- Basic reports and PDF/CSV exports
- ZXing camera barcode scanning

## Not yet production-ready
- Supabase operational data synchronization
- Secure cloud account provisioning and complete RLS-backed CRUD
- React operational CRUD is still local IndexedDB and does not yet invoke the PostgreSQL checkout/payment/verification/archive/void RPCs
- Multi-device offline sync and conflict resolution
- Full English/Filipino translation
- Complete automated test suite
- Backup/restore interface

Use sample data only until the production items above are completed and tested.
