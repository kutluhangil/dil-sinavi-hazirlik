# Arka plan görselleri: Gemini promptları

On dört duvar kâğıdı: on açık, dört koyu. Çizim dili `claude-website-design` ile aynı: kalın mürekkep hat, tarama gölge, düz kil ve şeftali dolgu, her resimde tek fikir. Konuların hepsi kelime öğrenmekten gelir. Her resimde tek küçük mavi nesne vardır; uygulamanın mavisine bağlar.

## Nasıl üretilir

1. Gemini'de yeni bir sohbet aç ve görsel üretimini seç. Her resim için ayrı sohbet kullan; aynı sohbette stil kayar.
2. Referansı ekle: açık resimler için `referans-acik.png`, koyu resimler için `referans-koyu.png`. Bunu atlama; stili en çok bu belirler.
3. Aşağıdaki kutuyu olduğu gibi yapıştır. Oran seçeneği varsa 9:16 seç.
4. Beğendiğini tam boy indir, yazan adla `docs/arka-plan/gelen/` klasörüne koy.

Önce 1 ve 2 numarayı üret. İkisi referansa benziyorsa kalanlara geç.

### Antigravity'ye yaptıracaksan

```text
docs/arka-plan/promptlar.md dosyasını oku. 1 numaradan başlayarak her promptu değiştirmeden, tek tek üret. Açık resimlerde docs/arka-plan/referans-acik.png, koyu resimlerde docs/arka-plan/referans-koyu.png dosyasını referans görsel olarak ver. Oran 9:16. Çıktıları dosyada yazan adla docs/arka-plan/gelen/ klasörüne kaydet. Kota biterse dur ve hangi numarada kaldığını söyle; eksik resmi kodla (Swift, SVG, Python) çizerek tamamlama. Başka hiçbir dosyayı değiştirme, commit atma.
```

## Kabul ölçütleri

- Referansla yan yana koyunca aynı elden çıkmış gibi duruyor.
- Zemin düz renk: kâğıt dokusu, leke, suluboya yok.
- Üstteki beşte bir boş. Uygulamada başlık oraya doğrudan yazılır.
- Önemli hiçbir şey sol ve sağ kenara yapışık değil. Uzun telefonlarda her iki yandan yaklaşık %14 kesilir.
- Harf, sayı ya da yazıya benzeyen karalama yok.
- Mavi yalnız bir küçük nesnede.

## Düzeltme cümleleri

Resim yakın ama tam değilse aynı sohbette bunlardan birini yaz:

| Sorun | Yaz |
|---|---|
| Suluboya ya da kahverengi | `Redraw it with flat solid fills and bold black ink outlines, exactly like the reference sheet. Remove all washes, texture and brown tones.` |
| Çok kalabalık | `Remove about half of the objects and make the rest smaller. Leave much more empty background.` |
| Üst taraf dolu | `Clear the top 20% completely. Move everything down.` |
| Çok gerçekçi | `Simplify every object. Fewer details, thicker outlines, more playful shapes.` |
| Yazı çıktı | `Remove every letter, number and scribble. All cards and bubbles are blank.` |
| Zemin düz değil | `Make the background one single flat color with no texture, shading or vignette.` |

## Promptlar

### 1. Konuşan Kitap (açık)

Okudukça kelimeler dile gelir. Referans: `referans-acik.png`. Dosya adı: `wp_01_konusan_kitap`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: A small open book lies near the bottom, slightly left of center. From its pages about twenty blank speech bubbles of different sizes rise like a flock of birds, in one loose S-shaped path: first drifting to the right side, then across to the left side, getting smaller and rarer as they climb. Some bubbles are terracotta, some peach, some only outlined. Two of the bubbles have tiny folded-paper wings. One small bubble is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 2. Kelime Takımyıldızı (koyu)

Bağ kurulan kelime unutulmaz. Referans: `referans-koyu.png`. Dosya adı: `wp_02_kelime_takimyildizi`

```text
Dark phone wallpaper illustration for a vocabulary learning app.

SCENE: A night sky map where stars are small shaded ink balls joined by thin straight lines. The constellations form simple outlines: an open book on the left, a key on the right, a speech bubble lower left, a paper plane lower right. A few loose four-pointed stars between them. At the bottom right a tall thin wooden ladder leans against nothing, reaching up to one unfinished constellation, with a small bucket of stars hanging from a rung. A few star balls are terracotta, one is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving on dark paper. Confident, slightly uneven warm ivory outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching for form. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm charcoal #1F1E1D, never pure black. Lines #FAF9F5. Fills only terracotta #D97757 and muted brown-peach #8A5A44, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #5CB8FF. No glow, no light beams, no gradients: light is drawn with short ink rays.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 3. Kelime Bahçesi (açık)

Aralıklı tekrar: sulanan kelime büyür. Referans: `referans-acik.png`. Dosya adı: `wp_03_kelime_bahcesi`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: Tall slender plants grow from terracotta pots standing along the bottom at different heights, on the left and the right side. Instead of flowers, their stems carry blank speech bubbles as blossoms and small blank cards as leaves. The plants show stages of growth: a bare pot with a tiny sprout, a young stem with one bud, a full tall plant. In the lower center a small watering can tips and drops a few big ink drops onto the sprout. Two loose bubble petals float upward. One bud is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 4. Kâğıt Gemi Yolu (açık)

Sınav gününe kadar küçük adımlar. Referans: `referans-acik.png`. Dosya adı: `wp_04_kagit_gemi_yolu`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: Seen gently from above, one narrow winding river drawn only with a few flowing ink lines curls from the bottom of the picture up to about 25% from the top, swinging wide to the left and to the right. Seven small folded paper boats sail along it, far apart. Small things stand on the banks: a stack of two books as a pier, a pencil as a signpost, a tiny bridge made of an open book, a few round bushes. At the far upper end of the river stands a small striped lighthouse with a little flag. Boats are terracotta, peach or only outlined, one boat is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 5. Kelime İpi (açık)

Asılı kelime kartları; uygulamanın kart destesi. Referans: `referans-acik.png`. Dosya adı: `wp_05_kelime_ipi`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: Four thin washing lines cross the picture at different slight angles, sagging naturally, with wide empty space between them. Blank word cards with one punched hole hang from wooden clothes pegs, swinging as if in a light wind, most of them near the left and right thirds. Here and there something funny hangs between the cards: one striped sock, one bookmark with a tassel, one pair of round glasses. Two small swallows sit on a line. One card has come loose and flies away. Cards are terracotta, peach or only outlined, one card is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 6. Balon Filosu (açık)

Kelime bilgisi yükseltir. Referans: `referans-acik.png`. Dosya adı: `wp_06_balon_filosu`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: Six small hot-air balloons float at different heights and sizes, alternating between the left and the right side. Their envelopes are shaped like speech bubbles, some striped, some plain. Instead of baskets they lift study things on thin ropes: a pile of three books, an open notebook, a pencil cup, a mug, a single blank card. A few tiny clouds made only of curled ink lines. Low at the bottom a small hill line with a mooring post and one loose rope. One of the smallest balloons is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 7. Fener ve Kâğıt Pervaneler (koyu)

Gece çalışması. Referans: `referans-koyu.png`. Dosya adı: `wp_07_fener_pervaneler`

```text
Dark phone wallpaper illustration for a vocabulary learning app.

SCENE: In the lower right third an old oil lantern with a terracotta flame stands on a stack of three books. Around ten moths made of folded blank cards circle toward it in wide loose spirals, coming from the upper left side; their flight paths are thin dotted lines. The nearer moths are larger and show hatching on the folds, the farther ones are tiny. In the lower left a closed fountain pen lies next to an empty ink bottle. Short ink rays around the lantern. One moth is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving on dark paper. Confident, slightly uneven warm ivory outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching for form. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm charcoal #1F1E1D, never pure black. Lines #FAF9F5. Fills only terracotta #D97757 and muted brown-peach #8A5A44, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #5CB8FF. No glow, no light beams, no gradients: light is drawn with short ink rays.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 8. Hafıza Atölyesi (açık)

FSRS: kelimeler makineye girer, kalıcı çıkar. Referans: `referans-acik.png`. Dosya adı: `wp_08_hafiza_atolyesi`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: A playful, impossible machine made of thin pipes runs along the left side, crosses once low through the picture and climbs the right side. Upper left: a wide funnel with a few blank speech bubbles falling in. On the way: two gears, a round gauge without any marks, a small glass jar half filled with tiny bubbles, a hand crank, a bell. Lower right: the pipe ends in a slot and neat blank cards slide out into a small wooden box. The pipes are thin and leave the middle almost empty. One gear is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 9. Kelime Denizi (koyu)

Ağla kelime toplamak. Referans: `referans-koyu.png`. Dosya adı: `wp_09_kelime_denizi`

```text
Dark phone wallpaper illustration for a vocabulary learning app.

SCENE: A calm night sea drawn with only a few long, thin, widely spaced wave lines in the lower half. A small empty wooden rowing boat with a lantern on a pole floats at the left, about 45% from the top. From the boat a wide fishing net hangs down in thin crossing lines toward the right. Around and inside the net swim about twelve fish whose bodies are blank speech bubbles with a little tail fin and one dot eye. In the lower right a big friendly whale is only half visible, drawn with long parallel hatching lines. Above the sea a thin crescent moon on the right side. One fish is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving on dark paper. Confident, slightly uneven warm ivory outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching for form. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm charcoal #1F1E1D, never pure black. Lines #FAF9F5. Fills only terracotta #D97757 and muted brown-peach #8A5A44, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #5CB8FF. No glow, no light beams, no gradients: light is drawn with short ink rays.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 10. Anahtarlar (koyu)

Her kelime bir kapı açar. Referans: `referans-koyu.png`. Dosya adı: `wp_10_anahtarlar`

```text
Dark phone wallpaper illustration for a vocabulary learning app.

SCENE: Around twelve old keys hang on thin strings of very different lengths that come down from 20% below the top edge, most of them near the left and right side. Every key is different, and their handles are shaped like small symbols: a speech bubble, an open book, a leaf, a star, a heart, a drop. Near the bottom, left of center, stands a small arched wooden door, slightly open, with short ink rays coming out and a few blank cards fluttering through the gap. At the lower right a round keyhole plate leans against two books. One key is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving on dark paper. Confident, slightly uneven warm ivory outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching for form. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm charcoal #1F1E1D, never pure black. Lines #FAF9F5. Fills only terracotta #D97757 and muted brown-peach #8A5A44, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #5CB8FF. No glow, no light beams, no gradients: light is drawn with short ink rays.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 11. Kelime Treni (açık)

Kelimeler yola çıkar. Referans: `referans-acik.png`. Dosya adı: `wp_11_kelime_treni`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: A small toy-like steam train travels along one thin, winding railway line that enters low on the left, curves through the lower half and leaves on the right side. The wagons are open books and small boxes filled with blank cards. The smoke from the chimney rises as about twelve blank speech bubbles, larger near the train and smaller as they drift up along the left side. On the right side, at mid height, a simple signal post and one tiny tree whose leaves are little bubbles. One wagon is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 12. Kitap Kasabası (açık)

Her kitap bir ev. Referans: `referans-acik.png`. Dosya adı: `wp_12_kitap_kasabasi`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: A tiny hillside village in the lower half where every house is a standing or half-open book: covers are roofs, small doors and round windows are cut into the pages. The houses climb in two loose groups, one on the left side and one on the right side, joined by one thin winding path with a few steps. Three chimneys give off small blank speech bubbles that float upward. A few tiny ink birds in the sky and one simple street lamp. One door is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 13. Posta Kuşları (açık)

Kelimeler kanatlanır. Referans: `referans-acik.png`. Dosya adı: `wp_13_posta_kuslari`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: Eight small birds folded from paper fly at different heights in one loose curve from the lower left to the upper right, each carrying something light on a thin thread: a blank card, a blank envelope, a small speech bubble, a tiny key, a leaf. Their flight paths are thin dotted lines. In the lower right stands a round-topped post box on a thin pole with its flap open and two blank envelopes sticking out. In the lower left a small stack of two books tied with string. One bird is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```

### 14. Kahve Buharı (açık)

Sabah tekrarı. Referans: `referans-acik.png`. Dosya adı: `wp_14_kahve_buhari`

```text
Light phone wallpaper illustration for a vocabulary learning app.

SCENE: In the lower left a round coffee mug stands on a stack of two closed books. Its steam rises as three thin curling ink lines that wander up along the left side and across to the right, and small blank speech bubbles hang on the lines like fruit, getting smaller as they climb. In the lower right lie a fountain pen, a small open notebook with empty pages and two blank cards. At mid height on the right side a simple round wall clock without numbers and without marks. One bubble is blue.

STYLE: Match the attached reference sheet exactly: same hand, same line, same colors. Use the sheet for style only: do not copy its objects or its grid. Draw one single continuous picture. Hand-inked editorial engraving. Confident, slightly uneven black ink outlines of clearly varying thickness, with short parallel hatching and a little cross-hatching only on the shadow side. Flat, solid color fills like a two-color print. Witty and simple objects, a little toy-like, each readable at a glance.
COLORS: background is one flat warm ivory #F9F9F7. Ink #1F1E1D. Fills only terracotta #D97757 and soft peach #EBC9B7, with rare warm grey #87867F. Exactly one small object in the whole picture is clear blue #1E6EF4. Unfilled areas stay the ivory of the background.

LAYOUT: vertical phone wallpaper, aspect ratio 9:16, highest resolution available. The top 20% is completely empty background. Keep every important object inside the middle 70% of the width; only loose ends may run off the left and right edges. The drawing is light and airy: at least 60% of the picture is empty background, spread evenly between the objects. Apart from thin lines, no object is wider than one third of the picture. Place the richest details in the left and right thirds, between 30% and 60% of the height, and keep the center column quiet, with small objects and thin lines only.

AVOID: text, letters, numbers, fake writing or scribbled lines that look like writing, logos, people, hands, human faces, watercolor, washes, sepia, paper texture, stains, photorealism, 3D render, soft shading, gradients, drop shadows, vignette, frame, border, signature, phone mockup, interface elements.
```
