# DIGIMART

DIGIMART is a Supabase-connected digital-products marketplace frontend.

## Connected functionality
- Supabase email/password registration and sign-in
- Public product catalog loaded from the Supabase database
- Product search and category filters
- Seller dashboard with the signed-in seller's own listings
- Product publishing to Supabase Postgres
- Row-level security policies for product and profile records

## Supabase setup
1. Open the Supabase project configured in `index.html`.
2. Open **SQL Editor**.
3. Run the complete script in `supabase/schema.sql`.
4. In **Authentication → URL Configuration**, set the Site URL to your GitHub Pages address:
   `https://jamesbishopemmanuel299-source.github.io/DIGIMART/`
5. Enable email/password authentication. Configure email confirmation according to your preference.
6. Enable GitHub Pages with **GitHub Actions** as the deployment source if it is not already enabled.

The website uses the Supabase publishable key in the browser. This key is designed for public clients; database access is protected by the row-level security policies in the SQL setup. Never put a Supabase secret/service-role key in frontend code.

## Not yet enabled
Real payment checkout, payment-provider webhooks, refunds, seller payouts, protected digital-file uploads/downloads, order records, and admin moderation are not implemented. The website intentionally does not show fake purchases, demo balances, sample products, or simulated transactions. Do not accept payments until payment processing and secure file delivery have been implemented and tested.

## Deploy
Pushes to `main` trigger the GitHub Pages workflow. The public site URL is:
`https://jamesbishopemmanuel299-source.github.io/DIGIMART/`
