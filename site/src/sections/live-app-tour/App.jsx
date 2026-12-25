import {useEffect, useState} from 'react';

const CHAPTERS = [
  {
    id: 'intro',
    short: 'Açılış',
    icon: '✦',
    title: 'Word Pop Açılışı',
    subtitle: 'Her açılışta akademik kelimeler ritmik vurguyla ekrana gelir.',
    heading: 'Uygulamayı açtığın an ritmi yakala.',
    desc: 'Sana Learn × Word Pop Captions stilindeki açılış ekranı, YDS ve TOEFL kelimelerini canlı vurgu animasyonuyla karşına getirir.',
    hints: ['Kelimelerin anlık geçişini izle', '“Başla” butonuna basıp günlük plana geç'],
  },
  {
    id: 'today',
    short: 'Bugün',
    icon: '⌂',
    title: 'Bugün Planı',
    subtitle: 'Günlük hedef halkası, seri takibi ve tek dokunuşla çalışma.',
    heading: 'Günün hedefi tek bakışta elinin altında.',
    desc: 'FSRS algoritması bugün tekrar etmen gereken kelimeleri hazırlar. Kart çalıştıkça ortadaki halka ve seri sayacın canlı olarak dolar.',
    hints: ['“Devam Et” ile kelime kartlarına geç', 'Alt sekme çubuğundan dilediğin ekrana atla'],
  },
  {
    id: 'cards',
    short: 'Kartlar',
    icon: '⧉',
    title: 'Kelime Kartı · FSRS',
    subtitle: 'Telaffuz dinle, kartı çevir ve Biliyorum / Bilmiyorum ile ilerle.',
    heading: 'Dokun, dinle, çevir ve hafızana kilitle.',
    desc: 'Her kartta İngiliz İngilizcesi telaffuz, IPA okunuş, örnek cümle ve Türkçe çeviri yer alır. Kelimenin altındaki etiket, geçmiş sınavlarda çıkıp çıkmadığını söyler. Yanıtına göre sıradaki tekrar günü otomatik hesaplanır.',
    hints: ['Hoparlöre basıp gerçek telaffuzu dinle', '“Anlamını Göster” deyip Biliyorum / Bilmiyorum seç'],
  },
  {
    id: 'match',
    short: 'Eşleştir',
    icon: '⊞',
    title: 'Eşleştirme Oyunu',
    subtitle: 'İngilizce kelimeleri Türkçe anlamlarıyla hızlıca eşleştir.',
    heading: 'Refleksini zamanlı eşleştirme ile hızlandır.',
    desc: 'Kart çalışmasına kısa bir mola ver: sol sütundan kelimeyi, sağ sütundan doğru anlamını seçerek tüm çiftleri hatasız tamamla.',
    hints: ['Soldan bir İngilizce kelime seç', 'Sağdan doğru Türkçe karşılığına dokun'],
  },
  {
    id: 'exam',
    short: 'Sınav',
    icon: '✓',
    title: 'Sınav Provası',
    subtitle: 'YDS / YÖKDİL tarzı boşluk doldurma sorusu çöz.',
    heading: 'Öğrendiklerini sınav tarzı cümlelerde sına.',
    desc: '10 soruluk sınav provası, öğrendiğin kelimeleri akademik boşluk doldurma cümleleriyle ölçer ve yanlışlarını Zayıf Kelimeler’e ekler.',
    hints: ['Doğru şıkkı seçip anlık geri bildirimi gör', '“Sonraki Soru” ile yeni soruya geç'],
  },
  {
    id: 'summary',
    short: 'Özet',
    icon: '◔',
    title: 'Özet & Başarımlar',
    subtitle: '7 günlük grafik, kelime hazinesi ve başarım kutlamaları.',
    heading: 'Gelişimini izle, başarımları kutla.',
    desc: 'Kalıcı, pekişen ve yeni kelime dağılımını 7 günlük grafikle gör; yeni bir seri veya hedef tamamladığında animasyonlu rozet kutlaması açılır.',
    hints: ['“Başarım Kutlamasını Dene” butonuna bas', 'Kalıcı ve pekişen kelime çubuklarını incele'],
  },
  {
    id: 'wallpaper',
    short: '3D Tema',
    icon: '◐',
    title: '3D Arka Plan & Bokeh',
    subtitle: '14 sanatsal çizim duvar kâğıdı, bokeh ve 3D uzamsal hareket.',
    heading: 'Telefonu eğdikçe nefes alan sanatsal arka planlar.',
    desc: 'İmleci telefonun üzerinde gezdirerek 3D paralaks derinliğini test et; Orijinal / Bokeh Buğulu ve 6 farklı gravür çizimi arasında anında geçiş yap.',
    hints: ['İmleci telefonun üstünde gezdirip 3D eğimi izle', 'Farklı gravür çizimi seç ve Bokeh kaydırıcısını oynat'],
  },
];

const CARDS = [
  { word: 'mitigate', ipa: '/ˈmɪtɪɡeɪt/', past: 'Çıkmış kelime · 6 sınavda', pos: 'fiil', tr: 'hafifletmek, azaltmak', en: 'Wearing masks helped to mitigate the spread of the virus in crowded clinics.', enTr: 'Maske takmak, kalabalık kliniklerde virüsün yayılmasını azaltmaya yardımcı oldu.', next: '+21 gün' },
  { word: 'evident', ipa: '/ˈevɪdənt/', past: 'Çıkmış soru · YDS 2021/2', pos: 'sıfat', tr: 'açık, belli, aşikâr', en: 'It was evident from his face that he was exhausted.', enTr: 'Bitkin olduğu yüzünden belliydi.', next: '+14 gün' },
  { word: 'curtail', ipa: '/kɜːˈteɪl/', past: 'Çıkmış soru · YDS 2022/2', pos: 'fiil', tr: 'kısmak, kesintiye uğratmak', en: 'Budget cuts forced the museum to curtail its evening opening hours.', enTr: 'Bütçe kesintileri müzeyi akşam açılış saatlerini kısmaya zorladı.', next: '+7 gün' },
  { word: 'prevalence', ipa: '/ˈprevələns/', past: 'Çıkmış soru · YDS 2021/1', pos: 'isim', tr: 'yaygınlık, prevalans', en: 'The prevalence of type 2 diabetes rises steadily with age.', enTr: 'Tip 2 diyabetin yaygınlığı yaşla birlikte giderek artar.', next: '+18 gün' },
  { word: 'drastically', ipa: '/ˈdræstɪkli/', past: 'Çıkmış soru · YDS 2021/2', pos: 'zarf', tr: 'büyük ölçüde, sert biçimde', en: 'The new law drastically cut the number of accidents.', enTr: 'Yeni yasa kaza sayısını büyük ölçüde düşürdü.', next: '+12 gün' },
];

const MATCH_PAIRS = [
  { id: 'm1', en: 'mitigate', tr: 'hafifletmek' },
  { id: 'm2', en: 'ubiquitous', tr: 'her yerde olan' },
  { id: 'm3', en: 'corroborate', tr: 'doğrulamak' },
  { id: 'm4', en: 'scarcity', tr: 'kıtlık, azlık' },
];

const MATCH_RIGHT_ORDER = [2, 0, 3, 1];

const EXAM_QS = [
  {
    prompt: 'Early intervention can significantly ____ the long-term risks of chronic disease.',
    tr: 'Erken müdahale kronik hastalığın uzun vadeli risklerini önemli ölçüde hafifletebilir.',
    options: ['mitigate', 'exacerbate', 'speculate'],
    right: 0,
  },
  {
    prompt: 'Independent laboratory findings ____ the researchers’ initial theory.',
    tr: 'Bağımsız laboratuvar bulguları araştırmacıların ilk teorisini doğruluyor.',
    options: ['undermine', 'corroborate', 'neglect'],
    right: 1,
  },
  {
    prompt: 'Water ____ has forced farmers to adopt drip irrigation systems.',
    tr: 'Su kıtlığı çiftçileri damla sulama sistemlerini benimsemeye zorladı.',
    options: ['abundance', 'clarity', 'scarcity'],
    right: 2,
  },
];

const WALLPAPERS = [
  { id: 'book', name: 'Konuşan Kitap', src: '/wallpapers/wp_01_konusan_kitap.jpg', dark: false },
  { id: 'stars', name: 'Kelime Takımyıldızı', src: '/wallpapers/wp_02_kelime_takimyildizi.jpg', dark: true },
  { id: 'garden', name: 'Kelime Bahçesi', src: '/wallpapers/wp_03_kelime_bahcesi.jpg', dark: false },
  { id: 'lantern', name: 'Fener ve Pervaneler', src: '/wallpapers/wp_07_fener_pervaneler.jpg', dark: true },
  { id: 'train', name: 'Kelime Treni', src: '/wallpapers/wp_11_kelime_treni.jpg', dark: false },
  { id: 'birds', name: 'Posta Kuşları', src: '/wallpapers/wp_13_posta_kuslari.jpg', dark: false },
];

const POP_SENTENCES = [
  ['mitigate', '—', 'hafifletmek'],
  ['ubiquitous', '—', 'her yerde olan'],
  ['corroborate', '—', 'doğrulamak'],
];

const AUTO_MS = 6800;

export default function App() {
  const [chapter, setChapter] = useState(0);
  const [playing, setPlaying] = useState(true);
  const [progress, setProgress] = useState(0);
  const [os, setOs] = useState('ios');
  const [darkUi, setDarkUi] = useState(false);

  // Interactive app state
  const [popStep, setPopStep] = useState(0);
  const [dailyDone, setDailyDone] = useState(18);
  const [xp, setXp] = useState(140);
  const [cardIdx, setCardIdx] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [starred, setStarred] = useState({ mitigate: true });

  // Matching game state
  const [pickLeft, setPickLeft] = useState(null);
  const [matched, setMatched] = useState([]);
  const [wrongShake, setWrongShake] = useState(null);

  // Exam question state
  const [qIdx, setQIdx] = useState(0);
  const [pickedOpt, setPickedOpt] = useState(null);

  // Achievement toast
  const [toast, setToast] = useState(false);

  // Wallpaper + 3D tilt state
  const [wpIdx, setWpIdx] = useState(0);
  const [bokeh, setBokeh] = useState(0);
  const [tilt, setTilt] = useState({ x: 0, y: 0 });

  const pauseTour = () => setPlaying(false);

  // Auto-advance chapters when playing
  useEffect(() => {
    if (!playing) return;
    const start = performance.now();
    const id = setInterval(() => {
      const pct = ((performance.now() - start) / AUTO_MS) * 100;
      if (pct >= 100) {
        setChapter(c => (c + 1) % CHAPTERS.length);
        setProgress(0);
      } else {
        setProgress(pct);
      }
    }, 80);
    return () => clearInterval(id);
  }, [playing, chapter]);

  // Word pop captions ticker in Chapter 0
  useEffect(() => {
    const id = setInterval(() => setPopStep(s => (s + 1) % (POP_SENTENCES.length * 3)), 750);
    return () => clearInterval(id);
  }, []);

  // Auto-dismiss achievement toast
  useEffect(() => {
    if (!toast) return;
    const id = setTimeout(() => setToast(false), 3200);
    return () => clearTimeout(id);
  }, [toast]);

  const activeWp = WALLPAPERS[wpIdx];
  const effectiveDark = darkUi || activeWp.dark;
  const ch = CHAPTERS[chapter];
  const card = CARDS[cardIdx];
  const question = EXAM_QS[qIdx];

  function goChapter(idx) {
    setChapter((idx + CHAPTERS.length) % CHAPTERS.length);
    setProgress(0);
  }

  function speakWord(word) {
    pauseTour();
    try {
      if ('speechSynthesis' in window) {
        window.speechSynthesis.cancel();
        const u = new SpeechSynthesisUtterance(word);
        u.lang = 'en-GB';
        u.rate = 0.92;
        window.speechSynthesis.speak(u);
      }
    } catch (_) {}
  }

  function answerCard(known) {
    pauseTour();
    if (known) {
      setDailyDone(d => Math.min(30, d + 1));
      setXp(v => v + 15);
    } else {
      setXp(v => v + 5);
    }
    setFlipped(false);
    setCardIdx(i => (i + 1) % CARDS.length);
  }

  function pickMatchRight(pairId) {
    pauseTour();
    if (!pickLeft || matched.includes(pairId)) return;
    if (pickLeft === pairId) {
      const next = [...matched, pairId];
      setMatched(next);
      setPickLeft(null);
      setXp(v => v + 20);
      if (next.length === MATCH_PAIRS.length) setToast(true);
    } else {
      setWrongShake(pairId);
      setTimeout(() => setWrongShake(null), 320);
    }
  }

  function handlePhoneMove(e) {
    const rect = e.currentTarget.getBoundingClientRect();
    const nx = ((e.clientX - rect.left) / rect.width - 0.5) * 2;
    const ny = ((e.clientY - rect.top) / rect.height - 0.5) * 2;
    setTilt({ x: Math.max(-1, Math.min(1, nx)), y: Math.max(-1, Math.min(1, ny)) });
  }

  const ringPct = Math.round((dailyDone / 30) * 100);
  const ringOffset = 251.2 - (251.2 * ringPct) / 100;
  const activeTab = chapter === 1 ? 'today' : chapter === 2 || chapter === 3 || chapter === 4 ? 'cards' : chapter === 5 ? 'summary' : 'profile';

  const popRow = Math.floor(popStep / 3);
  const popWordIdx = popStep % 3;

  return (
    <section id="canli-tur" aria-labelledby="tour-heading">
      <div className="tour-wrap">
        <header className="tour-head">
          <div>
            <p className="tour-eyebrow">— 01 — CANLI TUR</p>
            <h1 id="tour-heading" className="tour-title">Uygulamayı <em>canlı</em> dene.</h1>
          </div>
          <p className="tour-sub">
            Bu ekran gerçek uygulamanın birebir etkileşimli kopyası. Bölümler kendiliğinden ilerler; içindeki her şeye tıklayabilirsin.
          </p>
        </header>

        <div className={'tour-stage' + (effectiveDark ? ' dark-stage' : '')}>
          {/* Left Context Guide */}
          <div className="stage-aside">
            <div style={{display:'flex',alignItems:'center',gap:'8px',flexWrap:'wrap'}}>
              <span className="chapter-pill">
                <span>{ch.icon}</span>
                <span>{ch.title} · {chapter + 1} / {CHAPTERS.length}</span>
              </span>
              <div className="seg-group" role="group" aria-label="Cihaz görünümü" style={{boxShadow:'none',padding:'3px'}}>
                <button type="button" className={'seg-btn' + (os === 'ios' ? ' active' : '')} style={{padding:'5px 11px',fontSize:'12px',display:'inline-flex',alignItems:'center',gap:'5px'}} onClick={() => setOs('ios')}>
                  <svg width="11" height="13" viewBox="0 0 16 20" fill="currentColor" aria-hidden="true"><path d="M13.36 10.64c.02-1.55.84-3.01 2.13-3.82-.82-1.18-2.18-1.93-3.6-1.98-1.52-.16-2.99.92-3.76.92-.79 0-1.98-.9-3.26-.88-1.67.05-3.23 1.02-4.04 2.51-1.75 3.07-.44 7.59 1.23 10.08.84 1.22 1.81 2.58 3.09 2.53 1.25-.05 1.72-.81 3.23-.81 1.5 0 1.94.81 3.25.78 1.34-.02 2.19-1.22 3-2.45.6-.87 1.06-1.83 1.37-2.84-1.58-.68-2.64-2.3-2.64-4.04ZM10.9 3.21c.73-.9 1.09-2.05 1-3.21-1.12.12-2.15.66-2.89 1.52-.73.84-1.11 1.97-1.04 3.09 1.12.01 2.22-.52 2.93-1.4Z"/></svg>
                  Apple (iOS)
                </button>
                <button type="button" className={'seg-btn' + (os === 'android' ? ' active' : '')} style={{padding:'5px 11px',fontSize:'12px',display:'inline-flex',alignItems:'center',gap:'5px'}} onClick={() => setOs('android')}>
                  <svg width="13" height="13" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M17.523 15.341c-.555 0-1.006-.451-1.006-1.006s.451-1.006 1.006-1.006 1.006.451 1.006 1.006-.451 1.006-1.006 1.006Zm-11.046 0c-.555 0-1.006-.451-1.006-1.006s.451-1.006 1.006-1.006 1.006.451 1.006 1.006-.451 1.006-1.006 1.006Zm11.405-6.084 2.013-3.487c.113-.196.046-.446-.15-.559-.196-.113-.446-.046-.559.15l-2.039 3.532C15.587 8.181 13.838 7.785 12 7.785s-3.587.396-5.147 1.108L4.814 5.361c-.113-.196-.363-.263-.559-.15-.196.113-.263.363-.15.559l2.013 3.487C2.692 11.119.369 14.597 0 18.704h24c-.369-4.107-2.692-7.585-6.118-9.447Z"/></svg>
                  Android
                </button>
              </div>
            </div>
            <h2>{ch.heading}</h2>
            <p>{ch.desc}</p>
            <ul className="aside-hints">
              {ch.hints.map((h, i) => (
                <li key={h}>
                  <span className="hint-dot">{i + 1}</span>
                  <span>{h}</span>
                </li>
              ))}
            </ul>
            <div className="live-stats">
              <div className="stat-box">
                <strong>{dailyDone} / 30</strong>
                <span>Bugünkü Kart</span>
              </div>
              <div className="stat-box">
                <strong>+{xp} XP</strong>
                <span>Oturum Puanı</span>
              </div>
              <div className="stat-box">
                <strong>{activeWp.name.split(' ')[0]}</strong>
                <span>Aktif Gravür</span>
              </div>
            </div>
          </div>

          {/* Interactive Live Smartphone */}
          <div className="phone-stage-col">
            <div
              className={'phone-shell ' + os}
              onMouseMove={handlePhoneMove}
              onMouseLeave={() => setTilt({ x: 0, y: 0 })}
              style={{
                transform: chapter === 6
                  ? `rotateY(${tilt.x * 7}deg) rotateX(${-tilt.y * 7}deg)`
                  : 'none',
              }}
            >
              <div className={'phone-viewport' + (effectiveDark ? ' dark-ui' : '')}>
                {/* Fine-art Engraving Wallpaper + Bokeh + 3D Parallax */}
                <div
                  className="wp-layer"
                  style={{
                    backgroundImage: `url(${activeWp.src})`,
                    filter: bokeh > 0 ? `blur(${(bokeh / 100) * 14}px)` : 'none',
                    transform: `translate(${tilt.x * 12}px, ${tilt.y * 12}px) scale(1.12)`,
                  }}
                />
                <div
                  className="wp-scrim"
                  style={{
                    background: effectiveDark
                      ? 'linear-gradient(180deg, rgba(16,17,20,0.42) 0%, rgba(16,17,20,0.18) 45%, rgba(16,17,20,0.34) 100%)'
                      : 'linear-gradient(180deg, rgba(249,249,247,0.44) 0%, rgba(249,249,247,0.10) 45%, rgba(249,249,247,0.22) 100%)',
                  }}
                />

                {/* Status Bar */}
                <div className="phone-statusbar">
                  <span>09:41</span>
                  {os === 'ios' ? <span className="dynamic-island" /> : <span className="punch-hole" />}
                  <span>5G 100%</span>
                </div>

                {/* Live Achievement Celebration Toast */}
                {toast && (
                  <div className="ach-toast" onClick={() => setToast(false)} style={{cursor:'pointer'}}>
                    <span style={{fontSize:'22px'}}>🏆</span>
                    <div style={{flex:1}}>
                      <div style={{fontSize:'10px',letterSpacing:'0.08em',color:'#fcd34d',fontWeight:700}}>BAŞARIM AÇILDI · +50 XP</div>
                      <div style={{fontSize:'13px',fontWeight:700}}>Seri Bilgin</div>
                    </div>
                  </div>
                )}

                {/* Screen Content */}
                <div className="phone-body">
                  {/* Chapter 0: Sana x Word Pop Intro */}
                  {chapter === 0 && (
                    <div style={{display:'flex',flexDirection:'column',justifyContent:'space-between',flex:1,padding:'10px 2px 6px'}}>
                      <div>
                        <span style={{display:'inline-block',fontSize:'11px',fontWeight:700,color:'#2563eb',background:'rgba(37,99,235,0.12)',padding:'4px 10px',borderRadius:'999px'}}>
                          3.900 Kelime · 3.000+ Çıkmış
                        </span>
                        <h3 style={{margin:'12px 0 6px',fontFamily:"'Outfit', sans-serif",fontSize:'24px',lineHeight:1.15,letterSpacing:'-0.6px'}}>
                          Kelimeleri gerçekten öğren.
                        </h3>
                        <p style={{margin:0,fontSize:'12.5px',opacity:0.75,lineHeight:1.45}}>
                          FSRS akıllı tekrar, eşleştirme oyunu ve sınav tarzı provalarla kalıcı hafıza.
                        </p>
                      </div>

                      {/* Laptop Word Pop Caption stage */}
                      <div className="glass-card" style={{padding:'16px',textAlign:'center',margin:'12px 0'}}>
                        <div style={{fontSize:'10px',fontWeight:700,letterSpacing:'0.1em',opacity:0.55,marginBottom:'10px'}}>CANLI KELİME AKIŞI</div>
                        <div style={{display:'flex',flexWrap:'wrap',justifyContent:'center',gap:'6px',minHeight:'52px',alignItems:'center'}}>
                          {POP_SENTENCES[popRow].map((w, i) => (
                            <span
                              key={popRow + '-' + i}
                              className="word-pop-word"
                              style={{
                                padding: i === popWordIdx ? '5px 11px' : '4px 6px',
                                borderRadius: '10px',
                                fontSize: i === 0 ? '19px' : '15px',
                                fontWeight: i === 0 ? 700 : 600,
                                background: i === popWordIdx ? '#2563eb' : 'transparent',
                                color: i === popWordIdx ? '#fff' : 'inherit',
                                transform: i === popWordIdx ? 'scale(1.06)' : 'scale(1)',
                                transition: 'all 180ms ease',
                              }}
                            >
                              {w}
                            </span>
                          ))}
                        </div>
                        <div style={{display:'flex',justifyContent:'center',gap:'6px',marginTop:'12px'}}>
                          {['YDS', 'YÖKDİL', 'TOEFL', 'IELTS'].map(tag => (
                            <span key={tag} style={{fontSize:'10px',fontWeight:600,padding:'3px 8px',borderRadius:'999px',background:'rgba(37,99,235,0.1)',color:'#2563eb'}}>{tag}</span>
                          ))}
                        </div>
                      </div>

                      <div style={{display:'flex',flexDirection:'column',gap:'8px'}}>
                        <button type="button" className="app-btn" onClick={() => { pauseTour(); goChapter(1); }}>
                          Başla →
                        </button>
                        <button type="button" className="app-btn secondary" style={{padding:'9px 14px',fontSize:'12px'}} onClick={() => { pauseTour(); goChapter(2); }}>
                          Doğrudan Kart Çalış
                        </button>
                      </div>
                    </div>
                  )}

                  {/* Chapter 1: Today Plan */}
                  {chapter === 1 && (
                    <div style={{display:'flex',flexDirection:'column',gap:'12px'}}>
                      <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
                        <div>
                          <div style={{fontSize:'11px',opacity:0.65,fontWeight:600}}>Bugün · YDS Seti</div>
                          <div style={{fontFamily:"'Outfit', sans-serif",fontSize:'24px',fontWeight:700,letterSpacing:'-0.5px'}}>Bugün</div>
                        </div>
                        <span className="glass-card" style={{padding:'5px 10px',borderRadius:'999px',fontSize:'12px',fontWeight:700}}>🔥 11</span>
                      </div>

                      <div className="glass-card" style={{padding:'10px 12px',display:'flex',justifyContent:'space-between'}}>
                        {['P','S','Ç','P','C','C','P'].map((d, i) => (
                          <div key={i} style={{display:'flex',flexDirection:'column',alignItems:'center',gap:'4px'}}>
                            <span style={{fontSize:'10px',opacity:0.65,fontWeight:600}}>{d}</span>
                            <span style={{
                              width:'22px',height:'22px',borderRadius:'999px',
                              border: i < 6 ? '2.5px solid #2563eb' : '2px solid rgba(140,140,140,0.35)',
                              background: i < 5 ? 'rgba(37,99,235,0.12)' : 'transparent',
                            }} />
                          </div>
                        ))}
                      </div>

                      <div style={{display:'grid',placeItems:'center',padding:'8px 0'}}>
                        <div style={{position:'relative',width:'136px',height:'136px',display:'grid',placeItems:'center'}}>
                          <svg width="136" height="136" viewBox="0 0 100 100" style={{transform:'rotate(-90deg)'}}>
                            <circle cx="50" cy="50" r="40" fill="none" stroke="rgba(148,163,184,0.28)" strokeWidth="9" />
                            <circle cx="50" cy="50" r="40" fill="none" stroke="#1d6bf3" strokeWidth="9" strokeLinecap="round" strokeDasharray="251.2" strokeDashoffset={ringOffset} style={{transition:'stroke-dashoffset 400ms ease'}} />
                          </svg>
                          <div style={{position:'absolute',textAlign:'center'}}>
                            <div style={{fontSize:'30px',fontWeight:800,lineHeight:1}}>{dailyDone}</div>
                            <div style={{fontSize:'11px',opacity:0.65,marginTop:'3px'}}>30 kelimeden</div>
                          </div>
                        </div>
                      </div>

                      <button type="button" className="app-btn" onClick={() => { pauseTour(); goChapter(2); }}>
                        Devam Et
                      </button>

                      <div className="glass-card" style={{padding:'11px 13px',display:'flex',alignItems:'center',justifyContent:'space-between',cursor:'pointer'}} onClick={() => { pauseTour(); goChapter(5); }}>
                        <div>
                          <div style={{fontSize:'13px',fontWeight:700}}>7 / 12 Başarım</div>
                          <div style={{fontSize:'11px',opacity:0.7}}>Rozetlerini ve kutlamaları gör</div>
                        </div>
                        <span style={{fontSize:'18px'}}>🏆</span>
                      </div>

                      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:'8px'}}>
                        <button type="button" className="glass-card" style={{padding:'10px',textAlign:'left',cursor:'pointer',color:'inherit'}} onClick={() => { pauseTour(); goChapter(3); }}>
                          <div style={{fontSize:'12px',fontWeight:700}}>⊞ Eşleştirme</div>
                          <div style={{fontSize:'10.5px',opacity:0.68}}>Hızlı oyun</div>
                        </button>
                        <button type="button" className="glass-card" style={{padding:'10px',textAlign:'left',cursor:'pointer',color:'inherit'}} onClick={() => { pauseTour(); goChapter(4); }}>
                          <div style={{fontSize:'12px',fontWeight:700}}>✓ Sınav Provası</div>
                          <div style={{fontSize:'10.5px',opacity:0.68}}>10 soru</div>
                        </button>
                      </div>
                    </div>
                  )}

                  {/* Chapter 2: Interactive Flashcard */}
                  {chapter === 2 && (
                    <div style={{display:'flex',flexDirection:'column',flex:1,gap:'10px'}}>
                      <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
                        <button type="button" className="glass-card" style={{width:'30px',height:'30px',borderRadius:'999px',display:'grid',placeItems:'center',cursor:'pointer',color:'inherit'}} onClick={() => { pauseTour(); goChapter(1); }}>‹</button>
                        <span style={{fontSize:'12px',fontWeight:700}}>{dailyDone} / 30 · FSRS</span>
                        <button
                          type="button"
                          className="glass-card"
                          style={{width:'30px',height:'30px',borderRadius:'999px',display:'grid',placeItems:'center',cursor:'pointer',color:starred[card.word]?'#f59e0b':'inherit'}}
                          onClick={() => { pauseTour(); setStarred(s => ({ ...s, [card.word]: !s[card.word] })); }}
                          title="Yıldızla"
                        >
                          {starred[card.word] ? '★' : '☆'}
                        </button>
                      </div>

                      <div className="glass-card" style={{flex:1,padding:'22px 18px',display:'flex',flexDirection:'column',justifyContent:'center',alignItems:'center',textAlign:'center',gap:'10px'}}>
                        <span style={{fontSize:'11px',fontWeight:700,color:'#2563eb',textTransform:'uppercase',letterSpacing:'0.08em'}}>{card.pos}</span>
                        <div style={{fontFamily:"'Outfit', sans-serif",fontSize:'29px',fontWeight:800,letterSpacing:'-0.7px'}}>{card.word}</div>
                        <div style={{fontSize:'13px',opacity:0.62}}>{card.ipa}</div>
                        <div style={{fontSize:'12px',fontWeight:700,color:'#2563eb'}}>✓ {card.past}</div>
                        <button
                          type="button"
                          onClick={() => speakWord(card.word)}
                          style={{border:0,width:'40px',height:'40px',borderRadius:'999px',background:'rgba(37,99,235,0.14)',color:'#2563eb',fontSize:'17px',cursor:'pointer',marginTop:'2px'}}
                          title="Telaffuzu dinle"
                        >
                          🔊
                        </button>

                        {flipped ? (
                          <div style={{marginTop:'10px',paddingTop:'12px',borderTop:'1px solid rgba(148,163,184,0.28)',width:'100%',animation:'live_tour_pop 220ms ease'}}>
                            <div style={{fontSize:'17px',fontWeight:700,color:'#16a34a',marginBottom:'8px'}}>{card.tr}</div>
                            <p style={{margin:'0 0 4px',fontSize:'12px',lineHeight:1.45,fontWeight:500}}>{card.en}</p>
                            <p style={{margin:0,fontSize:'11.5px',lineHeight:1.4,opacity:0.7}}>{card.enTr}</p>
                          </div>
                        ) : (
                          <p style={{margin:'12px 0 0',fontSize:'12px',opacity:0.6}}>Anlamı ve örnek cümleyi görmek için çevir</p>
                        )}
                      </div>

                      {!flipped ? (
                        <button type="button" className="app-btn" onClick={() => { pauseTour(); setFlipped(true); }}>
                          Anlamını Göster
                        </button>
                      ) : (
                        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:'8px'}}>
                          <button type="button" className="app-btn" style={{background:'#ef4444'}} onClick={() => answerCard(false)}>
                            Bilmiyorum
                          </button>
                          <button type="button" className="app-btn" style={{background:'#16a34a'}} onClick={() => answerCard(true)}>
                            Biliyorum · {card.next}
                          </button>
                        </div>
                      )}
                    </div>
                  )}

                  {/* Chapter 3: Playable Matching Game */}
                  {chapter === 3 && (
                    <div style={{display:'flex',flexDirection:'column',flex:1,gap:'10px'}}>
                      <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
                        <strong style={{fontSize:'16px'}}>Eşleştirme Oyunu</strong>
                        <span style={{fontSize:'12px',fontWeight:700,color:'#2563eb'}}>{matched.length} / {MATCH_PAIRS.length}</span>
                      </div>

                      {matched.length === MATCH_PAIRS.length ? (
                        <div className="glass-card" style={{flex:1,padding:'22px',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',textAlign:'center',gap:'10px'}}>
                          <span style={{fontSize:'42px'}}>🎉</span>
                          <strong style={{fontSize:'19px'}}>Hatasız Eşleşti!</strong>
                          <p style={{margin:0,fontSize:'12.5px',opacity:0.75}}>4 akademik kelimeyi tek seferde eşleştirdin (+80 XP).</p>
                          <button type="button" className="app-btn" style={{marginTop:'6px'}} onClick={() => { pauseTour(); setMatched([]); setPickLeft(null); }}>
                            Tekrar Oyna
                          </button>
                        </div>
                      ) : (
                        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:'8px',flex:1,alignContent:'center'}}>
                          <div style={{display:'flex',flexDirection:'column',gap:'8px'}}>
                            {MATCH_PAIRS.map(item => {
                              const done = matched.includes(item.id);
                              const sel = pickLeft === item.id;
                              return (
                                <button
                                  type="button"
                                  key={item.id}
                                  disabled={done}
                                  onClick={() => { pauseTour(); setPickLeft(item.id); }}
                                  className="glass-card"
                                  style={{
                                    padding:'14px 10px',
                                    fontSize:'13px',
                                    fontWeight:700,
                                    cursor: done ? 'default' : 'pointer',
                                    opacity: done ? 0.35 : 1,
                                    borderColor: sel ? '#2563eb' : undefined,
                                    boxShadow: sel ? '0 0 0 2px #2563eb' : undefined,
                                    color:'inherit',
                                  }}
                                >
                                  {done ? '✓ ' : ''}{item.en}
                                </button>
                              );
                            })}
                          </div>
                          <div style={{display:'flex',flexDirection:'column',gap:'8px'}}>
                            {MATCH_RIGHT_ORDER.map(idx => {
                              const item = MATCH_PAIRS[idx];
                              const done = matched.includes(item.id);
                              const bad = wrongShake === item.id;
                              return (
                                <button
                                  type="button"
                                  key={item.id}
                                  disabled={done}
                                  onClick={() => pickMatchRight(item.id)}
                                  className={'glass-card' + (bad ? ' shake' : '')}
                                  style={{
                                    padding:'14px 10px',
                                    fontSize:'12.5px',
                                    fontWeight:600,
                                    cursor: done ? 'default' : 'pointer',
                                    opacity: done ? 0.35 : 1,
                                    borderColor: bad ? '#ef4444' : undefined,
                                    color:'inherit',
                                  }}
                                >
                                  {item.tr}
                                </button>
                              );
                            })}
                          </div>
                        </div>
                      )}
                      <div style={{fontSize:'11.5px',textAlign:'center',opacity:0.7}}>
                        {pickLeft ? 'Şimdi sağdaki Türkçe anlamını seç' : 'Başlamak için soldan bir kelimeye dokun'}
                      </div>
                    </div>
                  )}

                  {/* Chapter 4: Playable Exam Practice */}
                  {chapter === 4 && (
                    <div style={{display:'flex',flexDirection:'column',flex:1,gap:'10px'}}>
                      <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
                        <strong style={{fontSize:'16px'}}>Sınav Provası</strong>
                        <span style={{fontSize:'12px',fontWeight:700,color:'#2563eb'}}>Soru {qIdx + 1} / {EXAM_QS.length}</span>
                      </div>

                      <div className="glass-card" style={{padding:'16px'}}>
                        <span style={{fontSize:'10.5px',fontWeight:700,color:'#2563eb',letterSpacing:'0.06em'}}>BOŞLUK DOLDURMA</span>
                        <p style={{margin:'8px 0 8px',fontSize:'14px',fontWeight:600,lineHeight:1.45}}>{question.prompt}</p>
                        <p style={{margin:0,fontSize:'12px',opacity:0.7,lineHeight:1.4}}>{question.tr}</p>
                      </div>

                      <div style={{display:'flex',flexDirection:'column',gap:'8px'}}>
                        {question.options.map((opt, i) => {
                          const isPicked = pickedOpt === i;
                          const isRight = i === question.right;
                          let bg;
                          if (pickedOpt !== null) {
                            if (isRight) bg = 'rgba(22, 163, 74, 0.22)';
                            else if (isPicked) bg = 'rgba(239, 68, 68, 0.22)';
                          }
                          return (
                            <button
                              type="button"
                              key={opt}
                              onClick={() => {
                                pauseTour();
                                if (pickedOpt === null) {
                                  setPickedOpt(i);
                                  if (i === question.right) setXp(v => v + 20);
                                }
                              }}
                              className="glass-card"
                              style={{
                                padding:'13px 14px',
                                textAlign:'left',
                                fontSize:'14px',
                                fontWeight:600,
                                cursor:'pointer',
                                color:'inherit',
                                background: bg,
                                borderColor: pickedOpt !== null && isRight ? '#16a34a' : pickedOpt !== null && isPicked ? '#ef4444' : undefined,
                              }}
                            >
                              {String.fromCharCode(65 + i)}) {opt}
                              {pickedOpt !== null && isRight && '  ✓'}
                            </button>
                          );
                        })}
                      </div>

                      {pickedOpt !== null && (
                        <button
                          type="button"
                          className="app-btn"
                          style={{marginTop:'auto'}}
                          onClick={() => {
                            pauseTour();
                            setPickedOpt(null);
                            setQIdx(i => (i + 1) % EXAM_QS.length);
                          }}
                        >
                          {pickedOpt === question.right ? 'Doğru! Sonraki Soru →' : 'Sonraki Soru →'}
                        </button>
                      )}
                    </div>
                  )}

                  {/* Chapter 5: Summary & Achievements */}
                  {chapter === 5 && (
                    <div style={{display:'flex',flexDirection:'column',gap:'10px'}}>
                      <div style={{fontFamily:"'Outfit', sans-serif",fontSize:'22px',fontWeight:700}}>Özet</div>

                      <div className="glass-card" style={{padding:'13px'}}>
                        <div style={{fontSize:'11.5px',fontWeight:700,color:'#2563eb'}}>Son 7 Gün</div>
                        <div style={{fontSize:'22px',fontWeight:800,margin:'2px 0 10px'}}>198 <span style={{fontSize:'12px',fontWeight:500,opacity:0.65}}>kelime</span></div>
                        <div style={{display:'grid',gridTemplateColumns:'repeat(7,1fr)',gap:'6px',alignItems:'end',height:'64px'}}>
                          {[78, 92, 84, 96, 88, 95, 62].map((h, i) => (
                            <div key={i} style={{display:'flex',flexDirection:'column',alignItems:'center',gap:'4px',height:'100%',justifyContent:'flex-end'}}>
                              <div style={{width:'100%',height:`${h}%`,borderRadius:'6px',background:i===6?'#1d6bf3':'rgba(37,99,235,0.45)'}} />
                              <span style={{fontSize:'9px',opacity:0.6}}>{['Pz','Pt','Sa','Ça','Pe','Cu','Ct'][i]}</span>
                            </div>
                          ))}
                        </div>
                      </div>

                      <div className="glass-card" style={{padding:'13px',display:'flex',flexDirection:'column',gap:'8px'}}>
                        <div style={{fontSize:'12px',fontWeight:700}}>Kelime Hazinesi</div>
                        {[['Kalıcı', 124, '#16a34a'], ['Pekişiyor', 68, '#2563eb'], ['Yeni', 708, '#94a3b8']].map(([label, val, col]) => (
                          <div key={label} style={{display:'flex',alignItems:'center',justifyContent:'space-between',fontSize:'12px'}}>
                            <span style={{display:'inline-flex',alignItems:'center',gap:'6px'}}><i style={{width:'8px',height:'8px',borderRadius:'99px',background:col,display:'inline-block'}} />{label}</span>
                            <strong>{val}</strong>
                          </div>
                        ))}
                      </div>

                      <button type="button" className="app-btn" onClick={() => { pauseTour(); setToast(true); }}>
                        🏆 Başarım Kutlamasını Dene
                      </button>
                    </div>
                  )}

                  {/* Chapter 6: 3D Spatial Wallpaper & Bokeh Studio */}
                  {chapter === 6 && (
                    <div style={{display:'flex',flexDirection:'column',gap:'10px'}}>
                      <div style={{fontFamily:"'Outfit', sans-serif",fontSize:'20px',fontWeight:700}}>Arka Plan &amp; Tema</div>

                      <div className="glass-card" style={{padding:'12px',textAlign:'center'}}>
                        <div style={{fontSize:'13.5px',fontWeight:700}}>{activeWp.name}</div>
                        <div style={{fontSize:'11px',opacity:0.7,marginTop:'2px'}}>
                          {bokeh === 0 ? 'Orijinal' : `Bokeh %${bokeh}`} · 3D Uzamsal Açık
                        </div>
                      </div>

                      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:'8px'}}>
                        <button type="button" className={'app-btn' + (bokeh > 0 ? ' secondary' : '')} style={{padding:'9px',fontSize:'12px'}} onClick={() => { pauseTour(); setBokeh(0); }}>
                          Orijinal
                        </button>
                        <button type="button" className={'app-btn' + (bokeh === 0 ? ' secondary' : '')} style={{padding:'9px',fontSize:'12px'}} onClick={() => { pauseTour(); setBokeh(60); }}>
                          Bokeh Buğulu
                        </button>
                      </div>

                      <div className="glass-card" style={{padding:'10px 12px'}}>
                        <div style={{display:'flex',justifyContent:'space-between',fontSize:'11.5px',fontWeight:600,marginBottom:'6px'}}>
                          <span>Bokeh yoğunluğu</span>
                          <span style={{color:'#2563eb'}}>%{bokeh}</span>
                        </div>
                        <input
                          type="range"
                          min="0"
                          max="100"
                          value={bokeh}
                          onChange={e => { pauseTour(); setBokeh(Number(e.target.value)); }}
                          style={{width:'100%',accentColor:'#1d6bf3',cursor:'pointer'}}
                          aria-label="Bokeh yoğunluğu"
                        />
                      </div>

                      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:'8px'}}>
                        {WALLPAPERS.map((w, i) => (
                          <button
                            type="button"
                            key={w.id}
                            onClick={() => { pauseTour(); setWpIdx(i); }}
                            style={{
                              position:'relative',
                              height:'78px',
                              borderRadius:'14px',
                              overflow:'hidden',
                              border: i === wpIdx ? '2.5px solid #2563eb' : '1px solid rgba(255,255,255,0.4)',
                              backgroundImage:`url(${w.src})`,
                              backgroundSize:'cover',
                              backgroundPosition:'center bottom',
                              cursor:'pointer',
                              padding:0,
                              display:'flex',
                              alignItems:'flex-end',
                            }}
                          >
                            <span style={{width:'100%',padding:'4px 6px',fontSize:'10px',fontWeight:700,color:'#fff',background:'linear-gradient(transparent, rgba(0,0,0,0.72))',textAlign:'left'}}>
                              {w.name}
                            </span>
                          </button>
                        ))}
                      </div>
                    </div>
                  )}
                </div>

                {/* Bottom Tab Bar (visible on main app screens) */}
                {chapter > 0 && (
                  <div className="phone-tabbar">
                    {[
                      ['today', '⌂', 'Bugün', 1],
                      ['cards', '⧉', 'Kartlar', 2],
                      ['summary', '◔', 'Özet', 5],
                      ['profile', '◐', 'Tema', 6],
                    ].map(([key, icon, label, target]) => (
                      <button
                        type="button"
                        key={key}
                        className={'phone-tab' + (activeTab === key ? ' active' : '')}
                        onClick={() => { pauseTour(); goChapter(target); }}
                      >
                        <span style={{fontSize:'13px'}}>{icon}</span>
                        <span>{label}</span>
                      </button>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>

        {/* Perde-style Floating Glass Controls */}
        <div className="tour-controls">
          <div className="controls-row">
            <div className="dock-pill">
              <button type="button" className="dock-icon-btn" aria-label="Önceki bölüm" onClick={() => { pauseTour(); goChapter(chapter - 1); }}>‹</button>
              <button type="button" className="dock-icon-btn" aria-label={playing ? 'Duraklat' : 'Oynat'} onClick={() => setPlaying(p => !p)}>
                {playing ? '❚❚' : '▶'}
              </button>
              <div className="chapter-readout">
                <div className="chapter-readout-top">
                  <strong>{ch.title}</strong>
                  <span>{chapter + 1} / {CHAPTERS.length}</span>
                </div>
                <small>{ch.subtitle}</small>
                <div className="progress-rail">
                  <div className="progress-fill" style={{width: `${playing ? progress : 100}%`}} />
                </div>
              </div>
              <button type="button" className="dock-icon-btn" aria-label="Sonraki bölüm" onClick={() => { pauseTour(); goChapter(chapter + 1); }}>›</button>
            </div>

            <div className="seg-group" role="group" aria-label="Platform seçimi">
              <button type="button" className={'seg-btn' + (os === 'ios' ? ' active' : '')} style={{display:'inline-flex',alignItems:'center',gap:'6px'}} onClick={() => setOs('ios')}>
                <svg width="11" height="13" viewBox="0 0 16 20" fill="currentColor" aria-hidden="true"><path d="M13.36 10.64c.02-1.55.84-3.01 2.13-3.82-.82-1.18-2.18-1.93-3.6-1.98-1.52-.16-2.99.92-3.76.92-.79 0-1.98-.9-3.26-.88-1.67.05-3.23 1.02-4.04 2.51-1.75 3.07-.44 7.59 1.23 10.08.84 1.22 1.81 2.58 3.09 2.53 1.25-.05 1.72-.81 3.23-.81 1.5 0 1.94.81 3.25.78 1.34-.02 2.19-1.22 3-2.45.6-.87 1.06-1.83 1.37-2.84-1.58-.68-2.64-2.3-2.64-4.04ZM10.9 3.21c.73-.9 1.09-2.05 1-3.21-1.12.12-2.15.66-2.89 1.52-.73.84-1.11 1.97-1.04 3.09 1.12.01 2.22-.52 2.93-1.4Z"/></svg>
                Apple (iOS)
              </button>
              <button type="button" className={'seg-btn' + (os === 'android' ? ' active' : '')} style={{display:'inline-flex',alignItems:'center',gap:'6px'}} onClick={() => setOs('android')}>
                <svg width="13" height="13" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M17.523 15.341c-.555 0-1.006-.451-1.006-1.006s.451-1.006 1.006-1.006 1.006.451 1.006 1.006-.451 1.006-1.006 1.006Zm-11.046 0c-.555 0-1.006-.451-1.006-1.006s.451-1.006 1.006-1.006 1.006.451 1.006 1.006-.451 1.006-1.006 1.006Zm11.405-6.084 2.013-3.487c.113-.196.046-.446-.15-.559-.196-.113-.446-.046-.559.15l-2.039 3.532C15.587 8.181 13.838 7.785 12 7.785s-3.587.396-5.147 1.108L4.814 5.361c-.113-.196-.363-.263-.559-.15-.196.113-.263.363-.15.559l2.013 3.487C2.692 11.119.369 14.597 0 18.704h24c-.369-4.107-2.692-7.585-6.118-9.447Z"/></svg>
                Android
              </button>
            </div>

            <div className="seg-group" role="group" aria-label="Tema modu">
              <button type="button" className={'seg-btn' + (!darkUi ? ' active' : '')} onClick={() => setDarkUi(false)}>Açık</button>
              <button type="button" className={'seg-btn' + (darkUi ? ' active' : '')} onClick={() => setDarkUi(true)}>Koyu</button>
            </div>
          </div>

          <div className="chapter-dock" role="tablist" aria-label="Uygulama bölümleri">
            {CHAPTERS.map((item, i) => (
              <button
                type="button"
                role="tab"
                aria-selected={chapter === i}
                key={item.id}
                className={'chapter-tab' + (chapter === i ? ' active' : '')}
                onClick={() => { pauseTour(); goChapter(i); }}
              >
                <span>{item.icon}</span>
                <span>{item.short}</span>
              </button>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
