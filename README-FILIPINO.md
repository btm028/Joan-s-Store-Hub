# Joan's Store — Maikling Gabay

## Pagpapatakbo sa Windows
1. I-install ang Node.js LTS mula sa https://nodejs.org/.
2. I-extract ang ZIP file.
3. I-double-click ang `START-JOANS-STORE.bat`.
4. Hintaying matapos ang `npm install` sa unang run.
5. Buksan ang local address na ipapakita sa terminal (karaniwang `http://localhost:5173`).

## Demo accounts
- Admin: `admin` / `admin123`
- Cashier 1: `cashier1` / `cashier123`
- Cashier 2: `cashier2` / `cashier123`

Demo lamang ang mga account na ito. Nasa browser lang ang data at hindi ito dapat gamitin sa totoong benta o customer records.

## Mga paalala
- Ang inventory at sales ay lokal na naka-save sa browser gamit ang IndexedDB.
- Hindi pa aktibo ang cloud synchronization sa maraming device.
- Para sa camera barcode scanning, payagan ang camera access at gumamit ng `localhost` o HTTPS.
- Basahin ang `README.md` at `PROJECT-STATUS.md` bago gamitin sa totoong tindahan.
