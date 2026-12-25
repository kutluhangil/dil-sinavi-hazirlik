# Kelime içeriği

Her set bir TSV dosyasıdır. İlk satır başlıktır, sütunlar sekmeyle ayrılır.

| Sütun | Kural |
|---|---|
| `lemma` | Sözlük biçimi, küçük harf. Fiilde `to` yazılmaz |
| `pos` | `isim`, `fiil`, `sıfat`, `zarf`, `bağlaç`, `edat` |
| `ipa` | İngiliz İngilizcesi telaffuzu, eğik çizgisiz |
| `tr` | En sık 1-3 Türkçe karşılık, virgülle; en çok 60 karakter |
| `en` | Özgün örnek cümle, 6-14 sözcük, en çok 110 karakter. Kelime veya çekimli hâli geçer |
| `en_tr` | Cümlenin doğal Türkçesi |
| `syn` | 0-3 eş anlamlı, noktalı virgülle |
| `ant` | 0-2 zıt anlamlı, noktalı virgülle |

## Çıkmış kelimeler

- `free/cikmis.tsv`: 2018-2026 YDS ve YDT sınavlarında geçen, başka sette olmayan kelimeler. Anlam, okunuş ve cümleler özgündür.
- `cikmis-sinavlar.tsv`: `lemma`, `sinav` (28 sınavın kaçında geçtiği), `cevap` (doğru cevap olduğu YDS dönemleri, `2021/1` biçiminde, noktalı virgülle). Karttaki etiket buradan gelir.
- Lisans: `cikmis-sinavlar.tsv`, [EnglishAFL YDS/YDT kelime listesinden](https://github.com/Kayra0Z/ydt-kelime-listesi) ([englishafl.site](https://englishafl.site)) türetildi ve onun gibi [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) ile paylaşılır. Değişiklikler: birkaç yazım birleştirildi, kart olmayan sözcükler çıkarıldı, `cevap` sütunu eklendi.
- `cikmis` seti `build.py` tarafından kurulur: önce doğru cevap olmuş kelimeler, sonra en çok sınavda geçenler.

## Kurallar

- ÖSYM, ETS, IELTS, Pearson soruları ve ticari sözlük metinleri kopyalanmaz.
- `free/` uygulamayla gelir. `premium/` yalnız sunucudan iner ve depoya eklenmez.
- `reviewed.txt`: alan uzmanının onayladığı kelimeler; Premium kelimelerinki `premium/reviewed.txt` içinde, depoya girmez. Onaysız kelimeyle mağaza sürümü derlenmez.
- Üret ve denetle: `python3 content/build.py`. Yayın kapısı: `python3 content/build.py --release`.
