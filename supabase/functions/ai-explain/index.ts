import { buildPrompt, parseWordId, quotaFor, sanitizeNote, type WordInput } from "./explain.ts";

// AI word explanation Edge Function.
// Requires user JWT + explicit ai_consent in profiles + per-user daily quota + shared cache.
const url = Deno.env.get("SUPABASE_URL")!;
const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const aiUrl = Deno.env.get("AI_API_URL") ?? "";
const aiKey = Deno.env.get("AI_API_KEY") ?? "";
const aiModel = Deno.env.get("AI_MODEL") ?? "gemini-2.5-flash";

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json; charset=utf-8" } });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response(null, { status: 405 });
  const auth = req.headers.get("authorization") ?? "";
  if (!auth.startsWith("Bearer ")) return json({ error: "unauthorized" }, 401);

  let body: unknown;
  try {
    const text = await req.text();
    if (text.length > 4096) return json({ error: "too_large" }, 413);
    body = JSON.parse(text);
  } catch {
    return json({ error: "bad_json" }, 400);
  }
  const wordId = parseWordId(body);
  if (wordId === null) return json({ error: "invalid_word_id" }, 400);

  const userHeaders = { apikey: anonKey, authorization: auth, "content-type": "application/json" };
  const serviceHeaders = { apikey: serviceKey, authorization: `Bearer ${serviceKey}`, "content-type": "application/json" };

  // 1. Verify caller identity.
  const uRes = await fetch(`${url}/auth/v1/user`, { headers: userHeaders });
  if (!uRes.ok) return json({ error: "unauthorized" }, 401);
  const user = (await uRes.json()) as { id?: string; is_anonymous?: boolean };
  if (!user.id || user.is_anonymous) return json({ error: "account_required" }, 403);

  // 2. Require explicit AI consent.
  const pRes = await fetch(`${url}/rest/v1/profiles?user_id=eq.${user.id}&select=ai_consent`, { headers: userHeaders });
  const profiles = pRes.ok ? ((await pRes.json()) as { ai_consent?: boolean }[]) : [];
  if (!profiles[0]?.ai_consent) return json({ error: "consent_required" }, 403);

  // 3. Verify caller has RLS access to the word.
  const wRes = await fetch(`${url}/rest/v1/words?id=eq.${wordId}&select=id,lemma,pos,meaning_tr,example_en,synonyms`, { headers: userHeaders });
  const words = wRes.ok ? ((await wRes.json()) as WordInput[]) : [];
  const word = words[0];
  if (!word) return json({ error: "word_not_available" }, 404);

  // 4. Return cached explanation if already generated (zero LLM cost).
  const cRes = await fetch(`${url}/rest/v1/word_ai_notes?word_id=eq.${wordId}&select=note_tr`, { headers: userHeaders });
  const cached = cRes.ok ? ((await cRes.json()) as { note_tr?: string }[]) : [];
  if (cached[0]?.note_tr) return json({ note: cached[0].note_tr, cached: true });

  if (!aiUrl || !aiKey) return json({ error: "ai_not_configured" }, 503);

  // 5. Check premium tier and atomically consume daily quota.
  const eRes = await fetch(`${url}/rest/v1/entitlements?user_id=eq.${user.id}&select=premium_until`, { headers: serviceHeaders });
  const ent = eRes.ok ? ((await eRes.json()) as { premium_until?: string }[]) : [];
  const premium = Boolean(ent[0]?.premium_until && new Date(ent[0].premium_until).getTime() > Date.now());
  const qRes = await fetch(`${url}/rest/v1/rpc/consume_ai_quota`, {
    method: "POST",
    headers: serviceHeaders,
    body: JSON.stringify({ p_user: user.id, p_limit: quotaFor(premium) }),
  });
  if (!qRes.ok || (await qRes.json()) !== true) return json({ error: "daily_limit_reached" }, 429);

  // 6. Call OpenAI-compatible chat completions endpoint with strict token cap.
  const llm = await fetch(aiUrl, {
    method: "POST",
    headers: { authorization: `Bearer ${aiKey}`, "content-type": "application/json" },
    body: JSON.stringify({
      model: aiModel,
      max_tokens: 240,
      temperature: 0.3,
      messages: [
        { role: "system", content: "Sen akademik İngilizce öğretmenisin. Yalnız istenen kelimeyi Türkçe açıkla." },
        { role: "user", content: buildPrompt(word) },
      ],
    }),
  });
  if (!llm.ok) return json({ error: "ai_unavailable" }, 502);
  const data = (await llm.json()) as { choices?: { message?: { content?: string } }[] };
  const note = sanitizeNote(data.choices?.[0]?.message?.content ?? "");
  if (!note) return json({ error: "unsafe_output" }, 502);

  await fetch(`${url}/rest/v1/rpc/save_word_ai_note`, {
    method: "POST",
    headers: serviceHeaders,
    body: JSON.stringify({ p_word_id: wordId, p_note: note, p_model: aiModel }),
  });

  return json({ note, cached: false });
});
