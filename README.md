# SKINOVA Starter (free-tier MVP)

This is a starter web app, not an official MLBB product and not a live payment processor.

## 1. Create the Supabase project
1. Open https://supabase.com/dashboard on your phone and create a free project.
2. Open SQL Editor -> New query.
3. Paste all of `supabase/schema.sql` and run it.
4. Open Project Settings -> API. Copy the Project URL and the `anon` / publishable public key.

## 2. Configure the website
1. Open `index.html`.
2. Find `PASTE_SUPABASE_PROJECT_URL` and `PASTE_SUPABASE_ANON_PUBLIC_KEY`.
3. Replace them with the Project URL and anon/publishable key. Never put the `service_role` secret in browser code.
4. Save and commit.

## 3. Publish with Cloudflare Pages
1. Push this folder to a GitHub repository.
2. In Cloudflare Dashboard -> Workers & Pages -> Create -> Pages -> Connect to Git.
3. Choose the repository. Framework preset: None. Build command: leave blank. Build output directory: `/` (or `.` if Cloudflare requests it).
4. Deploy. Add a custom domain later if desired.

## 4. Make your account admin
1. Open the deployed site and sign up with your email.
2. In Supabase -> SQL Editor, run:
   `update public.profiles set role='admin' where email='YOUR_EMAIL';`
   Replace YOUR_EMAIL with the exact email used at signup.
3. Refresh the website. Admin Dashboard should appear.

## Important safety and launch notes
- Do not collect MLBB passwords, OTPs, recovery codes, or ask users to hand over accounts.
- Do not advertise a skin as transferable unless the current official game feature explicitly supports that exact item and transfer.
- This starter does not charge money or process KBZPay/WavePay. Add payment only after verifying a lawful, authorized top-up supplier and clear refund process.
- Use only artwork you own, have permission to use, or that the game publisher explicitly permits. The brand is independent and is not affiliated with MOONTON.
- Supabase free-tier limits and Cloudflare plan limits can change. Free does not mean unlimited.
