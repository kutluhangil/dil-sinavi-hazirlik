# Hesaplar (Firebase)

**25 Aralık 2026 kararı:** Uygulama hesapla birlikte yayınlanacak; hesapsız ara sürüm çıkmayacak. Supabase'de ücretsiz yer kalmadığı için hesap ve yedek **Firebase**'de: Authentication (iPhone'da Apple ve Google, Android'de Google) ve Firestore (Frankfurt). Ücretsiz Spark planı yeter; kart gerekmez.

Kod hazır, anahtarsız derlemede kapalı. Bu klasördeki `gizlilik.md`, `kosullar.md`, `destek.md` ve `PrivacyInfo.xcprivacy`, hesaplar açıldığı sürümde `app/assets/legal/` ve `app/ios/Runner/` içindekilerin yerine geçer.

## Nasıl çalışır

- `app/lib/services/social.dart`: Apple ve Google'ın kendi giriş pencereleri. `firebase_cloud.dart`: oturum, eşitleme, silme.
- Yedek, kullanıcı başına tek belgedir (`users/{uid}`): sıkıştırılmış metin, `app/lib/data/cloud_copy.dart`. Bir eşitleme bir okuma ve en çok bir yazmadır; ücretsiz sınır günde 50.000 okuma, 20.000 yazma.
- Ad, not, fotoğraflar ve tek tek yanıtlar telefonda kalır.
- Silme: yeni onay istenir, Apple izni geri alınır, belge ve hata bildirimleri silinir, sonra hesap silinir.
- Erişim kuralları `firebase/firestore.rules`; sınama: `cd firebase/tests && npm ci && npm test` (Java 21).

## Açma sırası

1. Firebase projesi, iOS ve Android uygulaması (`app.dilsinavihazirlik`), Firestore `europe-west3`, kurallar: `firebase deploy --only firestore`.
2. Authentication, Sign-in method: **Google** aç. İstemci kimliklerini Firebase kendisi oluşturur. Android için imza SHA-1'leri: yükleme anahtarı, deneme anahtarı, Play imza anahtarı.
3. Authentication, Sign-in method: **Apple** aç. Services ID alanı ve "OAuth code flow" bölümü dolmalı: Services ID Apple Developer, Identifiers altında açılır; Team ID, Key ID ve .p8 içeriği Keys altında açılan "Sign in with Apple" anahtarından gelir. Bu olmadan giriş çalışır ama hesap silinince Apple izni geri alınamaz; Apple bunu ister.
4. `app/config/release.json` (örnek: `release.example.json`). iOS için Google'ın ters istemci kimliği `Info.plist` içinde `CFBundleURLTypes` olur. Derleme: `--dart-define-from-file=config/release.json`.
5. Google onay ekranı yayında olmalı (Audience, In production); yalnız e-posta ve profil istenir.
6. **KVKK madde 9:** ABD ve Almanya'ya aktarımın dayanağı (standart sözleşme ve Kurum bildirimi gibi) `aydinlatma.md` içine yazılmadan hesaplar yayına çıkmaz. Bu adım hukukçu ister.
7. Yasal metinleri ve gizlilik bildirimini değiştir, `web/build.py` içindeki `PAGES` listesine `aydinlatma` ekle, siteyi yayınla. App Store gizlilik yanıtları: E-posta, Kullanıcı kimliği, Oyun içeriği (ilerleme), Ad (yalnız Google'dan gelirse); hepsi kimliğe bağlı, yalnız uygulama işlevi, izleme yok.
8. Gerçek telefonda dene: giriş, pencereyi kapatma, çıkış, yeniden giriş, silme. Silmeden sonra iPhone'da Ayarlar, Apple Hesabı, Apple ile Giriş listesinde uygulama görünmemeli.

## Bekleyen bölümler

Lig, arkadaşlar, yapay zekâ açıklaması ve Premium paket indirme eski Supabase tasarımına göre yazıldı (`supabase/`) ve uygulamada kapalı. Açılacaksa Firebase Functions (Blaze planı, kart ister) ya da başka bir sunucu gerekir.
