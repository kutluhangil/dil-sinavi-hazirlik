// Run: node --test server/server.test.mjs
import assert from 'node:assert/strict';
import { createHash, createPublicKey, generateKeyPairSync, sign, verify } from 'node:crypto';
import { mkdtempSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { after, test } from 'node:test';
import { gzipSync } from 'node:zlib';
import { makeServer } from './app.mjs';
import { BACKUP_DAYS, SESSION_DAYS, Store } from './store.mjs';
import { Tokens } from './tokens.mjs';

const dir = mkdtempSync(join(tmpdir(), 'hesap-')), open = [];
after(() => {
  open.forEach((s) => s.close());
  rmSync(dir, { recursive: true });
});

const rsa = generateKeyPairSync('rsa', { modulusLength: 2048 }), ec = generateKeyPairSync('ec', { namedCurve: 'P-256' });
const part = (o) => Buffer.from(JSON.stringify(o)).toString('base64url'), sha = (s) => createHash('sha256').update(s).digest('hex');
function idToken(claims, { alg = 'RS256', kid = 'k1', key = rsa.privateKey } = {}) {
  const text = `${part({ alg, kid })}.${part(claims)}`;
  return `${text}.${sign('RSA-SHA256', Buffer.from(text), key).toString('base64url')}`;
}
let files = 0;

async function world({ key = true, limits, appleFails = false } = {}) {
  const w = { time: Date.parse('2026-12-25T10:00:00Z'), calls: [], logs: [] };
  const now = () => w.time;
  w.store = new Store(join(dir, `${++files}.sqlite`), now);
  w.tokens = new Tokens({
    now,
    audiences: { apple: ['app.dilsinavihazirlik'], google: ['web', 'ios'] },
    apple: key ? { team: 'TEAM', keyId: 'KEY', key: ec.privateKey.export({ type: 'pkcs8', format: 'pem' }), client: 'app.dilsinavihazirlik' } : null,
    fetch: async (url, o) => {
      w.calls.push([url, o?.body && Object.fromEntries(new URLSearchParams(o.body))]);
      if (url.endsWith('/token')) return Response.json({ refresh_token: 'r1' }, { status: appleFails ? 400 : 200 });
      if (url.endsWith('/revoke')) return new Response('');
      return Response.json({ keys: [{ ...rsa.publicKey.export({ format: 'jwk' }), kid: 'k1' }] });
    },
  });
  const server = makeServer({ store: w.store, tokens: w.tokens, now, log: (m) => w.logs.push(m), limits });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  open.push(server);
  w.ask = async (method, path, { token, json, bytes, headers = {} } = {}) => {
    const r = await fetch(`http://127.0.0.1:${server.address().port}${path}`, { method, body: json ? JSON.stringify(json) : bytes, headers: { ...(token && { authorization: `Bearer ${token}` }), ...headers } });
    const data = Buffer.from(await r.arrayBuffer());
    return { status: r.status, version: r.headers.get('copy-version'), data, get json() { return JSON.parse(data); } };
  };
  const base = () => ({ iat: w.time / 1000, exp: w.time / 1000 + 600 });
  w.google = (sub, more = {}) => ({ provider: 'google', idToken: idToken({ iss: 'https://accounts.google.com', aud: 'web', sub, email: `${sub}@example.com`, ...base(), ...more }) });
  w.apple = (sub, more = {}) => ({ provider: 'apple', nonce: 'n', appleCode: 'c1', idToken: idToken({ iss: 'https://appleid.apple.com', aud: 'app.dilsinavihazirlik', sub, nonce: sha('n'), ...base(), ...more }) });
  w.signIn = async (proof) => (await w.ask('POST', '/v1/session', { json: proof })).json;
  return w;
}
const copy = (s) => gzipSync(s);

test('signing in again finds the same account; Apple and Google are kept apart', async () => {
  const w = await world(), a = await w.signIn(w.google('ada')), b = await w.signIn(w.google('ada', { aud: 'ios' })), c = await w.signIn(w.apple('ada'));
  assert.deepEqual([a.user.id === b.user.id, a.token === b.token, a.user.id === c.user.id], [true, false, false]);
  assert.deepEqual([b.user.email, c.user.email, c.user.provider], ['ada@example.com', null, 'apple']);
  assert.equal(JSON.stringify(w.store.db.prepare('SELECT * FROM users').all()).includes('@'), false, 'the address itself is not kept');
  assert.deepEqual([w.store.byEmail(' Ada@Example.com').map((u) => u.id), w.store.byEmail('eve@example.com')], [[a.user.id], []]);
  assert.equal(w.calls.length, 2, 'the keys are asked for once per provider');
});

test('a proof that is not for this app, too old, changed or without its nonce is refused', async () => {
  const w = await world(), other = generateKeyPairSync('rsa', { modulusLength: 2048 }).privateKey, t = w.time / 1000;
  const good = w.google('ada').idToken.split('.');
  const bad = [
    w.google('a', { aud: 'other' }), w.google('a', { iss: 'https://evil.example' }), w.google('a', { exp: t - 1 }), w.google('a', { iat: t + 900 }), w.google('a', { sub: undefined }), w.google('a', { sub: '' }),
    w.apple('a', { nonce: 'n' }), { ...w.apple('a'), nonce: undefined }, { ...w.apple('a'), provider: 'google' }, { ...w.google('a'), provider: 'constructor' },
    { provider: 'google', idToken: idToken({ iss: 'https://accounts.google.com', aud: 'web', sub: 'a', iat: t, exp: t + 9 }, { key: other }) },
    { provider: 'google', idToken: idToken({ iss: 'https://accounts.google.com', aud: 'web', sub: 'a', iat: t, exp: t + 9 }, { alg: 'none' }) },
    { provider: 'google', idToken: `${good[0]}.${part({ ...JSON.parse(Buffer.from(good[1], 'base64url')), sub: 'eve' })}.${good[2]}` },
    { provider: 'google', idToken: 'x' }, { provider: 'google', idToken: 'bnVsbA.bnVsbA.x' }, { provider: 'google' },
  ];
  for (const [i, json] of bad.entries()) assert.equal((await w.ask('POST', '/v1/session', { json })).status, 403, `case ${i}`);
  assert.equal((await w.ask('POST', '/v1/session', { bytes: 'no json' })).status, 400);
  assert.equal(w.store.db.prepare('SELECT count(*) n FROM users').get().n, 0);
  assert.deepEqual(w.logs, []);
});

test('nothing opens without a session, and signing out ends only that one', async () => {
  const w = await world(), a = await w.signIn(w.google('ada')), b = await w.signIn(w.google('ada'));
  for (const [m, p] of [['GET', '/v1/copy'], ['PUT', '/v1/copy'], ['PUT', '/v1/reports/3'], ['POST', '/v1/account/delete'], ['DELETE', '/v1/session'], ['GET', '/v1/other']]) {
    assert.equal((await w.ask(m, p)).status, 401);
    assert.equal((await w.ask(m, p, { token: 'x'.repeat(43) })).status, 401);
  }
  assert.equal((await w.ask('DELETE', '/v1/session', { token: a.token })).status, 204);
  assert.deepEqual([(await w.ask('GET', '/v1/copy', { token: a.token })).status, (await w.ask('GET', '/v1/copy', { token: b.token })).status], [401, 204]);
  assert.equal(JSON.stringify(w.store.db.prepare('SELECT * FROM sessions').all()).includes(b.token), false, 'the token itself is not stored');
  w.time += (SESSION_DAYS + 1) * 86400e3;
  assert.equal((await w.ask('GET', '/v1/copy', { token: b.token })).status, 401);
});

test('a copy is only replaced by somebody who saw the last one, and only by its owner', async () => {
  const w = await world(), { token } = await w.signIn(w.google('ada')), eve = (await w.signIn(w.google('eve'))).token;
  const put = (t, v, bytes) => w.ask('PUT', '/v1/copy', { token: t, bytes, headers: v === undefined ? {} : { 'copy-version': `${v}` } });
  assert.equal((await put(token, undefined, copy('a'))).status, 428);
  assert.equal((await put(token, 1, copy('a'))).status, 412);
  assert.deepEqual([(await put(token, 0, copy('a'))).version, (await put(token, 0, copy('b'))).status, (await put(token, 1, copy('c'))).version, (await put(token, 1, copy('d'))).status], ['1', 412, '2', 412]);
  const got = await w.ask('GET', '/v1/copy', { token });
  assert.deepEqual([got.version, got.data.equals(copy('c'))], ['2', true]);
  assert.equal((await w.ask('GET', '/v1/copy', { token: eve })).status, 204);
  assert.equal((await put(token, 2, Buffer.from('plain'))).status, 400);
  assert.equal((await put(token, 2, Buffer.concat([copy('x'), Buffer.alloc(700_000)]))).status, 413);
});

test('a word report is small and tied to a word', async () => {
  const w = await world(), { token } = await w.signIn(w.google('ada')), say = (word, json) => w.ask('PUT', `/v1/reports/${word}`, { token, json });
  assert.deepEqual([(await say(12, { reason: 'meaning' })).status, (await say(12, { reason: 'example' })).status], [204, 204]);
  assert.deepEqual([(await say(0, { reason: 'x' })).status, (await say('1a', { reason: 'x' })).status, (await say(1, { reason: 'x'.repeat(21) })).status, (await say(1, {})).status], [404, 404, 400, 400]);
  assert.deepEqual({ ...w.store.db.prepare('SELECT word_id, reason FROM reports').get() }, { word_id: 12, reason: 'example' });
});

test('deleting needs a fresh proof of the same account, takes back the permission of Apple and leaves nothing', async () => {
  const w = await world(), { token } = await w.signIn(w.apple('ada')), del = (json) => w.ask('POST', '/v1/account/delete', { token, json });
  await w.ask('PUT', '/v1/copy', { token, bytes: copy('a'), headers: { 'copy-version': '0' } });
  await w.ask('PUT', '/v1/reports/5', { token, json: { reason: 'x' } });
  assert.deepEqual([(await del(w.apple('eve'))).status, (await del(w.google('ada'))).status, (await del({})).status], [403, 403, 403]);
  assert.equal((await w.ask('GET', '/v1/copy', { token })).status, 200);
  const done = await del(w.apple('ada'));
  assert.deepEqual([done.status, done.json], [200, { revoked: true }]);
  for (const t of ['users', 'sessions', 'copies', 'reports']) assert.equal(w.store.db.prepare(`SELECT count(*) n FROM ${t}`).get().n, 0, t);
  assert.equal((await w.ask('GET', '/v1/copy', { token })).status, 401);
  const [[, code], [, revoke]] = w.calls.slice(-2);
  assert.deepEqual([code.code, code.client_id, revoke.token], ['c1', 'app.dilsinavihazirlik', 'r1']);
  const [h, b, s] = code.client_secret.split('.');
  assert.ok(verify('SHA256', Buffer.from(`${h}.${b}`), { key: createPublicKey(ec.publicKey.export({ type: 'spki', format: 'pem' })), dsaEncoding: 'ieee-p1363' }, Buffer.from(s, 'base64url')));
  assert.deepEqual([JSON.parse(Buffer.from(h, 'base64url')).kid, JSON.parse(Buffer.from(b, 'base64url')).sub], ['KEY', 'app.dilsinavihazirlik']);
});

test('the data goes also when Apple does not answer or there is no key', async () => {
  for (const o of [{ appleFails: true }, { key: false }]) {
    const w = await world(o), { token } = await w.signIn(w.apple('ada'));
    assert.deepEqual((await w.ask('POST', '/v1/account/delete', { token, json: w.apple('ada') })).json, { revoked: false });
    assert.equal(w.store.db.prepare('SELECT count(*) n FROM users').get().n, 0);
  }
});

test('one address cannot try without end; the others go on', async () => {
  const w = await world({ limits: { all: 100, signIn: 3 } }), from = (ip) => w.ask('POST', '/v1/session', { json: {}, headers: { 'cf-connecting-ip': ip } });
  const seen = [];
  for (let i = 0; i < 4; i++) seen.push((await from('1.1.1.1')).status);
  assert.deepEqual([...seen, (await from('2.2.2.2')).status], [403, 403, 403, 429, 403]);
  w.time += 601e3;
  assert.equal((await from('1.1.1.1')).status, 403);
  assert.equal((await w.ask('GET', '/v1/health')).status, 200);
});

test('a readable backup every day, and none older than promised', async () => {
  const w = await world(), to = mkdtempSync(join(dir, 'b-'));
  writeFileSync(join(to, 'mine.txt'), 'stays');
  await w.signIn(w.google('ada'));
  for (let i = 0; i < BACKUP_DAYS + 3; i++) {
    w.store.tidy(to);
    w.store.tidy(to);
    w.time += 86400e3;
  }
  const kept = readdirSync(to).filter((f) => f.endsWith('.sqlite')).sort();
  assert.deepEqual([kept.length, readdirSync(to).includes('mine.txt'), kept[0]], [BACKUP_DAYS, true, 'hesaplar-2026-12-28.sqlite']);
  const db = new DatabaseSync(join(to, kept.at(-1)), { readOnly: true });
  assert.equal(db.prepare('SELECT count(*) n FROM users').get().n, 1);
  db.close();
});
