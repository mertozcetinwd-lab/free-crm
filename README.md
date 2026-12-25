# Free CRM

A CRM you own, running on Cloudflare's free tier. **$0 a month.** Designed after studying how Attio,
folk, Twenty and Pipedrive lay things out, then built from scratch with no framework and no build step.

- **People, companies and deals**, linked to each other. Every field edits in place.
- **Pipeline board**: drag deals between stages (mouse, touch or keyboard). Each column shows its
  total, each card shows how many days it has sat in its stage, and open deals with no task get a
  red **No next step** flag.
- **Tables** with a sticky name column, resizable columns, sort, filter chips, search, footer
  calculations (sum, average, count...) and bulk edit or delete.
- **Saved views** per object: table or board, with their own filters, sort and columns.
- **Record panel**: opens beside the list (or as a full page). Deals get a stage bar with the days
  spent in each stage and Won / Lost buttons (Lost asks why). ↑ ↓ walk through the list.
- **Timeline** of every change, **notes** and **tasks** on every record. Type `@` in a task to link it.
- **Home**: open pipeline, won this month, what is due today, deals with no next step, recent activity.
- **Command menu** (Ctrl K) and keyboard shortcuts for everything (press `?`).
- **Custom fields** (text, number, currency, date, select, checkbox, link, email, phone), editable
  **pipeline stages** and **lost reasons**, light / dark / system theme and 8 accent colours.
- **CSV import** that understands HubSpot, Pipedrive and Google Contacts exports (companies are
  matched or created), and **CSV export** that is safe to open in Excel.
- **Undo** on moves and deletes. Deleted records can be restored for 30 days.
- Password login with a lockout after 10 wrong tries.

Left out on purpose: email sync, sequences, AI enrichment, call recording, user roles. Each of those
is the part you pay a subscription for; this is the part you open every day.

## What it costs

Cloudflare's free plan covers it: one Worker and one D1 database. See Cloudflare's current limits
at developers.cloudflare.com/workers/platform/pricing and developers.cloudflare.com/d1/platform/pricing.
A one-person or small-team CRM with a few thousand records sits far inside them.

## Deploy it (about 10 minutes)

You need [Node.js](https://nodejs.org) 20+ and a free [Cloudflare](https://dash.cloudflare.com/sign-up) account.

```bash
npm install
npx wrangler login
npx wrangler d1 create free-crm
```

Copy the `database_id` it prints into `wrangler.toml` (replace `PASTE_YOUR_DATABASE_ID_HERE`), then:

```bash
npx wrangler d1 execute free-crm --remote --file schema.sql
npx wrangler secret put CRM_PASSWORD
npx wrangler deploy
```

`secret put` asks for the password; it is stored encrypted on Cloudflare, never in the code.
`deploy` prints your CRM's address (`https://free-crm.<you>.workers.dev`). Open it and sign in.

Want sample data to click around with first? `npx wrangler d1 execute free-crm --remote --file seed.sql`
loads a handful of fictional companies, people and deals. Settings > Import & export > Delete
everything clears them when you are ready for real data.

## Run it on your computer first (optional)

```bash
npx wrangler d1 execute free-crm --local --file schema.sql
npx wrangler d1 execute free-crm --local --file seed.sql
echo CRM_PASSWORD=pick-a-password > .dev.vars
npx wrangler dev
```

Then open http://127.0.0.1:8787.

## Bring your contacts

Import from any object's `⋯` menu or Settings > Import & export. Headers like `Name` or
`First Name` + `Last Name`, `Email Address`, `Company Name`, `Job Title`, `Deal Stage`, `Amount`
and `Notes` are recognised. A `Notes` column becomes a note on the record. Bad rows are skipped and
listed with their row number.

## Keyboard

| Keys | Does |
|---|---|
| Ctrl K | Command menu: search anything, create anything, go anywhere |
| C / D / T / N | New record on this page / deal / task / note |
| G then H, P, C, D, T, N, S | Go to Home, People, Companies, Deals, Tasks, Notes, Settings |
| / | Search the current list |
| ↑ ↓, Enter, X | Move through rows, open one, select it |
| Space, ← →, Space | Pick up a board card, move it, drop it |
| Esc | Close |

## How it is built

```
src/            the Worker (API): auth.js, records.js (one engine for every object), meta.js, csv.js
public/         the app: index.html, css/app.css (the design system), js/ (plain ES modules)
public/js/schema.js   the data model, shared by the app and the Worker so validation lives in one place
public/js/logic.js    filters, sorting, calculations, formatting, the stage timeline (pure functions)
schema.sql      the database; seed.sql the demo data
test/           node --test with node:sqlite standing in for D1
```

There is no build step: `wrangler deploy` uploads the files as they are. Custom fields live in a JSON
column, so adding one never needs a database migration.

## Tests

```bash
npm test
```

27 tests: the login lock and lockout, sessions, every object's create / update / delete / restore,
validation, stage history and the next-step flag, bulk actions, custom fields, views, pipeline
changes that move deals, settings, CSV import mapping and formula-safe export, and the pure view
logic (filters, sorting, calculations, the stage timeline, search ranking).

MIT licensed. Built by Mert Ozcetin with AI coding tools.
