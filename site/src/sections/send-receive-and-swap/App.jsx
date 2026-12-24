import {useEffect,useRef,useState} from 'react';

const FRAME = 'https://assets.21st.dev/42nd/studio/be56b3652ed8b084de2b677890c0f5d9c7a97c516c9a3897b41b9897c214f96f/assets/phone.png';

const COLUMNS = [
  {
    name: 'Kartlar',
    icon: '➤',
    screens: ['/app-screens/kart.png', '/app-screens/kart-arka.png'],
    alt: 'Kelime kartı ön ve arka yüzü',
  },
  {
    name: 'Sınav Provası',
    icon: '✓',
    screens: ['/app-screens/sinav-sorusu.png', '/app-screens/bugun.png'],
    alt: '10 soruluk sınav provası',
  },
  {
    name: 'Bugün Planı',
    icon: '⟳',
    screens: ['/app-screens/bugun.png', '/app-screens/ozet.png'],
    alt: 'Günlük çalışma planı',
  },
];

function Phone({column, phase, isActive}) {
  const showSecond = isActive && phase > 2.2;
  return (
    <div className="phone-wrap">
      <div className="phone">
        <img className="frame" src={FRAME} alt="" />
        <div className="screen" style={{background:'#f7f8fa'}}>
          <img
            src={column.screens[0]}
            alt={column.alt}
            style={{
              position:'absolute',inset:0,width:'100%',height:'100%',
              objectFit:'cover',objectPosition:'top center',
              opacity: showSecond ? 0 : 1,
              transform: showSecond ? 'scale(0.97)' : 'scale(1)',
              transition:'opacity .55s ease, transform .55s ease',
            }}
          />
          <img
            src={column.screens[1]}
            alt={column.alt}
            style={{
              position:'absolute',inset:0,width:'100%',height:'100%',
              objectFit:'cover',objectPosition:'top center',
              opacity: showSecond ? 1 : 0,
              transform: showSecond ? 'scale(1)' : 'scale(1.03)',
              transition:'opacity .55s ease, transform .55s ease',
            }}
          />
        </div>
      </div>
    </div>
  );
}

export default function App() {
  const root = useRef(null);
  const [clock, setClock] = useState(0);
  const [manual, setManual] = useState(null);
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    const o = new IntersectionObserver(([e]) => setVisible(e.isIntersecting), { threshold: 0.2 });
    o.observe(root.current);
    return () => o.disconnect();
  }, []);

  useEffect(() => {
    if (!visible) return;
    const start = performance.now() - clock;
    const t = setInterval(() => setClock(performance.now() - start), 80);
    return () => clearInterval(t);
  }, [visible]);

  const elapsed = clock % 14066;
  const autoActive = elapsed < 4800 ? 0 : elapsed < 9400 ? 1 : 2;
  const active = manual !== null ? manual : autoActive;
  const phase = manual !== null
    ? ((clock / 1000) % 4.6)
    : (elapsed - (autoActive === 0 ? 0 : autoActive === 1 ? 4800 : 9400)) / 1000;

  return (
    <main>
      <section ref={root} id="calisma-modlari">
        <h1><span>Kaydır, eşleştir, sına.</span>Hepsi tek yerde.</h1>
        <div className="columns">
          {COLUMNS.map((col, i) => (
            <div
              className={'column col-' + i + (active === i ? ' active' : '')}
              key={col.name}
              onClick={() => setManual(prev => prev === i ? null : i)}
              style={{cursor:'pointer'}}
            >
              <div className="panel">
                <div className={i === 1 ? 'bottom-crop' : 'top-crop'}>
                  <Phone column={col} phase={phase} isActive={active === i} />
                </div>
              </div>
              <div className="label">
                <span className="badge">{col.icon}</span>{col.name}
              </div>
            </div>
          ))}
        </div>
      </section>
    </main>
  );
}
