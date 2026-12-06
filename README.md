# Keller Jaipur Guest Hub (17–20 Aug 2026)

- `index.html`  Guest landing page: itinerary, Jaipur guide, Keller section, hotel check-in, activity sign-up, feedback.
- `admin.html`  Organiser dashboard (private login): live counts, charts, search, CSV export.
- `supabase/schema.sql`  Database tables and security rules.

Stack: GitHub (code) → Vercel (hosting) → Supabase (database + organiser login).

## 1. Supabase
1. Create a project at supabase.com.
2. SQL Editor → paste `supabase/schema.sql` → Run.
3. Authentication → Users → **Add user** (your organiser email + password, tick "Auto confirm").
4. Authentication → Providers/Settings → switch **off** "Allow new users to sign up".
5. SQL Editor → run: `insert into public.admins (email) values ('your-organiser-email');`
6. Project Settings → API → copy the **Project URL** and the **anon public** key.
7. Paste both into the top of the `<script>` in **both** `index.html` and `admin.html`.
   Never use the `service_role` key anywhere in these files.

## 2. GitHub
Create a repository and upload `index.html`, `admin.html`, `README.md` and the `supabase` folder.
`index.html` must be at the top level of the repository.

## 3. Vercel
Add New → Project → import the repo → Framework "Other" → leave build command and output directory empty → Deploy.
Guests use `https://your-project.vercel.app`. Organisers use `https://your-project.vercel.app/admin.html`.

## 4. Test
Submit a check-in, an activity sign-up and a feedback entry. Sign in to `/admin.html` and confirm they appear.
Delete test rows in Supabase → Table Editor before the event.

## 5. QR code
Create a QR code for the Vercel link and put it on welcome cards and the hotel desk.

## Security notes
- Guests can only add rows. They cannot read other guests' data.
- Only users who are signed in and listed in `admins` can read or delete data.
- No passport or ID numbers are collected, only the ID type the guest will carry.
- Keep `admin.html` unlinked from the guest page. Its protection is the login and database rules, not the hidden URL.
