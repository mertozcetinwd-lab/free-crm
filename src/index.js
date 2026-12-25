/**
 * Free CRM v2: one Cloudflare Worker + one D1 database. $0/month on Cloudflare's free tier.
 *
 * The Worker answers /api/* itself; every other path is the app in /public (a single-page app, so
 * unknown paths fall back to index.html, see wrangler.toml).
 */

import { json, readJson, fail, HttpError, nowIso } from './util.js';
import { sameText, makeSession, validSession, readCookie, sessionCookie, CLEAR_COOKIE } from './auth.js';
import {
  listRecords, getRecord, createRecord, updateRecord, deleteRecord, restoreRecord, bulk,
  listActivity, importCsv, exportCsv, assertObject,
} from './records.js';
import {
  bootstrap, patchSettings, createView, updateView, deleteView, replaceStages,
  createField, updateField, deleteField, wipeData,
} from './meta.js';

export { makeSession, validSession } from './auth.js';

const MAX_FAILURES = 10;            // wrong passwords per IP ...
const FAILURE_WINDOW_MIN = 15;      // ... per 15 minutes, then a cool-down

const id = (s) => { const n = Number(s); if (!Number.isInteger(n) || n <= 0) fail(400, 'Bad id'); return n; };

async function login(request, env, url) {
  const ip = request.headers.get('cf-connecting-ip') || 'local';
  const since = new Date(Date.now() - FAILURE_WINDOW_MIN * 60000).toISOString();
  const recent = await env.DB.prepare('SELECT count(*) AS n FROM login_failures WHERE ip=?1 AND at>?2').bind(ip, since).first();
  if ((recent?.n || 0) >= MAX_FAILURES) return json({ error: `Too many attempts. Try again in ${FAILURE_WINDOW_MIN} minutes.` }, 429);
  const { password } = await readJson(request);
  if (!sameText(password || '', env.CRM_PASSWORD)) {
    await env.DB.batch([
      env.DB.prepare('INSERT INTO login_failures (ip, at) VALUES (?1, ?2)').bind(ip, nowIso()),
      env.DB.prepare('DELETE FROM login_failures WHERE at < ?1').bind(since),
    ]);
    return json({ error: 'Wrong password' }, 401);
  }
  return json({ ok: true }, 200, { 'set-cookie': sessionCookie(await makeSession(env.CRM_PASSWORD), url.protocol === 'https:') });
}

async function route(request, env, url) {
  const db = env.DB;
  const m = request.method;
  const parts = url.pathname.replace(/^\/api\/?/, '').split('/').filter(Boolean);
  const [a, b, c] = parts;

  if (a === 'bootstrap' && m === 'GET') return json(await bootstrap(db));
  if (a === 'settings' && m === 'PATCH') return json(await patchSettings(db, await readJson(request)));
  if (a === 'activity' && m === 'GET') {
    return json(await listActivity(db, { type: url.searchParams.get('type'), id: url.searchParams.get('id'), limit: url.searchParams.get('limit') }));
  }

  if (a === 'views') {
    if (!b && m === 'POST') return json(await createView(db, await readJson(request)), 201);
    if (b && m === 'PATCH') return json(await updateView(db, id(b), await readJson(request)));
    if (b && m === 'DELETE') return json(await deleteView(db, id(b)));
  }
  if (a === 'stages' && m === 'PUT') return json(await replaceStages(db, await readJson(request)));
  if (a === 'fields') {
    if (!b && m === 'POST') return json(await createField(db, await readJson(request)), 201);
    if (b && m === 'PATCH') return json(await updateField(db, id(b), await readJson(request)));
    if (b && m === 'DELETE') return json(await deleteField(db, id(b)));
  }
  if (a === 'data' && m === 'DELETE') return json(await wipeData(db, await readJson(request)));

  if (a === 'import' && b && m === 'POST') {
    const text = await request.text();
    if (text.length > 10_000_000) fail(413, 'That file is over 10 MB');
    return json(await importCsv(db, b, text));
  }
  if (a === 'export' && b && m === 'GET') {
    const object = b.replace(/\.csv$/, '');
    return new Response(await exportCsv(db, object), { headers: {
      'content-type': 'text/csv; charset=utf-8',
      'content-disposition': `attachment; filename="${object}-${nowIso().slice(0, 10)}.csv"`,
    } });
  }

  if (a && !b) {
    assertObject(a);
    if (m === 'GET') return json(await listRecords(db, a));
    if (m === 'POST') return json(await createRecord(db, a, await readJson(request)), 201);
  }
  if (a && b === 'bulk' && m === 'POST') return json(await bulk(db, a, await readJson(request)));
  if (a && b && !c) {
    const rid = id(b);
    if (m === 'GET') return json(await getRecord(db, a, rid));
    if (m === 'PATCH') return json(await updateRecord(db, a, rid, await readJson(request)));
    if (m === 'DELETE') return json(await deleteRecord(db, a, rid));
  }
  if (a && b && c === 'restore' && m === 'POST') return json(await restoreRecord(db, a, id(b)));
  return json({ error: 'Not found' }, 404);
}

export async function handle(request, env) {
  const url = new URL(request.url);
  if (!url.pathname.startsWith('/api/')) {
    return env.ASSETS ? env.ASSETS.fetch(request) : new Response('Not found', { status: 404 });
  }
  if (!env.CRM_PASSWORD) return json({ error: 'CRM_PASSWORD is not set. Run: npx wrangler secret put CRM_PASSWORD' }, 500);
  try {
    if (url.pathname === '/api/login' && request.method === 'POST') return await login(request, env, url);
    if (url.pathname === '/api/logout' && request.method === 'POST') return json({ ok: true }, 200, { 'set-cookie': CLEAR_COOKIE });
    if (!(await validSession(env.CRM_PASSWORD, readCookie(request, 'crm_session')))) return json({ error: 'Login required' }, 401);
    if (url.pathname === '/api/me') return json({ ok: true });
    return await route(request, env, url);
  } catch (e) {
    if (e instanceof HttpError) return json({ error: e.message, ...e.extra }, e.status);
    return json({ error: 'Server error: ' + String(e?.message || e).slice(0, 200) }, 500);
  }
}

export default { fetch: handle };
