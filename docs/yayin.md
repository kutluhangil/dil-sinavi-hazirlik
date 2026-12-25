# Yayın adımları

Mağaza kurallarının kaynaklı listesi: [PLAN.md, bölüm 12](../PLAN.md#12-mağaza-şartları). Başvurudan hemen önce yeniden kontrol et.

## Bir kez

1. **Kelimeler:** Bugünkü kelimelerin hepsi onaylı. Yeni kelime uzman onayından sonra `content/reviewed.txt` dosyasına (Premium ise `content/premium/reviewed.txt`) yazılır. Kapı: `python3 content/build.py --release`.
2. **Metinler:** `app/assets/legal/` içindeki metinler tamam. Uygulama veya site yeni bir veri işlerse ya da dış sunucuya bağlanırsa önce `gizlilik.md` güncellenir. Kapı: `python3 web/build.py --release`.
3. **Web:** `python3 web/build.py --release && site/deploy/deploy-server.sh`. Adres: https://dil-sinavi.kutluhangil.dev
4. **GitHub:** `main` için dal koruması, secret scanning, push protection ve private vulnerability reporting aç.
5. **Android imzası:** Yükleme anahtarı `~/.android/keys/dil-sinavi-hazirlik/upload-keystore.jks`, ayarı `app/android/key.properties`; ikisi de git dışında. Şifre yöneticisine yedekle. Kaybolursa Play Console'da yükleme anahtarını sıfırlaman gerekir.
6. **iOS imzası:** `app/ios/Runner.xcworkspace` dosyasını Xcode'da aç. Takım (`524A9HK5YP`) projede ayarlı; Xcode, Settings, Accounts altında Apple hesabınla giriş yapman yeter.

## Her sürüm

1. `app/pubspec.yaml` içinde sürümü ve yapı numarasını artır.
2. Mağaza paketini `--dart-define-from-file=config/release.json` ile derle; dosyasız derlemede giriş görünmez. Yayın kapısını koş: `./app/tool/release.sh --release` (içerik/hukuk onayı öncesi dahili deneme için `--draft`).
3. Gerçek cihazda dene: bir tur, uçak modu, bildirim, ses, koyu görünüm, en büyük yazı, VoiceOver veya TalkBack, katlama ve açma, ana ekran widget'ı.
4. `flutter run --profile` ile kare sürelerini PLAN.md bölüm 9 hedefleriyle karşılaştır.
5. Android'de kademeli (%5 → %20 → %50 → %100), iOS'ta 7 günlük aşamalı yayınla.
6. iOS ana ekran widget'ı: `DailyWidget` hedefi ve `group.app.dilsinavihazirlik` App Group projede ayarlı; widget'ı gerçek telefonda dene.

## Mağaza beyanları (sunucusuz sürüm)

| Soru | Yanıt |
|---|---|
| Toplanan veri | Yok |
| İzleme, reklam | Yok |
| Hesap | Yok |
| Uygulama içi satın alma | Yok |
| Şifreleme | Yalnız muaf kullanım (`ITSAppUsesNonExemptEncryption` false) |
| Hedef kitle | 18+ |

Hesaplar açılınca bu tablo değişir: [sunucu-fazi/README.md](sunucu-fazi/README.md), madde 7. Uygulama paketinde Firebase ve RevenueCat kitaplıkları bulunur ama anahtarsız derlemede başlatılmaz. Mağaza formunu doldururken kitaplıkların kendi bildirimlerini de kontrol et.
