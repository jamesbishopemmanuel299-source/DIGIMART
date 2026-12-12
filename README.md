# DIGIMART

A responsive digital-products marketplace starter for creators and buyers.

## Current build
- Responsive marketplace storefront and product search/category filters
- Seller listing form with 10%, 15%, and 20% platform commission options
- Seller dashboard preview and commission breakdown
- Sample catalog and browser-local demo listings

## Independent hosting with GitHub Pages
The repository includes a GitHub Actions workflow at `.github/workflows/deploy-pages.yml`.

1. Open the repository Settings.
2. Open Pages under the Code and automation section.
3. Under Build and deployment, set Source to **GitHub Actions**.
4. Open the Actions tab and check the **Deploy DIGIMART to GitHub Pages** workflow.
5. Once the workflow succeeds, the site will be available at:
   https://jamesbishopemmanuel299-source.github.io/DIGIMART/

Every push to `main` triggers a new deployment. GitHub Pages serves this static site independently of AppDeploy; AppDeploy's platform branding is not part of the repository files.

## Important status
This is a frontend preview. Listings are stored in the current browser only. Authentication, database persistence, protected file storage, real checkout, payment verification, refunds, and seller payouts are not connected. Do not accept real payments or promise digital delivery until those services are implemented and tested.

## Recommended production stack
- Supabase Auth, Postgres and Storage with row-level security
- Server-side payment initialization and verified webhooks
- Flutterwave marketplace split payments/subaccounts, subject to account eligibility and current provider terms
- Private, expiring download links after confirmed payment
- Admin review, seller verification, dispute/refund workflow and immutable transaction ledger

Set the platform commission in the allowed 10–20% range and disclose it to sellers before publication. Payment-provider charges and taxes should be accounted for separately.

## Run locally
Open `index.html` in a browser. Production features require a secure backend.
