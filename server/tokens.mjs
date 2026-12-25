// Proofs of Apple and Google, and taking back Apple's permission. Only the crypto that comes with Node.
import { createHash, createPrivateKey, createPublicKey, sign, verify } from 'node:crypto';

export class Refused extends Error {}

const PROVIDERS = {
  apple: { keys: 'https://appleid.apple.com/auth/keys', issuers: ['https://appleid.apple.com'] },
  google: { keys: 'https://www.googleapis.com/oauth2/v3/certs', issuers: ['https://accounts.google.com', 'accounts.google.com'] },
};
const KEYS_LAST = 6 * 3600e3, KEYS_REST = 60e3;
const json = (part) => JSON.parse(Buffer.from(part, 'base64url').toString('utf8'));

export class Tokens {
  /** audiences: { apple: [...], google: [...] }; apple: { team, keyId, key, client } or null while there is no key. */
  constructor({ audiences, apple = null, fetch = globalThis.fetch, now = Date.now }) {
    Object.assign(this, { audiences, apple, fetch, now });
    this.keys = {};
  }

  async #key(provider, kid) {
    const kept = this.keys[provider], age = kept ? this.now() - kept.at : Infinity;
    // An unknown key may be a new one, but strangers must not make us ask the provider all the time.
    if (age > KEYS_LAST || (!kept.byId[kid] && age > KEYS_REST)) {
      const r = await this.fetch(PROVIDERS[provider].keys, { signal: AbortSignal.timeout(8000) });
      if (!r.ok) throw new Error(`keys of ${provider}: ${r.status}`);
      this.keys[provider] = { at: this.now(), byId: Object.fromEntries((await r.json()).keys.map((k) => [k.kid, k])) };
    }
    return this.keys[provider].byId[kid];
  }

  /** Who the token speaks of. Throws Refused when it is not a valid proof for this app. */
  async read(provider, idToken, nonce) {
    if (!Object.hasOwn(PROVIDERS, provider) || typeof idToken !== 'string' || idToken.length > 8192) throw new Refused('form');
    const parts = idToken.split('.');
    let head, body;
    try {
      [head, body] = [json(parts[0]), json(parts[1])];
    } catch {
      throw new Refused('form');
    }
    if (parts.length !== 3 || head?.alg !== 'RS256' || typeof head.kid !== 'string') throw new Refused('form');
    const jwk = await this.#key(provider, head.kid);
    if (!jwk || !verify('RSA-SHA256', Buffer.from(`${parts[0]}.${parts[1]}`), createPublicKey({ key: jwk, format: 'jwk' }), Buffer.from(parts[2], 'base64url'))) throw new Refused('signature');
    const now = this.now() / 1000;
    if (!PROVIDERS[provider].issuers.includes(body.iss) || !this.audiences[provider].includes(body.aud)) throw new Refused('audience');
    if (!(body.exp > now) || !(body.iat < now + 300)) throw new Refused('time');
    if (typeof body.sub !== 'string' || !body.sub) throw new Refused('subject');
    if (provider === 'apple' && (typeof nonce !== 'string' || body.nonce !== createHash('sha256').update(nonce).digest('hex'))) throw new Refused('nonce');
    return { provider, subject: body.sub, email: typeof body.email === 'string' ? body.email.slice(0, 320) : null };
  }

  #secret() {
    const { team, keyId, key, client } = this.apple, now = Math.floor(this.now() / 1000);
    const part = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
    const text = `${part({ alg: 'ES256', kid: keyId })}.${part({ iss: team, iat: now, exp: now + 300, aud: 'https://appleid.apple.com', sub: client })}`;
    return `${text}.${sign('SHA256', Buffer.from(text), { key: createPrivateKey(key), dsaEncoding: 'ieee-p1363' }).toString('base64url')}`;
  }

  async #post(path, fields) {
    const r = await this.fetch(`https://appleid.apple.com/auth/${path}`, {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ client_id: this.apple.client, client_secret: this.#secret(), ...fields }).toString(),
      signal: AbortSignal.timeout(8000),
    });
    if (!r.ok) throw new Error(`apple ${path}: ${r.status}`);
    return r;
  }

  /** Takes the app off the user's "Sign in with Apple" list. False while there is no key. */
  async revokeApple(code) {
    if (!this.apple) return false;
    const { refresh_token: token } = await (await this.#post('token', { grant_type: 'authorization_code', code })).json();
    await this.#post('revoke', { token, token_type_hint: 'refresh_token' });
    return true;
  }
}
