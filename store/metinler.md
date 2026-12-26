# Mağaza metinleri (Türkçe, taslak)

| Alan | Metin | Sınır |
|---|---|---|
| Ad | Hafızamda: YDS YÖKDİL Kelime | 30 |
| Alt başlık (iOS) | Akademik İngilizce kelimeler | 30 |
| Kısa açıklama (Android) | YDS, YÖKDİL, TOEFL ve IELTS için akademik kelimeleri günde birkaç dakikada öğren | 80 |
| Anahtar kelimeler (iOS) | yds,yökdil,toefl,ielts,pte,etep,ingilizce,kelime,akademik,ezber,kart,tekrar | 100 |
| Kategori | Eğitim | |
| Destek adresi (iOS) | https://dil-sinavi.kutluhangil.dev/destek.html | |
| Gizlilik adresi | https://dil-sinavi.kutluhangil.dev/gizlilik.html | |
| Telif (iOS) | 2026 Kutluhan Gül | |

## Açıklama

Sınavın için gereken akademik kelimeleri kısa turlarla öğren.

Kartı sola kaydır: bilmiyorum, yeniden gelsin. Başka yöne kaydır: biliyorum. Uygulama "biliyorum" dediğin kelimeyi ara sıra sorar; böylece gerçekten bildiğinden emin olursun.

• 3.900 kelime; 3.000'den fazlası 2018-2026 YDS ve YDT sınavlarında geçti
• Kartta etiket: kelime kaç sınavda geçti, hangi dönem doğru cevaptı
• Her kelimede Türkçe anlam, okunuş, örnek cümle, çevirisi ve eş anlamlıları
• Boşluk doldurma ve yakın anlam sorularıyla prova
• 20 soruluk seviye testi: bildiklerin sona kalır
• Unutmadan hemen önce tekrar getiren aralıklı tekrar yöntemi (FSRS)
• Sınav tarihine göre plan, günlük hedef, seri, seviye ve ödüller
• Seni zorlayan kelimelerle ayrı tur
• Yedek al, yeni telefonunda geri yükle
• İstersen Apple veya Google ile gir: ilerlemen yedeklenir, yeni telefonunda kaldığın yerden sürer
• İnternetsiz çalışır, hesap şart değil, reklam ve izleme yok
• Özet: sınavdaki yerin, gelişim eğrin ve her sınav için öğrendiğin kelimeler
• Koyu görünüm, büyük yazı, ekran okuyucu ve katlanır telefon desteği

Bağımsız bir uygulamadır. ÖSYM, ETS, Pearson, British Council, IDP ve Cambridge ile bağlantısı yoktur; sınav adları sahiplerine aittir.

Google Play'de tek fark (Android'de Apple ile giriş yok): "İstersen Google ile gir: ilerlemen yedeklenir, yeni telefonunda kaldığın yerden sürer".

## İnceleme notu (App Review, Sign-in required kapalı)

The app works fully without an account: tap "Başla", then "Şimdilik atla". Signing in with Apple or Google is optional and only backs up the learning progress. Account deletion: Profil tab > Hesabımı sil (below the settings row). There are no purchases and no ads. The app is not affiliated with ÖSYM, ETS, Pearson, the British Council, IDP or Cambridge.

## Görseller

Mağaza ekran görüntüleri `store/ekranlar/` klasöründe, dosya adındaki sırayla yüklenir. Uygulamanın kendi ekranlarından çizilir; ekran değişince `store/ekran-al.sh` hepsini yeniler. Başlıklar `app/test/store_frame.dart` içinde.

| Klasör | Nereye | Ölçü |
|---|---|---|
| `appstore-iphone` | App Store, iPhone Dynamic Island (orta) | 1206 x 2622 |
| `appstore-ipad` | App Store, iPad 13 inç | 2752 x 2064 |
| `appstore-duo-dis`, `appstore-duo-ic` | App Store, iPhone Duo dış ve iç ekran | 1398 x 2034, 2007 x 2853 |
| `play-telefon` | Google Play, telefon | 1080 x 1920 |
| `play-katlanir-*` | Google Play, katlanır (toplam 8) | kare, 4:3 ve dış ekran |

`cd app && SHOTS_DIR=<var olan klasör> flutter test test/shots_test.dart` bütün ekranları çizer (`SHOTS_SERVER=1` lig, hesap ve Premium ekranlarını ekler).
Android ikonu: `play-icon-512.png`. Öne çıkan görsel: `play-feature-1024x500.png`. İkisini de `store/play-gorsel.sh` üretir: ikon uygulama ikonundan, kapak `play-kapak.html` dosyasından. Play'de ikon, kapak ve ekran görüntüleri "yapay zekâ ile oluşturuldu" diye etiketli; yeni görsel yüklenince etiket yeniden seçilir.
