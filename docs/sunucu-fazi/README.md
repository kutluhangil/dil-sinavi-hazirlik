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

1. [x] **Proje** `hafizamda-app` (Spark, faturalama kapalı), iOS ve Android uygulaması, Firestore `europe-west3` (silme koruması açık), erişim kuralları yayında. Kurallar değişirse: `cd firebase && npx firebase deploy --only firestore:rules --project hafizamda-app`.
2. [x] **Google** açık; onay ekranı yayında (In production). Ana sayfa, gizlilik ve koşullar adresleri ile `kutluhangil.dev` alanı girildi. [ ] Hesaplı yasal metinler siteye çıkınca Google Auth Platform, Branding, "Verify branding" yapılacak; o zamana kadar Google uygulama adını onaylı göstermez. Android imza SHA-1'leri: yükleme ve deneme anahtarı eklendi. [ ] Play imza anahtarının SHA-1'i, Play kaydı açılınca Project settings, Android uygulaması altına eklenecek; yoksa Play'den inen sürümde giriş çalışmaz.
3. [x] **Apple** açık; giriş için bu yeter. [ ] Hesap silinince Apple izninin geri alınması için Authentication, Sign-in method, Apple içinde Services ID ve "OAuth code flow" (Team ID, Key ID, .p8) dolmalı. Adımlar: [yapılacak.md](../../yapılacak.md), bölüm 6.
4. [x] `app/config/release.json` yazıldı (git dışı, örnek: `release.example.json`; değerler Firebase, Project settings altında). Google'ın ters istemci kimliği `Info.plist` içinde. Derleme: `--dart-define-from-file=config/release.json`.
5. Mağaza paketi mutlaka bu dosyayla derlenir; dosyasız derlemede giriş görünmez.
6. **KVKK madde 9:** ABD ve Almanya'ya aktarımın dayanağı (standart sözleşme ve Kurum bildirimi gibi) `aydinlatma.md` içine yazılmadan hesaplar yayına çıkmaz. Bu adım hukukçu ister.
   - Standart sözleşme metni değiştirilemez, iki tarafın da imzası gerekir ve son imzadan sonra 5 iş günü içinde Kurum'a bildirilir ([Kurum duyurusu](https://www.kvkk.gov.tr/Icerik/8170/Yurt-Disina-Kisisel-Veri-Aktariminda-Kullanilacak-Standart-Sozlesmelerde-Dikkat-Edilmesi-Gereken-Hususlara-Iliskin-Kamuoyu-Duyurusu)). Google'ın yayımladığı Firebase sözleşmeleri AB ve Birleşik Krallık içindir; Türkiye için hazır bir metin bulunamadı (25 Aralık 2026).
   - Hukukçuya sorulacak: Google bu sözleşmeyi bireysel geliştiriciyle imzalıyor mu, imzalamıyorsa hangi dayanak kullanılabilir?
   - Yol çıkmazsa seçenek: hesap ve yedeği Türkiye'deki ev sunucusuna taşımak. Uygulamada yalnız `firebase_cloud.dart` ve `config.dart` değişir; Cloudflare, Apple ve Google adımları yine sorulmalı.
7. Yasal metinleri ve gizlilik bildirimini değiştir, `web/build.py` içindeki `PAGES` listesine `aydinlatma` ekle, siteyi yayınla. App Store gizlilik yanıtları: E-posta, Kullanıcı kimliği, Oyun içeriği (ilerleme), Ad (yalnız Google'dan gelirse); hepsi kimliğe bağlı, yalnız uygulama işlevi, izleme yok.
8. Gerçek telefonda dene: giriş, pencereyi kapatma, çıkış, yeniden giriş, silme. Silmeden sonra iPhone'da Ayarlar, Apple Hesabı, Apple ile Giriş listesinde uygulama görünmemeli.

## Bekleyen bölümler

Lig, arkadaşlar, yapay zekâ açıklaması ve Premium paket indirme eski Supabase tasarımına göre yazıldı (`supabase/`) ve uygulamada kapalı. Açılacaksa Firebase Functions (Blaze planı, kart ister) ya da başka bir sunucu gerekir.
