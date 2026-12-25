import { type AppleKey, parseCode, revokeApple } from "./apple.ts";

// Deletes the caller's account with everything that belongs to it, and takes back the permission at Apple.
const url = Deno.env.get("SUPABASE_URL")!;
const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
const apple: AppleKey = {
  team: Deno.env.get("APPLE_TEAM_ID") ?? "",
  keyId: Deno.env.get("APPLE_KEY_ID") ?? "",
  clientId: Deno.env.get("APPLE_CLIENT_ID") ?? "",
  pem: Deno.env.get("APPLE_PRIVATE_KEY") ?? "",
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json; charset=utf-8" } });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response(null, { status: 405 });
  const auth = req.headers.get("authorization") ?? "";
  if (!auth.startsWith("Bearer ")) return json({ error: "unauthorized" }, 401);

  let code: string | null;
  try {
    const body = await req.text();
    if (body.length > 4096) return json({ error: "too_large" }, 413);
    code = parseCode(body ? JSON.parse(body) : null);
  } catch {
    return json({ error: "bad_request" }, 400);
  }

  const headers = { apikey: anonKey, authorization: auth, "content-type": "application/json" };
  const user = await fetch(`${url}/auth/v1/user`, { headers });
  if (!user.ok) return json({ error: "unauthorized" }, 401);

  // The account goes in any case: a failure at Apple must not keep somebody's data here.
  let revoked = false;
  if (code !== null && apple.pem) {
    try {
      revoked = await revokeApple(apple, code);
    } catch {
      revoked = false;
    }
    if (!revoked) console.error("apple permission was not revoked");
  }

  // Runs with the caller's own rights: the function deletes auth.uid() and nobody else.
  const gone = await fetch(`${url}/rest/v1/rpc/delete_account`, { method: "POST", headers, body: "{}" });
  if (!gone.ok) return json({ error: "delete_failed" }, 502);
  return json({ deleted: true, revoked });
});
