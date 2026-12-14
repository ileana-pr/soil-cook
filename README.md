# Soil Cook

A planner for mixing organic living soil. You tell it your pots, and it works out how many whole bags to buy, what the batch costs, and how much premix to add, with as little left over as possible.

## What it does

- **Plan & shop:** enter pot size and count, aeration rock and mix settings. It picks the smallest number of coco blocks that fills your pots, compares 1–12 blocks side by side, and builds a shopping list with bags, leftover and cost. You can copy the list.
- **Mix:** the base recipe (aeration, moisture, compost, castings, biochar) and the premix amounts for the batch, with mixing and cooking steps.
- **Prices:** every ingredient's bag size, volume and price. Every other section reads from here.
- **Premix cost:** cups and pounds per batch, cost per batch and per gallon, and how many batches each bag lasts.
- **Local stores:** a call sheet for Fredericksburg-area stores (log calls and notes) plus a price comparison that finds the cheapest store per ingredient and checks it against online prices.
- **Guide:** other ingredients, combinations to A/B test with a results log, and notes.

Run it with the local server and your edits, plus the store list, live in a database file on this computer (`db/soil.sqlite`). Open the file by itself and edits stay in the browser instead. Nothing syncs between devices.

### Tester accounts (Supabase)

Testers can sign in with their email and get a one-time code. Their numbers and notes then save to their own account in Supabase and follow them to any device. When someone signs in for the first time, the notes already on that device move into their account. Signing out takes the page back to saving on the device. Each tester sees only their own data, enforced by row level security in Supabase.

Setup, once:

1. In the Supabase dashboard, open **SQL Editor**, paste `supabase/schema.sql` and run it.
2. In **Project Settings → API**, copy the project URL and the publishable (anon) key into `SUPABASE_URL` and `SUPABASE_KEY` near the end of `index.html`. That key is meant to be public. Never put the secret or service_role key in the page.
3. In **Authentication → URL Configuration**, set the Site URL to the Vercel address. Add `http://127.0.0.1:8000` to the Redirect URLs so email links also work locally.
4. In **Authentication → Emails → Magic Link**, add `{{ .Token }}` to the template so the email includes the code as well as the link. The code works even when the link opens in a different browser.
5. Optional, for invite-only testing: turn off **Allow new users to sign up** under **Authentication → Sign In / Providers**, then invite each tester from **Authentication → Users**.

Supabase's built-in email sender only sends a few emails an hour. If you have more than a handful of testers, connect your own SMTP service under **Authentication → Emails**.

With `SUPABASE_URL` empty, accounts are switched off and the page works as before.

Specs for the app live in `docs/`. That folder is private: the server will not show it, and it is left out of git and of the Vercel site.

## Run it

From this folder:

```sh
python3 server.py
```

Then open http://127.0.0.1:8000 . The server only listens on this computer. The first run creates `db/soil.sqlite` and fills the supplier list from `db/seed-suppliers.json`.

The page is still a single file with no build step. Opening `index.html` directly, or `python3 -m http.server 8000`, skips the database and saves in the browser.

## Deploy

Hosted on Vercel as a static site, with no build step. The public site does not include `docs/` or the database. Saving there stays in the browser.

```sh
vercel          # first run: links the folder to a Vercel project and makes a preview
vercel --prod   # deploys to production
```

To deploy automatically on every push, connect the GitHub repo to the Vercel project (`vercel git connect`, or Project → Settings → Git in the Vercel dashboard).

Prices were checked Oct 23–24, 2026, before shipping and tax.
