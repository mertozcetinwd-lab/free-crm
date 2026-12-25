-- Free CRM v2 schema (Cloudflare D1 / SQLite). Safe to run more than once.
-- Apply locally:  npx wrangler d1 execute free-crm --local  --file schema.sql
-- Apply live:     npx wrangler d1 execute free-crm --remote --file schema.sql
--
-- Design notes
-- * Money is integer cents. Dates are 'YYYY-MM-DD'; timestamps are ISO-8601 UTC strings.
-- * Custom fields added in Settings live in each row's `extra` JSON, so adding a field never needs
--   a migration.
-- * Deletes are soft (deleted_at) so the toast can offer Undo; rows deleted more than 30 days ago
--   are purged the next time something is deleted.

CREATE TABLE IF NOT EXISTS companies (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL,
  domain      TEXT,
  industry    TEXT,
  employees   REAL,
  phone       TEXT,
  city        TEXT,
  tags        TEXT,
  extra       TEXT NOT NULL DEFAULT '{}',
  created_at  TEXT NOT NULL,
  updated_at  TEXT NOT NULL,
  deleted_at  TEXT
);

CREATE TABLE IF NOT EXISTS people (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL,
  email       TEXT,
  phone       TEXT,
  title       TEXT,
  company_id  INTEGER REFERENCES companies(id) ON DELETE SET NULL,
  city        TEXT,
  linkedin    TEXT,
  source      TEXT,
  tags        TEXT,
  extra       TEXT NOT NULL DEFAULT '{}',
  created_at  TEXT NOT NULL,
  updated_at  TEXT NOT NULL,
  deleted_at  TEXT
);
CREATE INDEX IF NOT EXISTS idx_people_company ON people(company_id);

CREATE TABLE IF NOT EXISTS deals (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  name              TEXT NOT NULL,
  value_cents       INTEGER NOT NULL DEFAULT 0,
  stage             TEXT NOT NULL,
  stage_changed_at  TEXT NOT NULL,           -- drives "days in stage" on the board
  company_id        INTEGER REFERENCES companies(id) ON DELETE SET NULL,
  person_id         INTEGER REFERENCES people(id) ON DELETE SET NULL,
  close_date        TEXT,
  source            TEXT,
  lost_reason       TEXT,
  extra             TEXT NOT NULL DEFAULT '{}',
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT
);
CREATE INDEX IF NOT EXISTS idx_deals_stage ON deals(stage);
CREATE INDEX IF NOT EXISTS idx_deals_company ON deals(company_id);

-- Tasks and notes attach to any record through (record_type, record_id).
CREATE TABLE IF NOT EXISTS tasks (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  title        TEXT NOT NULL,
  due_date     TEXT,
  done_at      TEXT,
  record_type  TEXT,
  record_id    INTEGER,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT
);
CREATE INDEX IF NOT EXISTS idx_tasks_record ON tasks(record_type, record_id);
CREATE INDEX IF NOT EXISTS idx_tasks_due ON tasks(due_date);

CREATE TABLE IF NOT EXISTS notes (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  title        TEXT,
  body         TEXT,
  record_type  TEXT,
  record_id    INTEGER,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT
);
CREATE INDEX IF NOT EXISTS idx_notes_record ON notes(record_type, record_id);

-- Every change, as data. The record timeline and the home feed render these as sentences.
CREATE TABLE IF NOT EXISTS activity (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  record_type  TEXT NOT NULL,
  record_id    INTEGER NOT NULL,
  kind         TEXT NOT NULL,     -- created, updated, stage, deleted, restored, note, task, task_done
  label        TEXT,              -- the record's name at the time, so the feed survives deletes
  data         TEXT NOT NULL DEFAULT '{}',
  created_at   TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_activity_record ON activity(record_type, record_id, created_at);
CREATE INDEX IF NOT EXISTS idx_activity_time ON activity(created_at);

CREATE TABLE IF NOT EXISTS stages (
  key       TEXT PRIMARY KEY,
  name      TEXT NOT NULL,
  color     TEXT NOT NULL DEFAULT 'gray',
  kind      TEXT NOT NULL DEFAULT 'open' CHECK (kind IN ('open', 'won', 'lost')),
  position  INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS fields (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  object    TEXT NOT NULL,
  key       TEXT NOT NULL,
  label     TEXT NOT NULL,
  type      TEXT NOT NULL,
  options   TEXT NOT NULL DEFAULT '[]',
  position  INTEGER NOT NULL DEFAULT 0,
  UNIQUE (object, key)
);

CREATE TABLE IF NOT EXISTS views (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  object    TEXT NOT NULL,
  name      TEXT NOT NULL,
  type      TEXT NOT NULL DEFAULT 'table' CHECK (type IN ('table', 'board')),
  config    TEXT NOT NULL DEFAULT '{}',
  position  INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS settings (
  key    TEXT PRIMARY KEY,
  value  TEXT NOT NULL
);

-- Wrong-password attempts per IP, so the one password cannot be guessed at speed.
CREATE TABLE IF NOT EXISTS login_failures (
  ip  TEXT NOT NULL,
  at  TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_login_failures ON login_failures(ip, at);

-- Defaults. INSERT OR IGNORE / WHERE NOT EXISTS keep a re-run from duplicating them.
INSERT OR IGNORE INTO stages (key, name, color, kind, position) VALUES
  ('lead', 'Lead', 'gray', 'open', 0),
  ('qualified', 'Qualified', 'blue', 'open', 1),
  ('meeting', 'Meeting', 'violet', 'open', 2),
  ('proposal', 'Proposal', 'amber', 'open', 3),
  ('won', 'Won', 'green', 'won', 4),
  ('lost', 'Lost', 'red', 'lost', 5);

INSERT OR IGNORE INTO settings (key, value) VALUES
  ('theme', '"system"'),
  ('accent', '"mono"'),
  ('currency', '"USD"'),
  ('date_format', '"mdy"'),
  ('week_start', '"sunday"'),
  ('record_open', '"panel"'),
  ('lost_reasons', '["Price","Timing","Chose a competitor","No response"]');

INSERT INTO views (object, name, type, config, position)
  SELECT 'people', 'All people', 'table', '{"columns":["name","company_id","title","email","phone","tags"]}', 0
  WHERE NOT EXISTS (SELECT 1 FROM views WHERE object = 'people');
INSERT INTO views (object, name, type, config, position)
  SELECT 'companies', 'All companies', 'table', '{"columns":["name","domain","industry","employees","city","tags"]}', 0
  WHERE NOT EXISTS (SELECT 1 FROM views WHERE object = 'companies');
INSERT INTO views (object, name, type, config, position)
  SELECT 'deals', 'Pipeline', 'board', '{"cardFields":["company_id","value_cents","close_date"]}', 0
  WHERE NOT EXISTS (SELECT 1 FROM views WHERE object = 'deals');
INSERT INTO views (object, name, type, config, position)
  SELECT 'deals', 'All deals', 'table', '{"columns":["name","stage","value_cents","company_id","person_id","close_date"],"calcs":{"value_cents":"sum"}}', 1
  WHERE (SELECT count(*) FROM views WHERE object = 'deals') = 1;
