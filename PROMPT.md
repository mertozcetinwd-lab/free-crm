# The prompt (paste into Claude Code, Cursor, Codex or any coding agent)

This rebuilds the CRM from scratch. Open your coding agent in an empty folder and paste everything
below the line. It is kept under 10,000 characters so it fits in a YouTube comment. The finished code
is on GitHub if you would rather clone it.

---

Build me a self-hosted CRM that runs free on Cloudflare: one Worker (API + static assets) and one D1
database. No framework and no build step: the Worker is plain ES modules in src/, the app is plain
ES modules in public/js/, CSS in public/css/app.css. Serve public/ as Worker static assets with
`run_worker_first = ["/api/*"]` and `not_found_handling = "single-page-application"`.

DATA (schema.sql, safe to re-run). Tables: companies, people, deals, tasks, notes, activity, stages,
fields, views, settings, login_failures. Money is integer cents; dates YYYY-MM-DD; timestamps ISO
UTC. People have name, email, phone, title, company_id, city, linkedin, source, tags. Companies have
name, domain, industry, employees, phone, city, tags. Deals have name, value_cents, stage,
stage_changed_at, company_id, person_id, close_date, source, lost_reason. Tasks and notes attach to
any record via (record_type, record_id); tasks have title, due_date, done_at. Every record table has
extra (JSON for custom fields), created_at, updated_at, deleted_at (soft delete; purge after 30 days).
Seed default stages Lead, Qualified, Meeting, Proposal (open), Won (won), Lost (lost) with colours,
default views (People table, Companies table, Deals board + Deals table) and settings (theme, accent,
currency, date_format, record_open, lost_reasons).

ONE SCHEMA FILE: public/js/schema.js defines every object's typed fields (text, email, phone, url,
domain, number, currency, date, timestamp, select, checkbox, tags, relation, stage) and a
cleanValue(field, value) validator. The Worker imports the same file, so browser and server
validate identically. Custom fields from the fields table are appended at runtime.

API (all JSON, all behind auth): GET /api/bootstrap (stages, fields, views, settings); GET/POST
/api/:object; GET/PATCH/DELETE /api/:object/:id; POST /api/:object/:id/restore; POST
/api/:object/bulk {ids, patch|action}; GET /api/activity?type=&id=; views, stages (PUT the whole
list; refuse to remove a stage that has deals unless the request says where they move, answer 409
with the counts), fields, settings (whitelist every key and value); POST /api/import/:object (raw
CSV); GET /api/export/:object.csv; DELETE /api/data {confirm:"DELETE"}. One generic engine handles
every object. Every write logs to activity: created, updated {field, from, to}, stage {from, to},
note, task, task_done, deleted, restored. A stage change stamps stage_changed_at. The deals list
includes open_tasks and next_due per deal.

AUTH: one password in the Worker secret CRM_PASSWORD. Login compares in constant time and sets an
HttpOnly, SameSite=Strict, Secure cookie "<expiry>.<HMAC-SHA256(password, expiry)>" valid 30 days.
10 wrong passwords per IP in 15 minutes returns 429. If the secret is missing, answer 500 with the
exact `wrangler secret put` command.

CSV: a real parser (quotes, doubled quotes, newlines in fields, BOM, CRLF). Map HubSpot, Pipedrive
and Google Contacts headers (First Name + Last Name, Email Address, Company Name, Deal Stage,
Amount "$2,500.50", Notes). Match companies by name case-insensitively or create each once. A
Notes column becomes a note. Skip bad rows and report the first five with row numbers. Cap 5,000
rows, D1 batches of 50. Exports show names instead of ids and prefix cells starting = + - @ with '.

APP: load everything into memory at start (a small-team CRM is thousands of rows), filter and sort
in the browser, write optimistically, roll back with an error toast on failure. Build every element
with a tiny h() helper and never innerHTML user data. Regions: collapsible sidebar (Search Ctrl K,
Home, Tasks with due badge, Notes, People / Companies / Deals with counts, Settings, Log out), 48px
top bar, toolbar, content, and a 540px record side panel.
- Index pages: saved-view picker (create, rename, duplicate, delete), sort chip, filter chips as
  [field | operator | value | x] with operators per type (contains, is, >, <, before, after, is
  overdue, is empty...), search, view settings (columns or card fields). Sort and filters are drafts
  with "Discard" and "Save view"; column layout saves at once.
- Table: sticky checkbox and name columns, 36px rows, type icon per header, header menu (sort, filter,
  move, hide), drag to resize, click a cell to edit it in place, footer calculations per column,
  bulk bar (edit a field, delete), "+ New" row, ↑ ↓ Enter X on the keyboard.
- Board for deals: a column per stage with count and compact total; cards show name, chosen fields,
  value, days in stage, next task date, and a red "No next step" flag on open deals with no open task.
  Pointer drag with a lifted card and placeholder, plus keyboard drag (Space, ← →, Space, Esc).
  Dropping on a Lost stage asks for a lost reason. Every move has Undo.
- Record: header with ↑ ↓ "3 of 40", expand to full page, menu (copy link, delete). Editable name,
  subtitle, and for deals a chevron stage bar showing days per stage (click to move), Mark won / Mark
  lost, or a closed banner with Reopen. Tabs: Details (every field, click to edit; related people
  and deals), Activity (timeline sentences like "Stage: Lead → Proposal"), Notes, Tasks with counts.
  A company's timeline includes its people's and deals' events.
- Home: greeting, 4 KPIs (open pipeline, won this month, due today, new people), pipeline by stage,
  tasks due, deals with no next step, recent activity.
- Tasks page grouped Overdue / Today / Next 7 days / Later / No date; a composer where Enter adds a
  task and "@" links a record. Notes page: cards grouped by date and an editor with a record link.
- Ctrl K command menu: actions for the open record, create anything, record search ranked prefix >
  word start > substring > initials, go-to with "G then letter" shortcuts, theme switch.
- Create dialog: main fields, validation under each field, "Create more" toggle, Ctrl Enter.
- Settings (the sidebar becomes a settings nav): General (name, open records in panel or page),
  Appearance (light / dark / system tiles, 8 accent swatches), Pipeline (drag to reorder, colour,
  rename, open/won/lost, lost reasons), Fields (custom fields incl. select options), Formats
  (currency, date format), Import & export, Danger zone (type DELETE), Keyboard shortcuts.

DESIGN: Inter; four sizes only: 12, 13 (body), 20 (titles), 26 (big numbers); weight carries
hierarchy. Tokens on :root with a full dark theme (page #0f1012, sidebar a step darker, borders
white 7%). Secondary text is the ink colour at 62% and 42% opacity, not extra greys. 1px borders
at 7 to 14%. One accent (default mono: black on light, white on dark). 4px spacing grid; radius 6 /
8 / 12. Controls 28px. Pills are translucent colour fills with text of the same hue. Pop-overs
enter with opacity plus scale(0.97) in 150ms; panels slide 12px in 300ms; nothing bounces; honour
prefers-reduced-motion. Skeletons, never blank spinners. Empty states: a line icon on a raised tile,
one sentence, one button. Works at 375px wide with no horizontal page scroll. Add a public/_headers
with a strict Content-Security-Policy.

TESTS: node --test with node:sqlite as a fake D1 (with batch and RETURNING). Cover the auth lock,
lockout, sessions, CRUD + soft delete + restore, validation, stage history and the next-step flag,
bulk, custom fields, views, stage moves, settings whitelist, CSV import and export, and the pure
filter / sort / calculation / timeline functions. Break the session check once on purpose, confirm
a test fails, then restore it.

Also write wrangler.toml, package.json, a README with the deploy commands (npx wrangler login; d1
create free-crm; paste the id; d1 execute --remote --file schema.sql; secret put CRM_PASSWORD;
deploy), and a seed.sql of fictional demo data. Run the tests and click through every page in
light and dark before telling me it works.
