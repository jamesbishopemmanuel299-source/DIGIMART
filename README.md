# DIGIMART

A responsive digital-products marketplace starter for creators and buyers.

## Current build
- Responsive marketplace storefront and product search/category filters
- Seller listing form with 10%, 15%, and 20% platform commission options
- Seller dashboard preview and commission breakdown
- Sample catalog and browser-local demo listings

## Important status
This first commit is a frontend preview. Listings are stored in the current browser only. Authentication, database persistence, protected file storage, real checkout, payment verification, refunds, and seller payouts are not connected. Do not accept real payments or promise digital delivery until those services are implemented and tested.

## Recommended production stack
- Supabase Auth, Postgres and Storage with row-level security
- Server-side payment initialization and verified webhooks
- Flutterwave marketplace split payments/subaccounts, subject to account eligibility and current provider terms
- Private, expiring download links after confirmed payment
- Admin review, seller verification, dispute/refund workflow and immutable transaction ledger

Set the platform commission in the allowed 10–20% range and disclose it to sellers before publication. Payment-provider charges and taxes should be accounted for separately.

## Run
Open `index.html` in a browser, or deploy the repository to a static host for the preview. Production features require a secure backend.
