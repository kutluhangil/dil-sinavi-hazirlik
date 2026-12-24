import {useEffect, useState} from 'react';
import {createPortal} from 'react-dom';

const FRAME = 'https://assets.21st.dev/42nd/studio/9b7856316ee0a49038949b9698fe4bfe068ae12130b112d929b41e1b36cefa78/assets/phone.png';

function Play() {
  return <svg width="26" height="28" viewBox="0 0 26 28"><path d="M4 5.3v13.4c0 2.33 2.54 3.77 4.54 2.57l11.17-6.7c1.94-1.17 1.94-3.98 0-5.15L8.54 2.73C6.54 1.53 4 2.97 4 5.3Z" fill="white"/></svg>;
}

function Demo({close}) {
  useEffect(() => {
    const key = e => { if (e.key === 'Escape') close(); };
    document.addEventListener('keydown', key);
    const old = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => { document.removeEventListener('keydown', key); document.body.style.overflow = old; };
  }, [close]);

  return createPortal(
    <div onClick={close} role="dialog" aria-label="Özet ve istatistik önizlemesi" aria-modal="true" style={{position:'fixed',inset:0,zIndex:9999,display:'flex',alignItems:'center',justifyContent:'center',padding:'20px',background:'rgba(18,18,18,0.62)',backdropFilter:'blur(10px)',fontFamily:"'Outfit', 'Inter', sans-serif"}}>
      <div onClick={e => e.stopPropagation()} style={{position:'relative',width:'min(680px, 100%)',borderRadius:'24px',background:'#141518',color:'#fff',padding:'24px',display:'flex',flexDirection:'column',alignItems:'center',gap:'14px',boxShadow:'0 24px 80px rgba(0,0,0,0.45)'}}>
        <button type="button" aria-label="Kapat" onClick={close} style={{position:'absolute',right:'16px',top:'16px',width:'36px',height:'36px',borderRadius:'999px',border:0,background:'rgba(255,255,255,0.12)',color:'#fff',fontSize:'20px',cursor:'pointer'}}>×</button>
        <div style={{fontSize:'17px',fontWeight:600}}>Özet ve İstatistikler <span style={{opacity:0.55,fontSize:'13px',marginLeft:'8px'}}>7 günlük grafik · FSRS</span></div>
        <img src="/app-screens/ozet.png" alt="Özet ekranı" style={{maxHeight:'65vh',width:'auto',borderRadius:'22px',boxShadow:'0 18px 48px rgba(0,0,0,0.45)'}} />
      </div>
    </div>,
    document.body
  );
}

export default function App() {
  const [open, setOpen] = useState(false);
  return (
    <main>
      <section id="watch-wallets">
        <div className="copy">
          <p className="eyebrow">Anlaşılır</p>
          <div className="intro">
            <h1>İlerlemeni <span>anbean takip et.</span></h1>
            <p className="description">Son 7 günlük çalışma grafiğin, kalıcı ve pekişen kelime hazinen, yaklaşan tekrarların ve zayıf kelimelerin tek bakışta elinin altında.</p>
          </div>
          <ul>
            {['7 Günlük Çalışma Grafiği', 'Kalıcı / Pekişiyor / Yeni Dağılımı', 'Yaklaşan Tekrar Takvimi'].map(t => (
              <li key={t}>
                <svg width="18" height="14" viewBox="0 0 18 14"><path d="M1 6.76 6.33 12 17 1" stroke="currentColor" strokeWidth="2.25" fill="none"/></svg>
                <span>{t}</span>
              </li>
            ))}
          </ul>
          <button type="button" className="demo" onClick={() => setOpen(true)}>
            <div className="thumbnail">
              <img src="/app-screens/ozet.png" alt="" style={{objectPosition:'top center'}} />
              <Play />
            </div>
            <div className="demo-label">
              <span>Özet Ekranı</span>
              <small>Önizlemeyi aç</small>
            </div>
          </button>
        </div>
        <div className="panel">
          <div className="phone-wrap">
            <div className="phone">
              <img src={FRAME} alt="iPhone" />
              <div className="phone-content" style={{background:'#f7f8fa'}}>
                <img
                  src="/app-screens/ozet.png"
                  alt="Özet ve kelime hazinesi ekranı"
                  style={{position:'absolute',inset:0,width:'100%',height:'100%',objectFit:'cover',objectPosition:'top center'}}
                />
              </div>
            </div>
          </div>
        </div>
      </section>
      {open && <Demo close={() => setOpen(false)} />}
    </main>
  );
}
