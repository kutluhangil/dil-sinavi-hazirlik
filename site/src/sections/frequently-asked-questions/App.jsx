import {useState} from 'react';

const questions = [
  'Hafızamda ücretsiz mi?',
  'İnternet olmadan çevrimdışı çalışabilir miyim?',
  'Hangi sınav setleri ve kaç kelime bulunuyor?',
  'Kelimeler gerçekten sınavlarda çıkmış mı?',
  'FSRS akıllı tekrar algoritması nasıl çalışır?',
  'Verilerim güvende mi, silebilir miyim?',
];

const answers = [
  <>Evet, temel kelime kartları, FSRS akıllı tekrar, eşleştirme oyunu, 10 soruluk sınav provası, başarımlar ve 3D arka planlar reklamsız olarak sunulur. Detaylar için <a href="/destek.html">Yardım &amp; Destek</a> sayfamıza göz atabilirsin.</>,
  <>Evet. Uygulama çevrimdışı öncelikli tasarlandı; 3.900 kelime, telaffuzlar, sınav provaları ve tüm ilerlemen internet bağlantısı olmadan cihazında sorunsuz çalışır.</>,
  <>Uygulamada YDS, YÖKDİL Sağlık, YÖKDİL Fen, YÖKDİL Sosyal, e-TEP, TOEFL iBT, PTE Academic ve IELTS Academic olmak üzere 8 farklı sınav seti ve toplam 3.900 kelime yer alır.</>,
  <>3.000’den fazlası evet: 2018–2026 arasındaki 28 YDS ve YDT sınavında geçtiler. “Çıkmış soru · YDS 2021/2” etiketi, kelimenin o dönem bir kelime sorusunun doğru cevabı olduğunu gösterir. TOEFL, IELTS, PTE ve e-TEP geçmiş sorularını yayımlamadığı için bu sınavlara özel etiket yok. Soruların metni uygulamada bulunmaz; örnek cümleler özgündür. Ayrıntı: <a href="/kaynaklar.html">Kaynaklar</a>.</>,
  <>FSRS-6 (Free Spaced Repetition Scheduler), her kelimeye verdiğin yanıta göre kişisel hafıza kararlılığını hesaplar. Bildiğin kelimeleri giderek uzayan aralıklarda, zorlandıklarını ise unutmadan hemen önce karşına getirir.</>,
  <>Evet. Reklam ve üçüncü parti izleme bulunmaz. İlerlemeni istediğin an JSON olarak yedekleyebilir veya uygulama ayarlarından tüm verilerini kalıcı olarak silebilirsin. Hesap isteğe bağlı: açmazsan verilerin yalnız telefonunda durur; Apple veya Google ile girersen ilerlemen Türkiye’deki sunucumuza yedeklenir ve hesabını istediğin an uygulamadan silebilirsin. Ayrıntılar <a href="/gizlilik.html">Gizlilik Politikası</a>’nda.</>,
];

export default function App() {
  const [open, setOpen] = useState(0);
  const toggle = i => setOpen(v => v === i ? null : i);
  return (
    <main className="demo-root">
      <div className="inner">
        <section className="faq" id="sss" aria-labelledby="faq-title">
          <h1 id="faq-title">Sıkça Sorulan Sorular</h1>
          <div className="right">
            <div className="accordion">
              {questions.map((q, i) => (
                <div className={`item ${open === i ? 'open' : ''}`} key={q}>
                  <button className="toggle" aria-label={q} aria-expanded={open === i} aria-controls={`answer-${i}`} onClick={() => toggle(i)}>
                    <span className="horizontal" /><span className="vertical" />
                  </button>
                  <div className="content">
                    <h4 onClick={() => toggle(i)}>{q}</h4>
                    <div id={`answer-${i}`} className="answer-collapse" inert={open !== i ? true : undefined}>
                      <div className="answer"><p>{answers[i]}</p></div>
                    </div>
                  </div>
                </div>
              ))}
            </div>
            <a className="more" href="/destek.html">
              <span>Tüm Destek Konuları <svg width="18" height="15" viewBox="0 0 18 15" fill="none"><path fillRule="evenodd" clipRule="evenodd" d="M9.94417 0.373474L17.2534 7.49997L9.94417 14.6265L8.7225 13.3735L13.8492 8.37497H0L0 6.62497L13.8492 6.62497L8.7225 1.62647L9.94417 0.373474Z" fill="currentColor"/></svg></span>
            </a>
          </div>
        </section>
      </div>
    </main>
  );
}
