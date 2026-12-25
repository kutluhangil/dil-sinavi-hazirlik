# Yapılacaklar (senin adımların)

Kodla çözülemeyen, hesap, onay veya gerçek telefon isteyen işler. Sırayla git; her bölüm bir sonrakini açar. Bitirdiğini `[x]` yap.

Sunucu, hesap, lig ve Premium burada yok; sonraki faz. Bkz. [docs/sunucu-fazi/README.md](docs/sunucu-fazi/README.md).

## 1. Hemen

- [ ] **Premium kelimeleri yedekle.** `content/premium/` klasörü yalnız bu Mac'te; GitHub'da bilerek yok. Bir diske veya özel bir depoya kopyala.
- [ ] **GitHub hesabında iki adımlı doğrulamayı aç.**
- [ ] **Depo ayarları** (github.com, depo, Settings):
  - Branches: `main` için koruma kuralı; `checks`, `app`, `android`, `ios` işleri zorunlu
  - Advanced Security: Private vulnerability reporting (Secret scanning ve Push protection açık)

## 2. Karar ver

- [ ] **İsim:** [TÜRKPATENT](https://www.turkpatent.gov.tr) marka araştırmasında "Dil Sınavı Hazırlık" ara. Ad tanımlayıcı olduğu için koruması zayıf olabilir; şüphede marka vekiline sor.
- [ ] **Uygulama kimliği:** `app.dilsinavihazirlik`. İlk mağaza yüklemesinden sonra **değiştirilemez**. Değişecekse şimdi söyle.
- [ ] **Hesap türü:** bireysel mi, şirket mi? Bireysel Google Play hesabında en az 12 kişiyle kesintisiz 14 gün kapalı test şartı var.
- [ ] **Fen ve sosyal setleri** (300 satır): ücretsiz eklensin mi, Premium'u mu beklesin? Şu an uygulamada yok.
- [ ] **Destek e-postası:** herkese görünecek. Kişisel adresin yerine ayrı bir adres aç.

## 3. Kelimeleri onaylat

- [x] 4.205 kelimenin tamamı uzman onayından geçti (25 Aralık 2026). Liste: `content/reviewed.txt` ve `content/premium/reviewed.txt`. Sonradan eklenen her yeni kelime ayrıca onay ister; kapı: `python3 content/build.py --release`.

## 4. Yasal metinler

- [ ] `app/assets/legal/` içindeki boşlukları doldur:

| Dosya | Eksik |
|---|---|
| `gizlilik.md` | Tarih, destek e-postası |
| `kosullar.md` | Tarih, satıcı adı ve adresi, destek e-postası |
| `destek.md` | Destek e-postası |

- [ ] Metinleri bir hukukçuya göster, sonra "Taslak" satırlarını sil. `aydinlatma.md` sunucu fazında gerekecek, şimdi dokunma.
- [ ] Kontrol: `python3 web/build.py --release` hata vermemeli.
- [ ] Bana "siteyi yayınla" de. Mağazaya yazılacak gizlilik adresi: https://dil-sinavi.kutluhangil.dev/gizlilik.html

## 5. Gerçek telefonda dene

- [x] Mac'te Xcode ve Android Studio kurulu.
- [ ] Telefonu bağla: `cd /Volumes/ProjectClaude/dil-sinavi-hazirlik/app && flutter run --release`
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
- [ ] **iOS imzası:** Xcode, Settings, Accounts altında Apple hesabınla giriş yap, sonra `app/ios/Runner.xcworkspace` dosyasını aç. Takım projede ayarlı; App Group (`group.app.dilsinavihazirlik`) kendiliğinden kaydolur.

## 7. Mağaza sayfaları

- [ ] Ad, açıklama, anahtar kelimeler: [store/metinler.md](store/metinler.md) dosyasından kopyala, bir kez oku.
- [ ] İkon ve öne çıkan görsel hazır: `store/` klasörü.
- [ ] Ekran görüntüleri hazır: `store/ekranlar/`. Bir kez bak, dosya sırasıyla yükle.
- [ ] Veri beyanı, yaş anketi, içerik derecelendirmesi: yanıtlar [docs/yayin.md](docs/yayin.md) içinde.

## 8. Test ve yayın

- [ ] TestFlight (iOS) ve Play kapalı testi (Android). Bireysel hesapta 20 kişi davet et, 12'nin altına düşmesin.
- [ ] Hataları bana ilet, düzelteyim.
- [ ] Yayınla: Android'de %5 ile başla, iOS'ta aşamalı yayını seç.
