# Sunucu fazı

**Bekliyor.** 23 Aralık 2026 kararı: Supabase şimdilik bağlanmıyor.

Bu klasördeki yasal metinler ve gizlilik bildirimi, hesap ve Premium açıldığında `app/assets/legal/` ile `app/ios/Runner/PrivacyInfo.xcprivacy` yerine geçecek taslaklardır.

## Supabase'deki durum

`dil-sinavi-hazirlik` projesi (Frankfurt, ücretsiz plan) karar öncesinde açıldı ve yalnız `0001_init.sql` uygulandı. İçinde veri yok, uygulama ona bağlı değil. Kullanılmayacaksa Supabase panelinden durdurulabilir veya silinebilir.

## Sıra gelince

1. `0002_sync_league_account.sql` ve `0003_friends_ai.sql` dosyalarını çalıştır (ya da `supabase/scripts/deploy.sh` betiğini kullan).
2. `supabase/seed.sql` ve depoda olmayan `content/premium/seed.sql` dosyalarını yükle. Onaysız kelimeler taslak kalır ve görünmez.
3. Authentication: anonim girişi aç, e-posta şablonuna `{{ .Token }}` koy, kendi SMTP hizmetini bağla, CAPTCHA ve hız sınırlarını aç. OAuth sağlayıcıları:
   - Redirect URL: `app.dilsinavihazirlik://login-callback`
   - **Apple** (iOS): Apple Developer'da Sign in with Apple etkinleştir, Bundle ID `app.dilsinavihazirlik` ve Services ID bilgilerini Supabase Auth -> Providers -> Apple altına gir.
   - **Google** (iOS + Android): Google Cloud Console'da OAuth Client ID (Web + iOS + Android SHA-1) oluşturup Supabase Auth -> Providers -> Google altına gir.
4. Edge Function'ları kur: `revenuecat-webhook` (JWT kapalı, en az 32 karakterlik `REVENUECAT_WEBHOOK_SECRET`) ve `ai-explain` (`AI_API_URL`, `AI_API_KEY`, `AI_MODEL` sırlarıyla).
5. RevenueCat'te `premium` hakkını, aylık ve yıllık ürünleri tanımla.
6. Security ve Performance Advisor uyarılarını incele. `SECURITY DEFINER` uyarısı `league_table`, `submit_reviews`, `my_days`, `roll_nickname`, `delete_account`, `my_friend_code`, `roll_friend_code`, `add_friend`, `remove_friend`, `friends_table`, `consume_ai_quota`, `save_word_ai_note` için bilinçlidir.
7. Yük testi: `SUPABASE_URL=... SUPABASE_KEY=... TEST_JWT=... k6 run supabase/tests/load.k6.js` (hedef p95 < 100 ms).
8. Uygulamayı anahtarlarla derle: `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=sb_publishable_... --dart-define=RC_IOS_KEY=... --dart-define=RC_ANDROID_KEY=...`. Lig, Arkadaşlar, Hesap, Yapay zekâ açıklaması ve Premium kendiliğinden görünür.
9. Yasal metinleri, gizlilik bildirimini ve mağaza veri beyanlarını değiştir.
