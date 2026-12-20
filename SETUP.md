# FruitDex — Version 1 MVP

A mobile-friendly Blox Fruits community value catalogue. This first version includes category filters, search, Supabase email/password accounts, and one increase/decrease vote per signed-in user per item.

## Files
- `index.html` — page structure and auth dialog
- `styles.css` — responsive futuristic theme
- `app.js` — catalogue, authentication and voting logic
- `schema.sql` — Supabase tables, row-level security and vote-count function

## 1. Create the free database
1. Create a Supabase account and a new project.
2. Open **SQL Editor** in the Supabase dashboard.
3. Paste all of `schema.sql` and run it.
4. Open **Project Settings → API** (or **Data API / API Keys**, depending on dashboard layout).
5. Copy the Project URL and the public `anon` / publishable key. Never put a `service_role` or secret key in website code.

## 2. Connect the website
This copy is pre-configured with the FruitDex Supabase Project URL and publishable key supplied by the project owner. The URL must be the project root (`https://<project-ref>.supabase.co`), not the REST endpoint ending in `/rest/v1/`. The publishable key is intended for browser use; never put a secret/service-role key in website code.

If you ever rotate the publishable key, update the `SUPABASE_ANON_KEY` constant near the top of `app.js`.

## 3. Test locally
Open `index.html` in a browser. For best results, use a local static server or deploy to Cloudflare Pages. Without Supabase configured, the page runs in demo preview mode and votes are intentionally disabled.

In Supabase **Authentication → URL Configuration**, add your deployed website URL to the allowed Site URL / Redirect URLs. For local testing, add your local development URL if using a local server. Email confirmation may be enabled; if so, new users must confirm their email before logging in.

## 4. Publish free with Cloudflare Pages
1. Put the four project files in a GitHub repository.
2. In Cloudflare Dashboard, open **Workers & Pages → Create → Pages → Connect to Git**.
3. Select the repository. Choose no build command and use `/` as the output directory (the repository root).
4. Deploy. Add the resulting `*.pages.dev` address to Supabase Auth URL Configuration.

A static-site host can serve the files for free. Supabase free-tier limits and policies can change; check the dashboard before relying on it for a public launch.

## Important security and product notes
- Only the public Supabase anon/publishable key belongs in frontend code. Never expose a service-role key.
- RLS restricts vote inserts to the signed-in user's own account, and a unique database constraint prevents a second vote on the same item.
- Vote totals are returned through a database function so individual voters are not publicly listed.
- Item values are independent of poll results. Polls show community predictions; they do not automatically alter official values.
- Initial item values are illustrative placeholders, not verified market data. Replace them before presenting the site as a live value source.
- The first MVP does not yet include password reset, social login, admin roles, value history charts, or trade calculator. These are planned next steps.
