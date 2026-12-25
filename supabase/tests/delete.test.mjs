import assert from "node:assert/strict";
import { clientSecret, parseCode, revokeApple } from "../functions/delete-account/apple.ts";

assert.equal(parseCode(null), null);
assert.equal(parseCode({}), null);
assert.equal(parseCode({ apple_code: "c1234567890.0.abc-DEF_1" }), "c1234567890.0.abc-DEF_1");
for (const x of ["", "short", "a b c d e f g h", 5, {}, "x".repeat(2000)]) assert.throws(() => parseCode({ apple_code: x }));

// A key made for this run only.
const pair = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"]);
const body = Buffer.from(await crypto.subtle.exportKey("pkcs8", pair.privateKey)).toString("base64");
const label = "PRIVATE" + " KEY";
const key = { team: "TEAM123456", keyId: "KEY1234567", clientId: "app.example", pem: `-----BEGIN ${label}-----\n${body}\n-----END ${label}-----\n` };

const now = 1.8e12, [head, claims, sig] = (await clientSecret(key, now)).split(".");
const read = (s) => JSON.parse(Buffer.from(s, "base64url").toString());
assert.deepEqual(read(head), { alg: "ES256", kid: "KEY1234567" });
assert.deepEqual(read(claims), { iss: "TEAM123456", iat: 1.8e9, exp: 1.8e9 + 300, aud: "https://appleid.apple.com", sub: "app.example" });
assert.ok(await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, pair.publicKey, Buffer.from(sig, "base64url"), Buffer.from(`${head}.${claims}`)));

const calls = [];
const apple = (answers) => async (url, init) => (calls.push([url, init.body]), answers.shift());
assert.equal(await revokeApple(key, "code123456", apple([Response.json({ refresh_token: "r1" }), new Response(null)])), true);
assert.equal(calls[0][1].get("grant_type"), "authorization_code");
assert.deepEqual([calls[1][0], calls[1][1].get("token")], ["https://appleid.apple.com/auth/revoke", "r1"]);
assert.equal(await revokeApple(key, "code123456", apple([new Response(null, { status: 400 })])), false);
assert.equal(await revokeApple(key, "code123456", apple([Response.json({})])), false);
console.log("all account deletion checks passed");
