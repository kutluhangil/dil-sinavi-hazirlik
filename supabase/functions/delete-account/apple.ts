// Apple requires that deleting an account also takes back the permission given with "Sign in with Apple".
export type AppleKey = { team: string; keyId: string; clientId: string; pem: string };

const text = new TextEncoder();
const b64url = (b: Uint8Array | string) => {
  const bytes = typeof b === "string" ? text.encode(b) : b;
  return btoa(String.fromCharCode(...bytes)).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
};

/** The code from the phone, or null when there is none; anything else is an error. */
export function parseCode(body: unknown): string | null {
  const code = (body as { apple_code?: unknown } | null)?.apple_code;
  if (code === undefined || code === null) return null;
  if (typeof code !== "string" || !/^[A-Za-z0-9._-]{10,1024}$/.test(code)) throw new Error("bad code");
  return code;
}

/** The secret Apple expects: a token signed with our key, valid for five minutes. */
export async function clientSecret(k: AppleKey, now = Date.now()): Promise<string> {
  const der = Uint8Array.from(atob(k.pem.replace(/-----[A-Z ]+-----|\\n|\s/g, "")), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey("pkcs8", der, { name: "ECDSA", namedCurve: "P-256" }, false, ["sign"]);
  const iat = Math.floor(now / 1000);
  const head = b64url(JSON.stringify({ alg: "ES256", kid: k.keyId }));
  const claims = b64url(JSON.stringify({ iss: k.team, iat, exp: iat + 300, aud: "https://appleid.apple.com", sub: k.clientId }));
  const sig = await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-256" }, key, text.encode(`${head}.${claims}`));
  return `${head}.${claims}.${b64url(new Uint8Array(sig))}`;
}

/** Trades the one-time code for a token and revokes it. */
export async function revokeApple(k: AppleKey, code: string, send: typeof fetch = fetch): Promise<boolean> {
  const secret = await clientSecret(k);
  const post = (path: string, form: Record<string, string>) =>
    send(`https://appleid.apple.com/auth/${path}`, {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ client_id: k.clientId, client_secret: secret, ...form }),
    });
  const res = await post("token", { grant_type: "authorization_code", code });
  if (!res.ok) return false;
  const { refresh_token } = (await res.json()) as { refresh_token?: string };
  if (!refresh_token) return false;
  return (await post("revoke", { token: refresh_token, token_type_hint: "refresh_token" })).ok;
}
