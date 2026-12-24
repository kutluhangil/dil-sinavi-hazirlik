import React, {useEffect, useRef, useState} from 'react';
import {createPortal} from 'react-dom';

const FRAME = 'https://assets.21st.dev/42nd/studio/ed9bb5a2724fdc3975a58a0cd4873c663c5dcc5f73e35c49d2aafb6e4f1c1129/assets/phone.png';

function Play({large=false}) {
  return <svg width={large?63:26} height={large?70:28} viewBox="0 0 26 28" aria-hidden="true"><path d="M4 5.3v13.4c0 2.33 2.54 3.77 4.54 2.57l11.17-6.7c1.94-1.17 1.94-3.98 0-5.14L8.54 2.73C6.54 1.53 4 2.97 4 5.3Z" fill="white"/></svg>;
}

function Demo({close}) {
  useEffect(() => {
    const handler = e => { if (e.key === 'Escape') close(); };
    document.addEventListener('keydown', handler);
    const old = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => { document.removeEventListener('keydown', handler); document.body.style.overflow = old; };
  }, [close]);

  return createPortal(
    <div onClick={close} role="dialog" aria-label="Günlük akış önizlemesi" aria-modal="true" style={{position:'fixed',inset:0,zIndex:9999,display:'flex',alignItems:'center',justifyContent:'center',padding:'20px',background:'rgba(18,18,18,0.62)',backdropFilter:'blur(10px)',fontFamily:"'Outfit', 'Inter', sans-serif"}}>
      <div onClick={e => e.stopPropagation()} style={{position:'relative',width:'min(680px, 100%)',borderRadius:'24px',background:'#141518',color:'#fff',padding:'24px',display:'flex',flexDirection:'column',alignItems:'center',gap:'14px',boxShadow:'0 24px 80px rgba(0,0,0,0.45)'}}>
        <button type="button" aria-label="Kapat" onClick={close} style={{position:'absolute',right:'16px',top:'16px',width:'36px',height:'36px',borderRadius:'999px',border:0,background:'rgba(255,255,255,0.12)',color:'#fff',fontSize:'20px',cursor:'pointer'}}>×</button>
        <div style={{fontSize:'17px',fontWeight:600}}>Zayıf Kelimeler &amp; Kişisel Listeler <span style={{opacity:0.55,fontSize:'13px',marginLeft:'8px'}}>Akıllı Takip</span></div>
        <img src="/app-screens/bugun.png" alt="Bugün ve zayıf kelimeler ekranı" style={{maxHeight:'65vh',width:'auto',borderRadius:'22px',boxShadow:'0 18px 48px rgba(0,0,0,0.45)'}} />
      </div>
    </div>,
    document.body
  );
}

export default function App() {
  const [open, setOpen] = useState(false);
  const [flip, setFlip] = useState(false);
  const trigger = useRef(null);
  const close = React.useCallback(() => { setOpen(false); trigger.current?.focus(); }, []);

  useEffect(() => {
    const id = setInterval(() => setFlip(v => !v), 3600);
    return () => clearInterval(id);
  }, []);

  return (
    <main>
      <section id="wallet-activity">
        <div className="copy">
          <p className="eyebrow">Odaklı</p>
          <div className="intro">
            <h1>Zayıf kelimelerini <span>otomatik yakala.</span></h1>
            <p className="description">Karıştırdığın veya zorlandığın kelimeler gözden kaçmaz. Sistem onları otomatik olarak Zayıf Kelimeler listende toplar; dilersen kendi özel çalışma listelerini de oluşturabilirsin.</p>
          </div>
          <ul>
            {['Otomatik Zayıf Kelime Havuzu', 'Kişisel Kelime Listeleri', 'Anında Tekrar Başlatma'].map(t => (
              <li key={t}>
                <svg width="18" height="14" viewBox="0 0 18 14"><path d="M1 6.76 6.33 12 17 1" fill="none" stroke="currentColor" strokeWidth="2.25"/></svg>
                <span>{t}</span>
              </li>
            ))}
          </ul>
          <button type="button" ref={trigger} className="watch" onClick={() => setOpen(true)}>
            <span className="thumbnail">
              <img src="/app-screens/bugun.png" alt="" style={{objectPosition:'top center'}} />
              <Play />
            </span>
            <span className="watch-label">
              <strong>Günlük Akış &amp; Listeler</strong>
              <small>Önizlemeyi aç</small>
            </span>
          </button>
        </div>
        <div className="visual">
          <div className="panel">
            <div className="phone-padding">
              <div className="phone-wrap">
                <div className="phone">
                  <img className="frame" src={FRAME} alt="iPhone" />
                  <div className="screen" style={{background:'#f7f8fa'}}>
                    <img
                      src="/app-screens/bugun.png"
                      alt="Bugün ekranı"
                      style={{position:'absolute',inset:0,width:'100%',height:'100%',objectFit:'cover',objectPosition:'top center',opacity:flip?0:1,transition:'opacity .7s ease'}}
                    />
                    <img
                      src="/app-screens/sinav-sorusu.png"
                      alt="Sınav provası ekranı"
                      style={{position:'absolute',inset:0,width:'100%',height:'100%',objectFit:'cover',objectPosition:'top center',opacity:flip?1:0,transition:'opacity .7s ease'}}
                    />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
      {open && <Demo close={close} />}
    </main>
  );
}
