const capabilities = [
  ['FSRS Akıllı Tekrar', 'Bilimsel unutma eğrisini modelleyen FSRS v4.5 algoritması, her kelimeyi tam unutmaya yakın olduğun anda karşına çıkarır. Boşa zaman harcamadan kalıcı öğrenme sağlar.'],
  ['8 Sınav, 1.900 Kelime', 'YDS, YÖKDİL Sağlık, Fen, Sosyal, e-TEP, TOEFL iBT, PTE Academic ve IELTS Academic için özenle seçilmiş, IPA telaffuzlu ve örnek cümleli akademik kelime havuzu.'],
  ['İngiliz İngilizcesi Telaffuz', 'Her kelime kartı ve örnek cümle için cihaz içi net seslendirme desteği. Sadece gözünle değil kulağınla da çalışarak sınavdaki dinleme ve okuma hızını artır.'],
  ['3D Uzamsal Tasarım & Bokeh', 'Telefonunun hareketine duyarlı 3D paralaks derinlik, 10 sanatsal çizim arka plan teması ve iOS tarzı bokeh buğulama kontrolüyle çalışma alanını kişiselleştir.'],
  ['Başarımlar & Haftalık Lig', '12 animasyonlu başarım rozeti, günlük çalışma serisi, rastgele takma adla güvenli haftalık lig ve 8 haneli arkadaş davet kodlarıyla motivasyonunu diri tut.'],
  ['Çevrimdışı & Tam Gizlilik', 'İnternet bağlantısı olmadan tüm kartlar, oyunlar ve sınav provaları elinin altında. Reklam yok, üçüncü parti izleme yok; tek dokunuşla JSON yedek al veya hesabını sil.'],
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
