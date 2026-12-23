// Pure helpers for AI word explanation: validation, prompt construction, content safety.
// Zero user free-text ever enters the prompt (prevents prompt injection and off-topic cost).

export interface WordInput {
  id: number;
  lemma: string;
  pos: string;
  meaning_tr: string;
  example_en: string;
  synonyms: string[];
}

export function parseWordId(body: unknown): number | null {
  if (!body || typeof body !== "object") return null;
  const id = (body as Record<string, unknown>).word_id;
  if (typeof id !== "number" || !Number.isInteger(id) || id < 1 || id > 10_000_000) return null;
  return id;
}

export function buildPrompt(w: WordInput): string {
  const syn = w.synonyms.length ? ` Eş anlamlılar: ${w.synonyms.join(", ")}.` : "";
  return [
    `İngilizce akademik kelime "${w.lemma}" (${w.pos}, Türkçe: "${w.meaning_tr}") için YDS/YÖKDİL/TOEFL/IELTS öğrencisine kısa, net Türkçe açıklama yaz.`,
    `Örnek cümle: "${w.example_en}".${syn}`,
    "En fazla 3 kısa paragraf, toplam 500 karakteri geçme:",
    "1) Sınavlarda hangi bağlamda ve hangi edat/kalıpla sık geçer?",
    "2) Yakın anlamlılarıyla temel farkı veya akılda tutma ipucu.",
    "Düz metin yaz; markdown, başlık, bağlantı veya HTML kullanma.",
  ].join("\n");
}

const BLOCKED = /(<script|javascript:|https?:\/\/|data:text\/html)/i;

export function sanitizeNote(raw: string): string | null {
  if (BLOCKED.test(raw)) return null;
  const cleaned = raw
    .replace(/<[^>]*>/g, "")
    .replace(/[*#`_]+/g, "")
    .replace(/\r\n?/g, "\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
  if (cleaned.length < 20 || cleaned.length > 1000) return null;
  if (BLOCKED.test(cleaned)) return null;
  return cleaned;
}

export function quotaFor(isPremium: boolean): number {
  return isPremium ? 30 : 5;
}
