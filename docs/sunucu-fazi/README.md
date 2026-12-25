# Hesaplar (ev sunucusu)

**25 Aralık 2026 kararı:** Uygulama hesapla birlikte yayınlanacak; hesapsız ara sürüm çıkmayacak. Hesap ve yedek, Türkiye'deki ev sunucusunda (`macmini-server`) kendi küçük servisimizde durur: `https://hafizamda-api.kutluhangil.dev`. Önce Firebase seçilmişti; veriyi ABD ve Almanya'ya aktarmanın KVKK dayanağı bulunamadığı için aynı gün vazgeçildi.

Uygulama anahtarsız derlemede hesapsızdır. Bu klasördeki `gizlilik.md`, `kosullar.md`, `destek.md` ve `PrivacyInfo.xcprivacy`, hesaplar açıldığı sürümde `app/assets/legal/` ve `app/ios/Runner/` içindekilerin yerine geçer.

## Nasıl çalışır

- **Uygulama:** `app/lib/services/social.dart` Apple ve Google'ın kendi giriş pencerelerini açar. `server_cloud.dart` oturumu, eşitlemeyi ve silmeyi yapar. Oturum anahtarı telefonun anahtarlığında durur.
- **Sunucu:** `server/`, Node 24, dış paket yok. `tokens.mjs` Apple ve Google kimlik belgesini imzasıyla doğrular, `store.mjs` tek SQLite dosyasını tutar, `app.mjs` yolları ve sınırları koyar.
- **Yedek:** kullanıcı başına tek sıkıştırılmış metin (`app/lib/data/cloud_copy.dart`). Sunucu içini okumaz. Bir telefon ancak son hâli gördüyse üzerine yazabilir; araya başka telefon girdiyse baştan birleştirir.
- **Sunucuda duranlar:** Apple/Google hesap numarası, e-postanın özeti (adresin kendisi değil), oturum anahtarının özeti ve son kullanım günü, yedek, kelime hata bildirimleri. IP adresi yazılmaz; istek sayacı için en çok 10 dakika bellekte kalır.
- **Telefonda kalanlar:** e-posta adresinin kendisi, ad, not, fotoğraflar ve tek tek yanıtlar.
- **Silme:** yeni onay istenir, Apple izni geri alınır, kullanıcıya ait her satır silinir.
- **Günlük yedek:** `/srv/data/backups/hafizamda/`, 14 gün. Yedekten dönülürse o arada silinen hesaplar geri gelir; dönüşten sonra yeniden silinmeleri gerekir.

## İşletme

| İş | Komut (Mac'te) |
|---|---|
| Sınama | `node --test server/server.test.mjs` |
| Yayınlama | `server/deploy.sh` |
| Günlük | `docker --context macmini logs hafizamda-api-api-1` |
| E-postayla silme isteği | `server/admin.mjs` başındaki iki komut |

Git dışındaki dosyalar: `server/tunnel.env` (tünel anahtarı) ve `server/AuthKey_….p8` (Apple anahtarı). Ev interneti ya da elektriği kesilirse uygulama çalışmaya devam eder; yalnız giriş ve eşitleme bekler.

## Açma sırası

1. [x] **Sunucu** yayında, dışarıdan sahte kimlikle denendi.
2. [x] **Google:** istemci kimlikleri `hafizamda-app` adlı Google Cloud projesinde, onay ekranı yayında. Bu proje silinmemeli. [ ] Hesaplı yasal metinler siteye çıkınca Google Auth Platform, Branding, "Verify branding" yapılacak. [ ] Play imza anahtarının SHA-1'i, Play kaydı açılınca projeye eklenecek; yoksa Play'den inen sürümde giriş çalışmaz.
3. [x] **Apple** girişi açık, anahtar oluşturuldu. [ ] Anahtar dosyası `server/` klasörüne konup `server/deploy.sh` çalışacak; o zamana kadar hesap silinir ama Apple izni geri alınmaz. Services ID gerekmez.
4. [x] `app/config/release.json` yazıldı (git dışı, örnek: `release.example.json`). Google'ın ters istemci kimliği `Info.plist` içinde. Mağaza paketi mutlaka `--dart-define-from-file=config/release.json` ile derlenir; dosyasız derlemede giriş görünmez.
5. [ ] **KVKK madde 9:** kayıtlar Türkiye'de durur. Yine de bağlantı Cloudflare üzerinden geçer (şifreleme orada açılıp yeniden kurulur) ve kimliği Apple ya da Google doğrular; bu şirketler yurt dışındadır. Hukukçuya sorulacak: yalnız iletim ve giriş için hangi dayanak yazılmalı, VERBİS kaydı gerekir mi? Yanıt `aydinlatma.md` içindeki boş yere yazılır.
6. [ ] Yasal metinleri ve gizlilik bildirimini değiştir, `web/build.py` içindeki `PAGES` listesine `aydinlatma` ekle, siteyi yayınla. App Store gizlilik yanıtları: E-posta, Kullanıcı kimliği, Oyun içeriği (ilerleme); hepsi kimliğe bağlı, yalnız uygulama işlevi, izleme yok.
7. [ ] Gerçek telefonda dene: giriş, pencereyi kapatma, çıkış, yeniden giriş, silme. Silmeden sonra iPhone'da Ayarlar, Apple Hesabı, Apple ile Giriş listesinde uygulama görünmemeli.

## Bekleyen bölümler

Lig, arkadaşlar, yapay zekâ açıklaması ve Premium paket indirme eski Supabase tasarımına göre yazıldı (`supabase/`) ve uygulamada kapalı. Açılacaksa `server/` içine taşınması gerekir.
