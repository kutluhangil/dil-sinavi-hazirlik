# Sunucu fazı

**Hesaplar hazırlanıyor** (25 Aralık 2026 kararı): iPhone'da Apple ve Google, Android'de Google ile giriş; Ayarlar'da çıkış ve hesap silme. Kod hazır, anahtarsız derlemede kapalı. Lig, yapay zekâ açıklaması, e-posta kodu ve Premium ayrı anahtarlarla kapalı kalır.

Bu klasördeki `gizlilik.md`, `kosullar.md`, `destek.md` ve `PrivacyInfo.xcprivacy`, hesaplar açıldığı sürümde `app/assets/legal/` ve `app/ios/Runner/` içindekilerin yerine geçer. Yalnız hesapları anlatırlar; lig veya Premium açılırsa önce eklenmeleri gerekir.

## Hesapları açma sırası

1. **Supabase projesi** (Frankfurt). Eski `dil-sinavi-hazirlik` projesi bağlı hesaplarda görünmüyor; yenisi gerekiyor.
2. `supabase/migrations/` sırayla, sonra `supabase/seed.sql`. Security ve Performance Advisor uyarılarına bak. `SECURITY DEFINER` uyarısı `league_table`, `submit_reviews`, `my_days`, `roll_nickname`, `delete_account`, `my_friend_code`, `roll_friend_code`, `add_friend`, `remove_friend`, `friends_table`, `consume_ai_quota`, `save_word_ai_note` için bilinçlidir.
3. **Apple:** App ID `app.dilsinavihazirlik` için Sign in with Apple açık olmalı (`Runner.entitlements` içinde; Xcode otomatik imzada kendisi açar). Supabase, Auth, Providers, Apple: Client IDs = `app.dilsinavihazirlik`. Yerel pencere kullanıldığı için Services ID ve gizli anahtar gerekmez.
4. **Apple izninin geri alınması:** Apple Developer, Keys altında "Sign in with Apple" anahtarı oluştur. Supabase, Edge Functions, Secrets: `APPLE_TEAM_ID`, `APPLE_KEY_ID`, `APPLE_CLIENT_ID` (`app.dilsinavihazirlik`), `APPLE_PRIVATE_KEY` (.p8 dosyasının içi). Sonra `delete-account` işlevini kur. Apple, hesap silinince iznin de geri alınmasını ister.
5. **Google:** Google Cloud, Google Auth Platform'da üç istemci: Web, iOS (`app.dilsinavihazirlik`), Android (`app.dilsinavihazirlik` ve imza SHA-1'leri: yükleme anahtarı, Play imza anahtarı, deneme anahtarı). Onay ekranını yayına al, yalnız `email` ve `profile`. Supabase, Auth, Providers, Google: Client IDs = önce Web, sonra iOS.
6. `app/config/release.json` (hepsi herkese açık değerlerdir): `SUPABASE_URL`, `SUPABASE_KEY` (`sb_publishable_...`), `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`. iOS için Google'ın ters istemci kimliğini `Info.plist` içine `CFBundleURLTypes` olarak ekle. Derleme: `--dart-define-from-file=config/release.json`.
7. **KVKK madde 9:** Almanya'ya aktarımın dayanağı (standart sözleşme ve Kurum bildirimi gibi) `aydinlatma.md` içine yazılmadan hesaplar yayına çıkmaz. Bu adım hukukçu ister.
8. Yasal metinleri ve gizlilik bildirimini değiştir, `web/build.py` içindeki `PAGES` listesine `aydinlatma` ekle, siteyi yayınla, App Store gizlilik yanıtlarını güncelle: E-posta, Kullanıcı kimliği, Oyun içeriği (ilerleme); hepsi kimliğe bağlı, yalnız uygulama işlevi, izleme yok.
9. Gerçek telefonda dene: giriş, pencereyi kapatma, çıkış, yeniden giriş, silme. Silmeden sonra iPhone'da Ayarlar, Apple Hesabı, Apple ile Giriş listesinde uygulama görünmemeli.

## Sonra açılabilecekler

- **Lig ve arkadaşlar:** `LEAGUE=true`. **Yapay zekâ açıklaması:** `AI=true`, `ai-explain` işlevi ve `AI_API_URL`, `AI_API_KEY`, `AI_MODEL` sırları.
- **E-posta kodu:** `EMAIL_CODE=true`; e-posta şablonunda `{{ .Token }}`, kendi SMTP hizmeti, CAPTCHA ve hız sınırları.
- **Premium:** `RC_IOS_KEY`, `RC_ANDROID_KEY`; `revenuecat-webhook` işlevi (JWT kapalı, en az 32 karakterlik `REVENUECAT_WEBHOOK_SECRET`), RevenueCat'te `premium` hakkı, anonim giriş, `content/premium/seed.sql`.
- Yük testi: `SUPABASE_URL=... SUPABASE_KEY=... TEST_JWT=... k6 run supabase/tests/load.k6.js` (hedef p95 < 100 ms).
