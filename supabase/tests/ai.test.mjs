import assert from 'node:assert/strict';
import { buildPrompt, parseWordId, quotaFor, sanitizeNote } from '../functions/ai-explain/explain.ts';

assert.equal(parseWordId({ word_id: 42 }), 42);
assert.equal(parseWordId({ word_id: 0 }), null);
assert.equal(parseWordId({ word_id: -5 }), null);
assert.equal(parseWordId({ word_id: '42' }), null);
assert.equal(parseWordId({ word_id: 1.5 }), null);
assert.equal(parseWordId(null), null);

const prompt = buildPrompt({
  id: 1,
  lemma: 'mitigate',
  pos: 'fiil',
  meaning_tr: 'hafifletmek, azaltmak',
  example_en: 'Trees help mitigate heat in cities.',
  synonyms: ['alleviate', 'reduce'],
});
assert.match(prompt, /mitigate/);
assert.match(prompt, /alleviate, reduce/);

assert.equal(sanitizeNote('kısa'), null, 'too short rejected');
assert.equal(sanitizeNote('Bu kelime **sınavlarda** çok sık çıkar ve genelde olumsuz etkiyi azaltmak anlamında kullanılır.'),
  'Bu kelime sınavlarda çok sık çıkar ve genelde olumsuz etkiyi azaltmak anlamında kullanılır.');
assert.equal(sanitizeNote('Bağlantı: https://evil.example/x ve daha fazla metin ekliyorum buraya.'), null, 'URLs rejected');
assert.equal(sanitizeNote('<script>alert(1)</script> bu metin yeterince uzun olsa bile reddedilmeli.'), null, 'scripts rejected');
assert.equal(sanitizeNote('a'.repeat(1001)), null, 'overlong rejected');

assert.equal(quotaFor(false), 5);
assert.equal(quotaFor(true), 30);

console.log('all ai-explain checks passed');
