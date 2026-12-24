import {useEffect, useRef} from 'react';

const CARDS = [
  {
    badgeColor: '#2563eb',
    badgeText: 'M',
    dotColor: '#4dafff',
    spinning: true,
    statusColor: '#2563eb',
    status: 'FSRS Tekrar · +21 gün',
    title: 'mitigate',
    rightTop: 'Kalıcı',
    rightSub: 'YDS · %96',
  },
  {
    badgeColor: '#16a34a',
    badgeText: '✓',
    dotColor: '#22c55e',
    spinning: false,
    statusColor: '#16a34a',
    status: 'Günlük hedef tamamlandı',
    title: '20 / 20 Kelime',
    rightTop: '14 gün seri',
    rightSub: '+50 XP',
  },
  {
    badgeColor: '#f59e0b',
    badgeText: '★',
    dotColor: '#f59e0b',
    spinning: false,
    statusColor: '#d97706',
    status: 'Yeni başarım açıldı',
    title: 'Hatasız Sınav',
    rightTop: '10 / 10',
    rightSub: 'Sınav Provası',
  },
];

function Monitor() {
  const container = useRef(null);
  useEffect(() => {
    let frame;
    const start = performance.now();
    const tick = now => {
      if (!container.current) return;
      const elapsed = (now - start) / 1000;
      const turn = Math.floor(elapsed / 2.2);
      const t = elapsed % 2.2;
      const current = (3 - (turn % 3)) % 3;
      [...container.current.children].forEach((el, i) => {
        const rank = (current - i + 3) % 3;
        let y = rank * 10;
        let scale = [1.01, 0.94, 0.88][rank];
        el.style.zIndex = String(3 - rank);
        if (t > 1.35) {
          const p = (t - 1.35) / 0.85;
          if (rank === 0) {
            if (p < 0.5) {
              const ease = (1 - Math.cos((Math.PI * p) / 0.5)) / 2;
              y = -80 * ease;
              scale = 1.01 - 0.07 * ease;
            } else {
              const ease = (1 - Math.cos((Math.PI * (p - 0.5)) / 0.5)) / 2;
              y = -80 + 100 * ease;
              scale = 0.94 - 0.06 * ease;
              if (p > 0.65) el.style.zIndex = '1';
            }
          } else {
            const ease = 1 - Math.exp(-9 * p) * Math.cos(10 * p);
            y = rank * 10 - 10 * ease;
            scale = [1.01, 0.94, 0.88][rank] + ([1.01, 0.94, 0.88][rank - 1] - [1.01, 0.94, 0.88][rank]) * ease;
          }
        }
        el.style.transform = `translateY(${y}px) scale(${scale})`;
      });
      frame = requestAnimationFrame(tick);
    };
    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, []);

  return (
    <div className="monitor" ref={container} aria-label="Canlı çalışma akışı kartları">
      {CARDS.map(card => (
        <div className="transaction" key={card.title}>
          <div
            className="transaction-card"
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '0 22px',
              background: '#ffffff',
              borderRadius: '14px',
              boxShadow: '0 2px 10px rgba(0,0,0,0.05), 0 10px 28px rgba(0,0,0,0.06)',
            }}
          >
            <div style={{display:'flex',alignItems:'center',gap:'14px',position:'relative',zIndex:2}}>
              <div style={{position:'relative',width:'42px',height:'42px',borderRadius:'999px',background:card.badgeColor,color:'#fff',display:'grid',placeItems:'center',fontWeight:700,fontSize:'17px',flexShrink:0}}>
                {card.badgeText}
                <span style={{position:'absolute',top:'-3px',left:'-3px',width:'16px',height:'16px',borderRadius:'999px',background:card.dotColor,border:'2px solid #fff',display:'grid',placeItems:'center'}}>
                  {card.spinning && <span className="progress" style={{width:'8px',height:'8px',border:'2px solid rgba(255,255,255,0.35)',borderTopColor:'#fff',borderRadius:'999px',display:'block'}} />}
                </span>
              </div>
              <div style={{display:'flex',flexDirection:'column',gap:'2px'}}>
                <span style={{fontSize:'12px',fontWeight:600,color:card.statusColor,lineHeight:'16px'}}>{card.status}</span>
                <strong style={{fontSize:'16px',fontWeight:600,color:'#171717',lineHeight:'20px'}}>{card.title}</strong>
              </div>
            </div>
            <div style={{textAlign:'right',position:'relative',zIndex:2}}>
              <div style={{fontSize:'15px',fontWeight:600,color:'#171717',lineHeight:'19px'}}>{card.rightTop}</div>
              <div style={{fontSize:'12px',fontWeight:500,color:'#8c8a88',lineHeight:'16px'}}>{card.rightSub}</div>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}

export default function App() {
  return (
    <main>
      <section className="details" id="detaylar">
        <div className="intro">
          <h1>Önem taşıyan detaylar.</h1>
          <p>En küçük etkileşime kadar özenle tasarlandı.</p>
        </div>
        <div className="feature">
          <div className="panel"><Monitor /></div>
          <div className="description">
            <h2>Anlık FSRS & İlerleme Takibi</h2>
            <p>Her kart kaydırmasında hafıza kararlılığın, günlük çalışma serin, kazanılan XP ve yeni açılan başarımların akıcı animasyonlarla gerçek zamanlı güncellenir.</p>
          </div>
        </div>
      </section>
    </main>
  );
}
