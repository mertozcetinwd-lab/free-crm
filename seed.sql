-- Demo data: fictional businesses and people (every domain ends in .example). For trying the app
-- and recording videos. Load it into a fresh database AFTER schema.sql:
--   npx wrangler d1 execute free-crm --local --file seed.sql
-- Timestamps are relative to "now", so the demo always looks current.

INSERT INTO companies (id, name, domain, industry, employees, phone, city, tags, extra, created_at, updated_at) VALUES
 (1, 'Palm Coast Roofing', 'palmcoastroofing.example', 'Roofing', 18, '(386) 555-0142', 'Palm Coast', 'residential, storm', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-40 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 days')),
 (2, 'Gator HVAC Services', 'gatorhvac.example', 'HVAC', 32, '(352) 555-0199', 'Gainesville', 'commercial', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-35 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 (3, 'Bayview Pest Control', 'bayviewpest.example', 'Pest control', 9, '(727) 555-0117', 'Clearwater', 'residential', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-30 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 (4, 'Keystone Electric', 'keystoneelectric.example', 'Electrical', 24, '(904) 555-0171', 'Jacksonville', 'commercial, referral', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-28 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 (5, 'Coastal Pool Care', 'coastalpools.example', 'Pools', 6, '(941) 555-0108', 'Sarasota', 'residential', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-21 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-8 days')),
 (6, 'Sunshine Plumbing Co', 'sunshineplumbing.example', 'Plumbing', 14, '(407) 555-0163', 'Orlando', 'residential, emergency', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-18 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 (7, 'Everglade Landscaping', 'evergladelandscape.example', 'Landscaping', 11, '(239) 555-0126', 'Naples', 'commercial', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-12 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days')),
 (8, 'Harbor Garage Doors', 'harbordoors.example', 'Garage doors', 5, '(850) 555-0154', 'Pensacola', 'residential', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'));

INSERT INTO people (id, name, email, phone, title, company_id, city, source, tags, extra, created_at, updated_at) VALUES
 (1, 'Ana Ruiz', 'ana@palmcoastroofing.example', '(386) 555-0143', 'Owner', 1, 'Palm Coast', 'Referral', 'decision maker', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-40 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 days')),
 (2, 'Marcus Bell', 'marcus@gatorhvac.example', '(352) 555-0188', 'Operations Manager', 2, 'Gainesville', 'Cold call', 'champion', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-35 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 (3, 'Priya Nair', 'priya@gatorhvac.example', '(352) 555-0190', 'Owner', 2, 'Gainesville', 'Cold call', 'decision maker', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-34 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days')),
 (4, 'Tom Alvarez', 'tom@bayviewpest.example', '(727) 555-0119', 'Owner', 3, 'Clearwater', 'Website', 'decision maker', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-30 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 (5, 'Janelle Brooks', 'janelle@keystoneelectric.example', '(904) 555-0177', 'Office Manager', 4, 'Jacksonville', 'Referral', 'gatekeeper', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-28 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 (6, 'Dev Patel', 'dev@keystoneelectric.example', '(904) 555-0172', 'Owner', 4, 'Jacksonville', 'Referral', 'decision maker', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-27 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 (7, 'Carla Mendes', 'carla@coastalpools.example', '(941) 555-0109', 'Owner', 5, 'Sarasota', 'Instagram', 'decision maker', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-21 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-8 days')),
 (8, 'Ben Okafor', 'ben@sunshineplumbing.example', '(407) 555-0160', 'General Manager', 6, 'Orlando', 'Website', 'champion', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-18 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 (9, 'Lucia Romero', 'lucia@evergladelandscape.example', '(239) 555-0127', 'Owner', 7, 'Naples', 'Referral', 'decision maker', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-12 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days')),
 (10, 'Sam Whitaker', 'sam@harbordoors.example', '(850) 555-0155', 'Owner', 8, 'Pensacola', 'Cold call', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 (11, 'Grace Kim', 'grace.kim@freelance.example', '(305) 555-0133', 'Marketing consultant', NULL, 'Miami', 'Event', 'partner', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'));

INSERT INTO deals (id, name, value_cents, stage, stage_changed_at, company_id, person_id, close_date, source, lost_reason, extra, created_at, updated_at) VALUES
 (1, 'Missed-call answering', 240000, 'proposal', strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days'), 1, 1, date('now','+10 days'), 'Referral', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-20 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 (2, 'After-hours dispatch line', 480000, 'meeting', strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days'), 2, 2, date('now','+21 days'), 'Cold call', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-16 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days')),
 (3, 'Booking assistant', 180000, 'qualified', strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 days'), 3, 4, date('now','+30 days'), 'Website', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 days')),
 (4, 'Quote follow-up automation', 360000, 'won', strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days'), 4, 6, date('now','-4 days'), 'Referral', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-26 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days')),
 (5, 'Seasonal reminder texts', 90000, 'lead', strftime('%Y-%m-%dT%H:%M:%fZ','now','-8 days'), 5, 7, NULL, 'Instagram', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-8 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-8 days')),
 (6, 'Emergency call triage', 520000, 'proposal', strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days'), 6, 8, date('now','+7 days'), 'Website', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-15 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 (7, 'Commercial bid tracker', 150000, 'lost', strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'), 7, 9, date('now','-6 days'), 'Referral', 'Timing', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-12 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 (8, 'Website chat + callbacks', 120000, 'lead', strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'), 8, 10, NULL, 'Cold call', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 (9, 'Review request campaign', 60000, 'meeting', strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'), 2, 3, date('now','+14 days'), 'Cold call', NULL, '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-14 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'));

INSERT INTO tasks (title, due_date, done_at, record_type, record_id, created_at, updated_at) VALUES
 ('Send the revised quote', date('now'), NULL, 'deals', 1, strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 ('Call Marcus about the demo', date('now','-1 days'), NULL, 'deals', 2, strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days')),
 ('Book the walkthrough', date('now','+2 days'), NULL, 'deals', 6, strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 ('Ask Dev for a testimonial', date('now','+5 days'), NULL, 'people', 6, strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days')),
 ('Kick-off call with Keystone', date('now','-3 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days'), 'deals', 4, strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 ('Update the pricing sheet', NULL, NULL, NULL, NULL, strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-2 days'));

INSERT INTO notes (title, body, record_type, record_id, created_at, updated_at) VALUES
 ('Discovery call', 'Misses about 8 calls a week after 5pm. Average roof repair is $1,400. Wants to see how the voicemail sounds before deciding.', 'deals', 1, strftime('%Y-%m-%dT%H:%M:%fZ','now','-10 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-10 days')),
 ('Demo feedback', 'Liked the booking flow. Priya signs anything over $3k, so the proposal goes to her with Marcus copied.', 'deals', 2, strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days')),
 ('Why we lost it', 'They are rebuilding the website first. Check back in January.', 'deals', 7, strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 ('Intro from Grace', 'Grace works with three pool companies on the Gulf coast and is happy to introduce us.', 'people', 11, strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'), strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'));

-- A little history, so timelines and the stage bar have something to show.
INSERT INTO activity (record_type, record_id, kind, label, data, created_at) VALUES
 ('deals', 1, 'created', 'Missed-call answering', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-20 days')),
 ('deals', 1, 'stage', 'Missed-call answering', '{"from":"lead","to":"qualified"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-17 days')),
 ('deals', 1, 'stage', 'Missed-call answering', '{"from":"qualified","to":"meeting"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-11 days')),
 ('deals', 1, 'note', 'Missed-call answering', '{"title":"Discovery call"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-10 days')),
 ('deals', 1, 'stage', 'Missed-call answering', '{"from":"meeting","to":"proposal"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-3 days')),
 ('deals', 2, 'created', 'After-hours dispatch line', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-16 days')),
 ('deals', 2, 'stage', 'After-hours dispatch line', '{"from":"lead","to":"meeting"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-5 days')),
 ('deals', 4, 'created', 'Quote follow-up automation', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-26 days')),
 ('deals', 4, 'stage', 'Quote follow-up automation', '{"from":"lead","to":"proposal"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-12 days')),
 ('deals', 4, 'stage', 'Quote follow-up automation', '{"from":"proposal","to":"won"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-4 days')),
 ('deals', 6, 'created', 'Emergency call triage', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-15 days')),
 ('deals', 6, 'stage', 'Emergency call triage', '{"from":"lead","to":"proposal"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-1 days')),
 ('deals', 7, 'stage', 'Commercial bid tracker', '{"from":"meeting","to":"lost"}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-6 days')),
 ('people', 11, 'created', 'Grace Kim', '{}', strftime('%Y-%m-%dT%H:%M:%fZ','now','-9 days'));
