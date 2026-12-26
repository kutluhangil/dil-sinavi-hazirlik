# Yayın adımları

Mağaza kurallarının kaynaklı listesi: [PLAN.md, bölüm 12](../PLAN.md#12-mağaza-şartları). Başvurudan hemen önce yeniden kontrol et.

## Bir kez

1. **Kelimeler:** Bugünkü kelimelerin hepsi onaylı. Yeni kelime uzman onayından sonra `content/reviewed.txt` dosyasına (Premium ise `content/premium/reviewed.txt`) yazılır. Kapı: `python3 content/build.py --release`.
2. **Metinler:** `app/assets/legal/` içindeki metinler tamam. Uygulama veya site yeni bir veri işlerse ya da dış sunucuya bağlanırsa önce `gizlilik.md` güncellenir. Kapı: `python3 web/build.py --release`.
3. **Web:** `python3 web/build.py --release && site/deploy/deploy-server.sh`. Adres: https://dil-sinavi.kutluhangil.dev
4. **GitHub:** `main` için dal koruması, secret scanning, push protection ve private vulnerability reporting aç.
5. **Android imzası:** Yükleme anahtarı `~/.android/keys/dil-sinavi-hazirlik/upload-keystore.jks`, ayarı `app/android/key.properties`; ikisi de git dışında. Yedekleri: `~/Downloads/Mobile Applications/Hafızamda/Anahtarlar/` ve sunucuda `/srv/data/backups/hafizamda-anahtarlar/`. Kaybolursa Play Console'da yükleme anahtarını sıfırlaman gerekir.
6. **iOS imzası:** `app/ios/Runner.xcworkspace` dosyasını Xcode'da aç. Takım (`524A9HK5YP`) projede ayarlı; Xcode, Settings, Accounts altında Apple hesabınla giriş yapman yeter.

## Her sürüm

1. `app/pubspec.yaml` içinde sürümü ve yapı numarasını artır.
2. Mağaza paketini `--dart-define-from-file=config/release.json` ile derle; dosyasız derlemede giriş görünmez. Yayın kapısını koş: `./app/tool/release.sh --release` (içerik/hukuk onayı öncesi dahili deneme için `--draft`).
3. Gerçek cihazda dene: bir tur, uçak modu, bildirim, ses, koyu görünüm, en büyük yazı, VoiceOver veya TalkBack, katlama ve açma, ana ekran widget'ı.
4. `flutter run --profile` ile kare sürelerini PLAN.md bölüm 9 hedefleriyle karşılaştır.
5. Android'de kademeli (%5 → %20 → %50 → %100), iOS'ta 7 günlük aşamalı yayınla.
6. iOS ana ekran widget'ı: `DailyWidget` hedefi ve `group.app.dilsinavihazirlik` App Group projede ayarlı; widget'ı gerçek telefonda dene.

## Mağaza beyanları (hesaplı ilk sürüm)

| Soru | Yanıt |
|---|---|
| Toplanan veri (bizim) | E-posta, kullanıcı kimliği, oyun içeriği (ilerleme), diğer kullanıcı içeriği (bildirilen kelime hataları). Kimliğe bağlı, amaç: uygulama işlevi |
| Toplanan veri (Google giriş paketi, kendi `PrivacyInfo` dosyasına göre) | Ad, e-posta, telefon, yaklaşık konum: uygulama işlevi. Kullanıcı kimliği, diğer veriler: uygulama işlevi ve analiz. Cihaz kimliği, diğer kullanım verisi: analiz. Hepsi kimliğe bağlı, izleme yok |
| Play veri güvenliği | Ad (saklanmaz), e-posta, kullanıcı kimliği, diğer kullanıcı içeriği, diğer işlemler; hepsi uygulama işlevi, paylaşım yok. App Store'daki konum, telefon, cihaz kimliği ve kullanım verisi yazılmadı; onlar Google'ın iPhone giriş paketinden gelir |
| İzleme, reklam | Yok |
| Hesap | İsteğe bağlı; uygulama içinden silinir. Play'in istediği silme adresi: destek sayfası |
| Uygulama içi satın alma | Yok |
| Şifreleme | Yalnız muaf kullanım (`ITSAppUsesNonExemptEncryption` false) |
| Hedef kitle | 13+; 18 yaş altı hesabı veli izniyle açar |

Yasal metinler ve `PrivacyInfo.xcprivacy` hesaplı sürüme göre (26 Aralık 2026).

## Yayın rehberi ve Apple giriş belgesiyle karşılaştırma (25 Aralık 2026)

| Madde | Durum |
|---|---|
| Paket adı, sürüm ve yapı numarası, ikonlar | Hazır |
| Android imzası ve `.aab` | Hazır |
| İzinler | iOS'ta izin metni isteyen özellik yok; Android'de internet, bildirim ve yeniden başlatma |
| Ekran görüntüleri | Hazır. Rehberdeki ölçüler eski; Apple artık orta boy Dynamic Island (1206 x 2622) ve iPad 13 inç istiyor. İlk sürüm iPhone (Duo dahil) ve iPad; Mac ve Vision Pro kapalı (26 Aralık 2026 kararı) |
| Ad, açıklama, anahtar kelime, destek, gizlilik, telif, inceleme notu | Hazır: [metinler.md](../store/metinler.md) |
| Apple ile giriş: neden gerektiği yazılı, atlanabilir, düğme sistemden, Google ile aynı boyda | Hazır |
| Hangi hesapla girildiği görünür, çıkış ve silme var | Hazır |
| Silmede Apple izninin geri alınması | Anahtar sunucuda, Apple kabul ediyor; gerçek hesapla denenecek |
| Dağıtım sertifikası, imzalı paket | Hazır: `app/tool/appstore.sh`; `--upload` App Store Connect'e yükler |
| App Store kaydı, yapı 2 (1.0.0), metinler, görseller, App Privacy yanıtları, yaş anketi (13+), ülke (yalnız Türkiye), fiyat (ücretsiz) | Girildi (26 Aralık 2026). İçerik hakları ve gizlilik yanıtları kesinleşti. 1.0.0 (2) aynı gün incelemeye gönderildi; onaylanınca kendiliğinden yayına girer |
| Play kaydı, mağaza sayfası, veri güvenliği, yaş derecesi (Tüm yaşlar), hedef kitle (13+) | Girildi (26 Aralık 2026) |
| Play kapalı testi | 1.0.1 (3) incelemeye gönderildi (26 Aralık 2026). Test bütün ülkelere açık; test edenler `testers-community@googlegroups.com` grubu. 12 kişi 14 gün kesintisiz kalınca üretim başvurusu yapılır |
| Play üretim sürümü | Yapılmadı. Yalnız Türkiye, ücretsiz; ayrıca onay ister |
| Banka hesabı, abonelik | Gerekmez; uygulama ücretsiz |
