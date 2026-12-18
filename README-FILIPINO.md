# Joan's Store — Maikling Gabay

## Pagpapatakbo sa Windows
1. I-install ang Node.js LTS mula sa https://nodejs.org/.
2. I-extract ang ZIP file.
3. I-double-click ang `START-JOANS-STORE.bat`.
4. Hintaying matapos ang `npm install` sa unang run.
5. Buksan ang local address na ipapakita sa terminal (karaniwang `http://localhost:5173`).

## Mga account
- Ang lahat ng account ay kailangang i-provision sa Supabase Authentication.
- Ang matching profile ng bawat account ay kailangang ilagay sa Supabase `profiles` table.
- Walang lokal na demo account ang app. Gamitin ang email at password na naka-set up sa Supabase.

## Mga paalala
- Ang inventory at sales ay lokal na naka-save sa browser gamit ang IndexedDB.
- Hindi pa aktibo ang cloud synchronization sa maraming device.
- Para sa camera barcode scanning, payagan ang camera access at gumamit ng `localhost` o HTTPS.
- Basahin ang `README.md` at `PROJECT-STATUS.md` bago gamitin sa totoong tindahan.
