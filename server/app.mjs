// The accounts of Hafızamda. No addresses, tokens or e-mails are logged.
import { createServer } from 'node:http';
import { Refused } from './tokens.mjs';

// The version of a copy has its own header, because Cloudflare may rewrite an ETag.
const MAX_COPY = 700_000, WINDOW = 600e3;

class Answer extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
  }
}

/** Counts per address in memory; nothing of it is written down. */
class Limit {
  constructor(max, now) {
    Object.assign(this, { max, now, seen: new Map(), from: now() });
  }
  hit(who) {
    if (this.now() - this.from > WINDOW) {
      this.seen.clear();
      this.from = this.now();
    }
    const n = (this.seen.get(who) ?? 0) + 1;
    this.seen.set(who, n);
    if (n > this.max) throw new Answer(429, 'busy');
  }
}

async function body(req, max) {
  if (Number(req.headers['content-length'] ?? 0) > max) throw new Answer(413, 'large');
  const parts = [];
  let size = 0;
  for await (const p of req) {
    if ((size += p.length) > max) throw new Answer(413, 'large');
    parts.push(p);
  }
  return Buffer.concat(parts);
}

async function fields(req) {
  try {
    const v = JSON.parse((await body(req, 16_384)).toString('utf8'));
    if (v && typeof v === 'object') return v;
  } catch (e) {
    if (e instanceof Answer) throw e;
  }
  throw new Answer(400, 'form');
}

export function makeServer({ store, tokens, now = Date.now, log = console.error, limits = { all: 600, signIn: 30 } }) {
  const all = new Limit(limits.all, now), signIns = new Limit(limits.signIn, now);

  async function handle(req, send) {
    const path = new URL(req.url, 'http://x').pathname, route = `${req.method} ${path}`;
    if (route === 'GET /v1/health') return send(200, { ok: true });
    const who = req.headers['cf-connecting-ip'] ?? req.socket.remoteAddress;
    all.hit(who);

    if (route === 'POST /v1/session') {
      signIns.hit(who);
      const f = await fields(req);
      return send(200, store.signIn(await tokens.read(f.provider, f.idToken, f.nonce)));
    }

    const token = /^Bearer ([\w-]{43})$/.exec(req.headers.authorization ?? '')?.[1], me = token && store.user(token);
    if (!me) throw new Answer(401, 'session');

    if (route === 'DELETE /v1/session') {
      store.signOut(token);
      return send(204);
    }
    if (route === 'GET /v1/copy') {
      const c = store.copy(me.id);
      return c ? send(200, Buffer.from(c.data), { 'copy-version': `${c.version}` }) : send(204);
    }
    if (route === 'PUT /v1/copy') {
      const seen = /^(\d{1,15})$/.exec(req.headers['copy-version'] ?? '')?.[1];
      if (!seen) throw new Answer(428, 'version');
      const data = await body(req, MAX_COPY);
      if (data[0] !== 0x1f || data[1] !== 0x8b) throw new Answer(400, 'form'); // The app sends gzip.
      const version = store.putCopy(me.id, Number(seen), data);
      if (!version) throw new Answer(412, 'changed');
      return send(204, undefined, { 'copy-version': `${version}` });
    }
    const word = /^PUT \/v1\/reports\/([1-9]\d{0,4})$/.exec(route)?.[1];
    if (word) {
      const { reason } = await fields(req);
      if (typeof reason !== 'string' || !reason || reason.length > 20) throw new Answer(400, 'form');
      store.report(me.id, Number(word), reason);
      return send(204);
    }
    if (route === 'POST /v1/account/delete') {
      signIns.hit(who);
      const f = await fields(req), proof = await tokens.read(f.provider, f.idToken, f.nonce);
      if (proof.provider !== me.provider || proof.subject !== me.subject) throw new Answer(403, 'other');
      let revoked = null;
      if (me.provider === 'apple' && typeof f.appleCode === 'string') {
        try {
          revoked = await tokens.revokeApple(f.appleCode);
        } catch (e) {
          revoked = false;
          log(`apple permission was not revoked: ${e.message}`); // Must not keep somebody's data here.
        }
      }
      store.deleteUser(me.id);
      return send(200, { revoked });
    }
    throw new Answer(404, 'path');
  }

  const server = createServer({ requestTimeout: 30e3, headersTimeout: 10e3 }, async (req, res) => {
    const send = (status, data, headers = {}) => {
      const bytes = Buffer.isBuffer(data);
      res.writeHead(status, { 'cache-control': 'no-store', 'x-content-type-options': 'nosniff', ...(data === undefined ? {} : { 'content-type': bytes ? 'application/octet-stream' : 'application/json' }), ...headers });
      res.end(data === undefined ? undefined : bytes ? data : JSON.stringify(data));
    };
    try {
      await handle(req, send);
    } catch (e) {
      const status = e instanceof Answer ? e.status : e instanceof Refused ? 403 : 500;
      if (status === 500) log(`${req.method} failed: ${e.name}: ${e.message}`);
      if (status === 413) res.setHeader('connection', 'close');
      if (!res.headersSent) send(status, { error: status === 500 ? 'server' : e instanceof Refused ? 'proof' : e.message });
      else res.destroy();
    }
  });
  return server;
}
