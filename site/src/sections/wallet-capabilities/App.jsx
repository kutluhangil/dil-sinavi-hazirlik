const capabilities = [
  ['FSRS Akıllı Tekrar', 'Bilimsel unutma eğrisini modelleyen FSRS-6 algoritması, her kelimeyi tam unutmaya yakın olduğun anda karşına çıkarır. Boşa zaman harcamadan kalıcı öğrenme sağlar.'],
  ['3.000+ Çıkmış Kelime', '8 sınav için 3.900 kelimenin 3.000’den fazlası 2018–2026 YDS ve YDT sınavlarında geçti. Kartın altındaki etiket kaç sınavda çıktığını, bilinen sorularda hangi dönem doğru cevap olduğunu gösterir.'],
  ['İngiliz İngilizcesi Telaffuz', 'Her kelime kartı ve örnek cümle için cihaz içi net seslendirme desteği. Sadece gözünle değil kulağınla da çalışarak sınavdaki dinleme ve okuma hızını artır.'],
  ['Telefonunu Salla, Kelimeler Oynasın', 'Öğrendiğin kelimeler profilinin tepesinden dökülür; telefonu eğince kayar, sallayınca zıplar. 14 çizim arka plan, 10 uygulama ikonu ve ana ekran widget’ıyla tarzını seç.'],
  ['Başarımlar & Seri', '12 animasyonlu başarım rozeti, günlük çalışma serisi ve seviyelerle motivasyonunu diri tut.'],
  ['Çevrimdışı & Tam Gizlilik', 'İnternet bağlantısı olmadan tüm kartlar, oyunlar ve sınav provaları elinin altında. Reklam yok, üçüncü parti izleme yok; tek dokunuşla yedek al veya verilerini sil.'],
];

export default function App() {
  return <main>
    <section className="wallet-capabilities" id="yetenekler" aria-label="Uygulama yetenekleri">
      <div className="section-container">
        <div className="capabilities-grid">
          {capabilities.map(([title, description]) => <div className="capability" key={title}>
            <h5>{title}</h5>
            <p>{description}</p>
          </div>)}
        </div>
      </div>
    </section>
  </main>;
}
