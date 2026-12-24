import {useEffect, useRef, useState} from 'react';
import {createPortal} from 'react-dom';
import icons from './icons.json';

const FRAME = 'https://assets.21st.dev/42nd/studio/8aa83d3d861eea60f1ed6e07b2cc77871e43c8c2d448abb93067811192b6ee95/media/phone.png';
const labels = ['İlk Adım', 'Seri Bilgin', 'Hatasız Sınav', 'Eşleştirme Ustası', 'Kelime Avcısı', 'Çoklu Sınav'];

function Play({large=false}) {
  return <svg width={large?63:26} height={large?70:28} viewBox="0 0 26 28" fill="none" aria-hidden="true"><path d="M4 5.3V18.7C4 21.03 6.54 22.47 8.54 21.27L19.71 14.57C21.65 13.41 21.65 10.59 19.71 9.43L8.54 2.73C6.54 1.53 4 2.97 4 5.3Z" fill="white"/></svg>;
}

function Demo({onClose}) {
  const [idx, setIdx] = useState(0);
  const slides = [
    { title: 'Tam Ekran Başarım Kutlaması', src: '/app-screens/basarim-kutlama.png', tag: '12 Rozet' },
    { title: 'Tüm Başarımlar Koleksiyonu', src: '/app-screens/basarimlar.png', tag: 'Canlı İlerleme' },
  ];
  useEffect(() => {
    const key = e => { if (e.key === 'Escape') onClose(); };
    document.addEventListener('keydown', key);
    const old = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => { document.removeEventListener('keydown', key); document.body.style.overflow = old; };
  }, [onClose]);

  return createPortal(
    <div onClick={onClose} style={{position:'fixed',inset:0,zIndex:9999,display:'flex',alignItems:'center',justifyContent:'center',padding:'20px',background:'rgba(18,18,18,0.62)',backdropFilter:'blur(10px)',fontFamily:"'Outfit', 'Inter', sans-serif"}}>
      <div role="dialog" aria-label="Başarımlar önizlemesi" aria-modal="true" onClick={e => e.stopPropagation()} style={{position:'relative',width:'min(760px, 100%)',borderRadius:'24px',background:'#141518',color:'#fff',display:'flex',flexDirection:'column',alignItems:'center',padding:'24px',gap:'16px',boxShadow:'0 24px 80px rgba(0,0,0,0.45)'}}>
        <button type="button" aria-label="Önizlemeyi kapat" onClick={onClose} style={{position:'absolute',right:'16px',top:'16px',width:'36px',height:'36px',borderRadius:'999px',border:0,background:'rgba(255,255,255,0.12)',color:'#fff',fontSize:'20px',cursor:'pointer'}}>×</button>
        <div style={{fontSize:'17px',fontWeight:600}}>{slides[idx].title} <span style={{opacity:0.55,fontSize:'13px',marginLeft:'8px'}}>{slides[idx].tag}</span></div>
        <img src={slides[idx].src} alt={slides[idx].title} style={{maxHeight:'62vh',width:'auto',borderRadius:'22px',boxShadow:'0 18px 48px rgba(0,0,0,0.45)'}} />
        <div style={{display:'flex',gap:'10px',flexWrap:'wrap',justifyContent:'center'}}>
          {slides.map((s, i) => (
            <button type="button" key={s.title} onClick={() => setIdx(i)} style={{border:0,cursor:'pointer',padding:'8px 16px',borderRadius:'999px',fontSize:'13px',fontWeight:600,background:i===idx?'#fff':'#2b2d33',color:i===idx?'#121212':'#e4e4e7'}}>
              {s.title}
            </button>
          ))}
        </div>
      </div>
    </div>,
    document.body
  );
}

export default function App() {
  const [open, setOpen] = useState(false);
  const [flip, setFlip] = useState(false);
  const trigger = useRef(null);
  const close = () => { setOpen(false); trigger.current?.focus({ preventScroll: true }); };

  useEffect(() => {
    const id = setInterval(() => setFlip(v => !v), 3200);
    return () => clearInterval(id);
  }, []);

  return (
    <main>
      <section className="nft-section" id="basarimlar" aria-label="Başarımlar ve rozetler">
        <div className="copy">
          <p className="eyebrow">Motive edici</p>
          <div className="intro">
            <h1>Başarımlarını kutlamanın en keyifli yolu.</h1>
            <p>İlk kelimenden 30 günlük çalışma serisine, hatasız sınav provasından eşleştirme ustasına kadar 12 animasyonlu başarım her adımda seni ödüllendirir.</p>
          </div>
          <ul className="formats">
            {labels.map((label, i) => (
              <li key={label}>
                <span className="format-icon" dangerouslySetInnerHTML={{__html: icons[i]}} />
                <span>{label}</span>
              </li>
            ))}
          </ul>
          <button type="button" ref={trigger} className="watch" onClick={() => setOpen(true)}>
            <span className="thumbnail">
              <img src="/app-screens/basarim-kutlama.png" alt="" style={{objectPosition:'center 20%'}} />
              <Play />
            </span>
            <span className="watch-label">
              <span>Başarım Kutlamaları</span>
              <span>Ekranları incele</span>
            </span>
          </button>
        </div>
        <div className="panel">
          <div className="phone-wrap">
            <div className="phone">
              <img className="frame" src={FRAME} alt="iPhone" />
              <div className="phone-content" style={{background:'#f7f8fa'}}>
                <img
                  src="/app-screens/basarimlar.png"
                  alt="Başarımlar ekranı"
                  style={{position:'absolute',inset:0,width:'100%',height:'100%',objectFit:'cover',objectPosition:'top center',opacity:flip?0:1,transition:'opacity .7s ease'}}
                />
                <img
                  src="/app-screens/basarim-kutlama.png"
                  alt="Başarım kutlama ekranı"
                  style={{position:'absolute',inset:0,width:'100%',height:'100%',objectFit:'cover',objectPosition:'top center',opacity:flip?1:0,transition:'opacity .7s ease'}}
                />
              </div>
            </div>
          </div>
        </div>
      </section>
      {open && <Demo onClose={close} />}
    </main>
  );
}
