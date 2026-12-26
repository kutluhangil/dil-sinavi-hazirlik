# Yapılacaklar (senin adımların)

Kodla çözülemeyen, hesap, onay veya gerçek telefon isteyen işler. Sırayla git; her bölüm bir sonrakini açar. Bitirdiğini `[x]` yap.

**Durum (26 Aralık 2026):** App Store'da 1.0.0 (2), Google Play kapalı testinde 1.0.1 (3) incelemede. Şimdi senden beklenen: Testers Community ödemesi (bölüm 8).

Apple ve Google ile giriş çalışıyor. Sunucu ve açık kalan hesap işleri: [docs/sunucu-fazi/README.md](docs/sunucu-fazi/README.md).

## 1. Hemen

- [ ] **Premium kelimeleri yedekle.** `content/premium/` klasörü yalnız bu Mac'te; GitHub'da bilerek yok. Bir diske veya özel bir depoya kopyala.
- [ ] **GitHub hesabında iki adımlı doğrulamayı aç.**
- [ ] **Depo ayarları** (github.com, depo, Settings):
  - Branches: `main` için koruma kuralı; `checks`, `app`, `android`, `ios` işleri zorunlu
  - Advanced Security: Private vulnerability reporting (Secret scanning ve Push protection açık)

## 2. Karar ver

- [x] **İsim:** Hafızamda: YDS YÖKDİL Kelime.
- [x] **Marka:** TÜRKPATENT araştırması yapıldı, "Hafızamda" adına kayıt çıkmadı (25 Aralık 2026).
- [x] **Uygulama kimliği:** `app.dilsinavihazirlik` kalıyor. Uygulamada görünmez; değişseydi telefondaki ilerleme silinir, App Group ve imza baştan kurulurdu.
- [x] **Hesap türü:** bireysel. Bireysel Google Play hesabında en az 12 kişiyle kesintisiz 14 gün kapalı test şartı var.
- [ ] **Fen ve sosyal setleri** (300 satır): ücretsiz eklensin mi, Premium'u mu beklesin? Şu an uygulamada yok.
- [x] **Destek e-postası:** destek@kutluhangil.dev (Cloudflare Email Routing kendi kutuna iletir).

## 3. Kelimeleri onaylat

- [x] 4.205 kelimenin tamamı uzman onayından geçti (25 Aralık 2026). Liste: `content/reviewed.txt` ve `content/premium/reviewed.txt`. Sonradan eklenen her yeni kelime ayrıca onay ister; kapı: `python3 content/build.py --release`.

## 4. Yasal metinler

- [x] `gizlilik.md`, `kosullar.md` ve `destek.md` dolduruldu: ad, destek e-postası, tarih. Adres yazılmadı; uygulama ücretsiz ve satış yok.
- [x] Metinler KVKK (madde 5, 9, 10, 11, 13) ve App Store kurallarına göre denetlenip tamamlandı. Avukat incelemesi yapılmadı; bu haliyle yayımlama kararı senin (25 Aralık 2026). Hesaplı sürüme geçirildi, aydınlatma metni sitede (26 Aralık 2026).
- [x] `python3 web/build.py --release` geçiyor, sayfalar yayında. Mağazaya yazılacak gizlilik adresi: https://dil-sinavi.kutluhangil.dev/gizlilik.html

## 5. Gerçek telefonda dene

- [x] Mac'te Xcode ve Android Studio kurulu.
- [x] iPhone'a kuruldu; ilk kurulumdan sonra kablo gerekmez, aynı Wi-Fi yeter.
- [ ] Şunları dene:
  - Bir tur bitir; uygulamayı kapatıp aç, ilerleme duruyor mu
  - Uçak modunda çalışıyor mu
  - İlk açılışta ve Profil'de telefonu eğ ve salla: kelimeler eğdiğin yöne kayıyor, sallayınca zıplıyor mu (simülatörde algılayıcı yok, yalnız gerçek telefonda görülür)
  - Ana ekrana widget ekle; bir tur çalışınca sayı değişiyor mu
  - Telaffuz sesi geliyor mu
  - Yedek al, başka bir telefonda geri yükle (dosya seçici gerçek cihazda hiç denenmedi)
  - Günlük hatırlatmayı birkaç dakika sonraya kur, geliyor mu
  - Koyu görünüm, en büyük yazı boyutu, VoiceOver veya TalkBack
  - Katlanır telefonda aç, kapat, tur ortasında katla
  - Eski veya ucuz bir Android'de akıcı mı
- [ ] 5-8 kişiye kullandır, takıldıkları yeri not al.

## 6. Mağaza hesapları ve imza

- [x] [Apple Developer Program](https://developer.apple.com/programs/) (hesap mevcut)
- [x] [Google Play Console](https://play.google.com/console/signup) (hesap mevcut)
- [x] **Android imza anahtarı** oluşturuldu: `~/.android/keys/dil-sinavi-hazirlik/upload-keystore.jks`; parola `app/android/key.properties` içinde.
- [x] **Anahtar yedeği:** `~/Downloads/Mobile Applications/Hafızamda/Anahtarlar/` ve ev sunucusu (26 Aralık 2026). Kimseyle paylaşma, GitHub'a koyma.
- [x] **iOS imzası:** geliştirme sertifikası ve iPhone kaydı tamam; uygulama gerçek telefonda çalışıyor.
- [x] **Apple ile giriş anahtarı** sunucuda, Apple kabul ediyor (2026-12-26). Dosya yeniden indirilemez; kopyası Anahtarlar klasöründe ve ev sunucusunda.
- [x] **Giriş (iPhone):** Apple ve Google ile giriş çalışıyor (26 Aralık 2026).
- [ ] **Silme denemesi (iPhone):** Apple ile girip hesabı sil; Ayarlar, adın, Apple ile Giriş Yap listesinde Hafızamda kalmamalı.
- [x] **Paid Apps sözleşmesi** kabul edildi, App Store kaydı açıldı (26 Aralık 2026).
- [ ] **KVKK:** kayıtlar Türkiye'deki sunucuda. Hukukçuya kalan soru: bağlantının Cloudflare'den geçmesi ve Apple/Google ile giriş için hangi dayanak yazılmalı; [docs/sunucu-fazi/README.md](docs/sunucu-fazi/README.md), madde 5.
- [ ] **Google "trader" beyanı:** 1 Şubat 2027'ye kadar Play Console, Account details, About you bölümünde ver. Gelir elde ediyorsan trader sayılabilirsin; o zaman adresin ve telefonun Play'de görünür.

## 7. Mağaza sayfaları

- [x] App Store: ad, açıklama, anahtar kelimeler, adresler, ekran görüntüleri, yaş anketi (13+), gizlilik yanıtları, fiyat ve ülke girildi (26 Aralık 2026).
- [x] App Store: 1.0.0 (2) incelemeye gönderildi (26 Aralık 2026, 12:07). Onaylanınca kendiliğinden yayına girer.
- [x] Google Play: ad, açıklama, ikon, kapak, ekran görüntüleri, veri beyanı, yaş anketi girildi (26 Aralık 2026).

## 8. Test ve yayın

- [ ] Karar (26 Aralık 2026): App Store'da yalnız Türkiye, ücretsiz; incelemeye geçici rozetli yapı 2 (iPhone ve iPad) gider, kalan 8 rozet sonraki güncellemede.
- [x] TestFlight: telefonda denendi, sorunsuz (26 Aralık 2026).
- [x] Play kapalı testi: 1.0.1 (3) incelemeye gönderildi, test edenler grubu eklendi (26 Aralık 2026).
- [ ] **Google onaylayınca:** Testers Community'de ödemeyi yap, testi başlat. Bağlantı: https://play.google.com/apps/testing/app.dilsinavihazirlik
- [ ] 14 gün boyunca test eden sayısı 12'nin altına düşmesin; sonra Play Console'dan üretim başvurusu.
- [ ] Hataları bana ilet, düzelteyim.
- [ ] Yayınla: Android'de %5 ile başla, iOS'ta aşamalı yayını seç.
