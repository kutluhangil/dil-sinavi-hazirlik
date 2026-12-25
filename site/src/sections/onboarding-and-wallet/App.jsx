import {useEffect,useState} from 'react';

const exams = [
  ['📘', 'YDS', '3.400+ kelime', '#2563eb'],
  ['🩺', 'YÖKDİL Sağlık', '3.300+ kelime', '#0d9488'],
  ['⚗️', 'YÖKDİL Fen', '3.100+ kelime', '#0284c7'],
  ['🏛️', 'YÖKDİL Sosyal', '3.100+ kelime', '#7c3aed'],
  ['🎓', 'e-TEP', '3.400+ kelime', '#ea580c'],
  ['🌐', 'TOEFL iBT', '1.000+ kelime', '#059669'],
  ['📝', 'PTE Academic', '1.000+ kelime', '#1c1c1a'],
  ['🇬🇧', 'IELTS', '1.000+ kelime', '#e11d48'],
];

const words = [
  ['M', 'mitigate', 'hafifletmek', 'Kalıcı', '+21 gün', '#2563eb'],
  ['U', 'ubiquitous', 'her yerde olan', 'Pekişiyor', '+7 gün', '#7c3aed'],
  ['S', 'substantiate', 'kanıtlamak', 'Pekişiyor', '+5 gün', '#059669'],
  ['E', 'exacerbate', 'kötüleştirmek', 'Zayıf', 'Bugün', '#ea580c'],
  ['C', 'corroborate', 'doğrulamak', 'Yeni', 'Yeni', '#d97706'],
  ['P', 'pragmatic', 'gerçekçi', 'Kalıcı', '+30 gün', '#0284c7'],
];

function Phone({children}) {
  return (
    <div className="phone">
      <img className="frame" src="https://assets.21st.dev/42nd/studio/2777743a4ba180922f777b6cce11f4cd89297a18eee40ea76a0a2c437c3fc0de/assets/phone.png" alt="" />
      <div className="screen">
        <div className="status"><span>9:41</span><span>▥ ᴖ ▰</span></div>
        <div className="island" />
        {children}
      </div>
    </div>
  );
}

function Onboarding({active, elapsed}) {
  const step2 = active && elapsed > 0.7 && elapsed < 2.5;
  return (
    <>
      <div className="toolbar"><span>{step2 ? '‹' : '×'}</span><span>ⓘ</span></div>
      <div className={'wallet-stack ' + (step2 ? 'importing' : '')}>
        <i /><i /><i><b /><em /></i>
        {step2 && <div className="import-arrow">↓</div>}
      </div>
      <div className="sheet">
        <h3>Saniyeler İçinde Başla</h3>
        <p>{step2 ? 'Hesap açmana gerek yok. Yedeğin varsa geri yükle, yoksa hemen başla.' : 'Sınavını, günlük kelime hedefini ve çalışma temponu seç.'}</p>
        <div className="import-option">
          <b>{step2 ? '📁' : '🎯'}</b>
          <div>
            {step2 ? 'Yedekten Geri Yükle' : 'Sınav & Hedef Seç'}
            <small>{step2 ? 'Eski telefonundaki ilerlemen dosyadan gelir.' : 'YDS, YÖKDİL, TOEFL, PTE veya IELTS hedefini belirle.'}</small>
          </div>
          <span>⋮</span>
        </div>
        <div className="import-option">
          <b>{step2 ? '✓' : '▶'}</b>
          <div>{step2 ? 'Seviye Testi' : 'İnteraktif Tanıtım Turu'}</div>
        </div>
      </div>
      {active && <div className="touch onboarding-touch" />}
    </>
  );
}

function Mission({active, elapsed}) {
  return (
    <>
      <div className="toolbar"><span>⚙</span><strong>Sınavlar</strong><span>ⓘ</span></div>
      <div className="wallet-heading">Sınav Setlerin <span>8 set</span></div>
      <div className="wallet-grid">
        {exams.map(([icon, name, count, color], i) => (
          <div key={name} className={'wallet ' + (i === 0 ? 'selected' : '') + (active && elapsed > 2 && elapsed < 3 && i === 4 ? ' lifted' : '')} style={{background: color}}>
            <b>{icon}</b><span className="dots">•••</span>
            <div>{name}<small>{count}</small></div>
          </div>
        ))}
      </div>
      {active && <div className="touch mission-touch" />}
    </>
  );
}

function WordList({active, elapsed}) {
  let editing = active && elapsed > 1.1 && elapsed < 5;
  let order = editing && elapsed > 3 ? [2, 0, 3, 1, 4, 5] : [0, 1, 2, 3, 4, 5];
  return (
    <>
      <div className={'token-title ' + (editing ? 'faded' : '')}><b>★</b><strong>Kişisel Liste</strong><span>⛶</span></div>
      <div className="token-tabs">
        {editing ? <><span>⇵ Öncelik</span><b>Tamam</b></> : <><span>Kelimeler　<span className="muted">Zayıf</span></span><strong>3.900 ⋮</strong></>}
      </div>
      <div className="tokens">
        {words.map(([icon, word, tr, status, next, color], i) => (
          <div key={word} className={'token ' + (editing && i < 3 ? 'highlight' : '')} style={{transform: `translateY(${(order.indexOf(i) - i) * 32}px)`}}>
            <b className="coin" style={{background: color, fontSize:'9px', fontWeight:700}}>{icon}</b>
            <div>{word}<small>{tr}</small></div>
            <div className="value">{status}<small className={i < 3 ? 'positive' : ''}>{next}</small></div>
            {editing && <span className={'check ' + (i < 3 ? 'checked' : '')}>{i < 3 ? '✓' : ''}</span>}
          </div>
        ))}
      </div>
      {active && <div className="touch token-touch" />}
    </>
  );
}

function Icon({index}) {
  return <span className="label-icon">{index === 0 ? '★' : index === 1 ? <span className="grid-icon">▪▪<br/>▪▪<br/>▪</span> : <span className="stack-icon">▱</span>}</span>;
}

export default function App() {
  const [clock, setClock] = useState(0);
  useEffect(() => {
    let start = performance.now();
    let id = setInterval(() => setClock((performance.now() - start) / 1000), 50);
    return () => clearInterval(id);
  }, []);
  let t = clock % 13.15;
  let index = t < 3.4 ? 0 : t < 7.216667 ? 1 : 2;
  let elapsed = t - (index === 0 ? 0 : index === 1 ? 3.4 : 7.216667);

  return (
    <main>
      <section id="sinav-setleri">
        <h1><span>Zahmetsiz başlangıç.</span>Ustaca planlama.</h1>
        <div className="columns">
          {['Hızlı Kurulum', '8 Sınav Seti', 'Kişisel Listeler'].map((name, i) => (
            <div className={'demo ' + (index === i ? 'active' : '')} key={name} style={{'--accent': ['#00c842', '#ffb719', '#ff4c06'][i]}}>
              <div className="panel">
                <div className="phone-crop">
                  <Phone>
                    {i === 0 ? <Onboarding active={index === i} elapsed={elapsed} /> : i === 1 ? <Mission active={index === i} elapsed={elapsed} /> : <WordList active={index === i} elapsed={elapsed} />}
                  </Phone>
                </div>
              </div>
              <div className="label"><Icon index={i} /><span>{name}</span></div>
            </div>
          ))}
        </div>
      </section>
    </main>
  );
}
