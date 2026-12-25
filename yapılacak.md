# Yapılacaklar (senin adımların)

Kodla çözülemeyen, hesap, onay veya gerçek telefon isteyen işler. Sırayla git; her bölüm bir sonrakini açar. Bitirdiğini `[x]` yap.

**Sıra:** önce App Store. Android işleri iOS yayına girdikten sonra.

Apple ve Google ile giriş kodda hazır, sunucusu bekliyor. Adımlar: [docs/sunucu-fazi/README.md](docs/sunucu-fazi/README.md).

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
- [ ] **Hesap türü:** bireysel mi, şirket mi? Bireysel Google Play hesabında en az 12 kişiyle kesintisiz 14 gün kapalı test şartı var.
- [ ] **Fen ve sosyal setleri** (300 satır): ücretsiz eklensin mi, Premium'u mu beklesin? Şu an uygulamada yok.
- [x] **Destek e-postası:** destek@kutluhangil.dev (Cloudflare Email Routing kendi kutuna iletir).

## 3. Kelimeleri onaylat

- [x] 4.205 kelimenin tamamı uzman onayından geçti (25 Aralık 2026). Liste: `content/reviewed.txt` ve `content/premium/reviewed.txt`. Sonradan eklenen her yeni kelime ayrıca onay ister; kapı: `python3 content/build.py --release`.

## 4. Yasal metinler

- [x] `gizlilik.md`, `kosullar.md` ve `destek.md` dolduruldu: ad, destek e-postası, tarih. Adres yazılmadı; uygulama ücretsiz ve satış yok.
- [x] Metinler KVKK (madde 5, 9, 10, 11, 13) ve App Store kurallarına göre denetlenip tamamlandı. Avukat incelemesi yapılmadı; bu haliyle yayımlama kararı senin (25 Aralık 2026). `aydinlatma.md` sunucu fazında gerekecek, şimdi dokunma.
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
- [ ] **Anahtarı yedekle:** iki dosyayı da şifre yöneticine koy. Kimseyle paylaşma, GitHub'a koyma.
- [x] **iOS imzası:** geliştirme sertifikası ve iPhone kaydı tamam; uygulama gerçek telefonda çalışıyor.
- [ ] **Apple ile giriş anahtarı** (hesap silinince Apple izninin geri alınması için; Apple bunu ister):
  1. [Identifiers](https://developer.apple.com/account/resources/identifiers/list/serviceId): artı, Services IDs, ad `Hafizamda`, kimlik `app.dilsinavihazirlik.signin`, kaydet. Aç, Sign in with Apple'ı işaretle, Configure: Primary App ID `app.dilsinavihazirlik`, Domain `hafizamda-app.firebaseapp.com`, Return URL `https://hafizamda-app.firebaseapp.com/__/auth/handler`.
  2. [Keys](https://developer.apple.com/account/resources/authkeys/list): artı, ad `Hafizamda Sign in`, Sign in with Apple'ı işaretle, Configure'da aynı App ID'yi seç, Register, Download. Dosya yalnız bir kez iner; şifre yöneticine koy.
  3. [Firebase, Sign-in method](https://console.firebase.google.com/project/hafizamda-app/authentication/providers), Apple: Services ID, Team ID `524A9HK5YP`, Key ID ve .p8 dosyasının içini yapıştır, Save. Anahtarı sohbete yazma.
- [ ] **Giriş denemesi (iPhone):** Apple ile gir, çıkış yap, yeniden gir (ilerleme gelmeli), hesabı sil. Aynısını Google ile yap.
- [ ] **KVKK yurt dışına aktarım:** hesap verisi ABD ve Almanya'da işlenir. Madde 9 dayanağı için hukukçu gerekir; [docs/sunucu-fazi/README.md](docs/sunucu-fazi/README.md), madde 6.
- [ ] **Google "trader" beyanı:** 1 Şubat 2027'ye kadar Play Console, Account details, About you bölümünde ver. Gelir elde ediyorsan trader sayılabilirsin; o zaman adresin ve telefonun Play'de görünür.

## 7. Mağaza sayfaları

- [ ] Ad, açıklama, anahtar kelimeler: [store/metinler.md](store/metinler.md) dosyasından kopyala, bir kez oku.
- [ ] İkon ve öne çıkan görsel hazır: `store/` klasörü.
- [ ] Ekran görüntüleri hazır: `store/ekranlar/`. Bir kez bak, dosya sırasıyla yükle.
- [ ] Veri beyanı, yaş anketi, içerik derecelendirmesi: yanıtlar [docs/yayin.md](docs/yayin.md) içinde.

## 8. Test ve yayın

- [ ] TestFlight (iOS) ve Play kapalı testi (Android). Bireysel hesapta 20 kişi davet et, 12'nin altına düşmesin.
- [ ] Hataları bana ilet, düzelteyim.
- [ ] Yayınla: Android'de %5 ile başla, iOS'ta aşamalı yayını seç.
