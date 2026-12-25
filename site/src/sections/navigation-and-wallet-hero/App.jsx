import {useEffect, useRef, useState} from 'react';
import {createPortal} from 'react-dom';
import art from './source-art.json';
import './source-colors.css';
import './platform.css';

const REPO = 'https://github.com/kutluhangil/dil-sinavi-hazirlik';

function BrandLogo() {
  return (
    <span style={{display:'inline-flex',alignItems:'center',gap:'9px',color:'#171717',whiteSpace:'nowrap'}}>
      <svg width="28" height="28" viewBox="0 0 140 140" aria-hidden="true" style={{borderRadius:'8px',boxShadow:'0 3px 8px rgba(180,75,9,0.2)',flexShrink:0}}>
        <defs>
          <linearGradient id="navBg1" x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stopColor="#FFFBF0"/><stop offset="100%" stopColor="#FFE9C7"/></linearGradient>
          <linearGradient id="navCov1" x1="0" y1="0" x2="0.9" y2="1"><stop offset="0%" stopColor="#FFB938"/><stop offset="55%" stopColor="#FF941A"/><stop offset="100%" stopColor="#EA6B0A"/></linearGradient>
          <linearGradient id="navSp1" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stopColor="#E25812"/><stop offset="65%" stopColor="#F16A1B"/><stop offset="100%" stopColor="#C8460A"/></linearGradient>
        </defs>
        <rect width="140" height="140" fill="url(#navBg1)"/>
        <circle cx="110" cy="28" r="18" fill="#FFD98A" opacity="0.45"/>
        <rect x="27" y="21" width="86" height="98" rx="22" fill="url(#navCov1)"/>
        <path d="M27 43 C27 30 35 21 47 21 L47 119 C35 119 27 110 27 97 Z" fill="url(#navSp1)"/>
        <rect x="33" y="23" width="76" height="22" rx="14" fill="#FFFFFF" opacity="0.16"/>
        <rect x="37" y="96" width="69" height="15" rx="7.5" fill="#FFFDF7"/>
        <path d="M84 96 L96 96 L96 123 L90 118 L84 123 Z" fill="#E64A33"/>
        <ellipse cx="58" cy="67" rx="5.5" ry="3.5" fill="#FF5A36" opacity="0.38"/>
        <ellipse cx="98" cy="67" rx="5.5" ry="3.5" fill="#FF5A36" opacity="0.38"/>
        <ellipse cx="66" cy="59" rx="5.2" ry="6.6" fill="#1D1916"/>
        <ellipse cx="90" cy="59" rx="5.2" ry="6.6" fill="#1D1916"/>
        <circle cx="64.3" cy="56.4" r="2" fill="#FFFFFF"/>
        <circle cx="88.3" cy="56.4" r="2" fill="#FFFFFF"/>
        <path d="M71 71 Q78 79 85 71" stroke="#1D1916" strokeWidth="4" strokeLinecap="round" fill="none"/>
      </svg>
      <strong style={{fontFamily:"'Outfit', 'Inter', sans-serif",fontSize:'17px',fontWeight:700,letterSpacing:'-0.03em'}}>Dil Sınavı</strong>
    </span>
  );
}

function Artwork(){
  const ref=useRef();
  useEffect(()=>{
    const animations=[...ref.current.querySelectorAll('g[class*=GroupContainer]')].map((g,i)=>{
      g.style.transformBox='fill-box';
      g.style.transformOrigin='center';
      return g.animate(
        [{transform:'translateY(-1.5px) rotate(-.8deg)'},{transform:'translateY(2px) rotate(1deg)'},{transform:'translateY(-1.5px) rotate(-.8deg)'}],
        {duration:3200+(i%7)*230,delay:-i*137,iterations:Infinity,easing:'ease-in-out'}
      );
    });
    return()=>animations.forEach(a=>a.cancel());
  },[]);
  return <div className="art" ref={ref} aria-hidden="true" dangerouslySetInnerHTML={{__html:art.svg}}/>;
}

const APPLE_ICON = `<svg width="15" height="18" viewBox="0 0 16 20" fill="none" xmlns="http://www.w3.org/2000/svg" style="transform: translateY(-1px);"><path d="M13.3636 10.6359C13.3832 9.09202 14.1985 7.63115 15.4918 6.82249C14.6759 5.6374 13.3092 4.88602 11.8874 4.84078C10.3708 4.67889 8.90062 5.76366 8.12782 5.76366C7.34007 5.76366 6.15022 4.85685 4.86895 4.88366C3.19887 4.93853 1.64194 5.90417 0.82941 7.38906C-0.917205 10.4644 0.385612 14.9841 2.05872 17.47C2.89582 18.6873 3.87414 20.047 5.15425 19.9988C6.40692 19.9459 6.87477 19.1864 8.38684 19.1864C9.88489 19.1864 10.3238 19.9988 11.6299 19.9681C12.9741 19.9459 13.821 18.7454 14.6287 17.5166C15.2301 16.6493 15.693 15.6907 16 14.6763C14.4204 13.9969 13.3654 12.3802 13.3636 10.6359Z" fill="currentColor"></path><path d="M10.8966 3.20595C11.6295 2.31119 11.9906 1.16113 11.9031 0C10.7834 0.1196 9.74914 0.663834 9.00635 1.52426C8.27999 2.36494 7.90199 3.49477 7.97345 4.61152C9.09356 4.62325 10.1947 4.09376 10.8966 3.20595Z" fill="currentColor"></path></svg>`;
const ANDROID_ICON = `<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M17.523 15.3414C16.968 15.3414 16.517 14.8904 16.517 14.3354C16.517 13.7804 16.968 13.3294 17.523 13.3294C18.078 13.3294 18.529 13.7804 18.529 14.3354C18.529 14.8904 18.078 15.3414 17.523 15.3414ZM6.477 15.3414C5.922 15.3414 5.471 14.8904 5.471 14.3354C5.471 13.7804 5.922 13.3294 6.477 13.3294C7.032 13.3294 7.483 13.7804 7.483 14.3354C7.483 14.8904 7.032 15.3414 6.477 15.3414ZM17.882 9.2574L19.895 5.7704C20.008 5.5744 19.941 5.3244 19.745 5.2114C19.549 5.0984 19.299 5.1654 19.186 5.3614L17.147 8.8934C15.587 8.1814 13.838 7.7854 12 7.7854C10.162 7.7854 8.413 8.1814 6.853 8.8934L4.814 5.3614C4.701 5.1654 4.451 5.0984 4.255 5.2114C4.059 5.3244 3.992 5.5744 4.105 5.7704L6.118 9.2574C2.692 11.1194 0.369 14.5974 0 18.7044H24C23.631 14.5974 21.308 11.1194 17.882 9.2574Z"/></svg>`;
const PLAY_ICON = `<svg width="13" height="15" viewBox="0 0 18 20" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M0.5 3.29857L0.499999 16.7014C0.499998 19.0333 3.04392 20.4736 5.04349 19.2739L16.2125 12.5725C18.1546 11.4073 18.1546 8.59273 16.2125 7.42752L5.04349 0.726094C3.04392 -0.47365 0.5 0.966686 0.5 3.29857Z" fill="currentColor"></path></svg>`;

export default function App(){
  const [modal,setModal]=useState(null);
  const [menu,setMenu]=useState(null);
  const navRef=useRef(null);
  const closeTimer=useRef(null);
  const hoverAt=useRef(0);

  function openHover(name){
    clearTimeout(closeTimer.current);
    hoverAt.current=performance.now();
    setMenu(name);
  }
  function closeHover(){
    clearTimeout(closeTimer.current);
    closeTimer.current=setTimeout(()=>setMenu(null),160);
  }
  function toggleClick(name){
    clearTimeout(closeTimer.current);
    // If mouseEnter just opened it moments before click, keep it open.
    if(menu===name && performance.now()-hoverAt.current<350) return;
    setMenu(v=>v===name?null:name);
  }

  useEffect(()=>{
    function key(e){if(e.key==='Escape'){setModal(null);setMenu(null);}}
    function outside(e){if(navRef.current && !navRef.current.contains(e.target)) setMenu(null);}
    window.addEventListener('keydown',key);
    document.addEventListener('pointerdown',outside);
    document.body.style.overflow=modal?'hidden':'';
    return()=>{
      clearTimeout(closeTimer.current);
      window.removeEventListener('keydown',key);
      document.removeEventListener('pointerdown',outside);
      document.body.style.overflow='';
    };
  },[modal]);

  function scrollToId(id){
    clearTimeout(closeTimer.current);
    setMenu(null);
    const el=document.getElementById(id);
    if(el) el.scrollIntoView({behavior:'smooth',block:'start'});
  }

  return <>
    <div id="section-root">
      <header ref={navRef}>
        <a className="logo" href="#top" aria-label="Dil Sınavı Hazırlık" style={{width:'auto'}}>
          <BrandLogo/>
        </a>
        <nav>
          <div className="navitems">
            <div
              className="navitem"
              onMouseEnter={()=>openHover('ozellikler')}
              onMouseLeave={closeHover}
            >
              <button
                type="button"
                className="nav-trigger"
                aria-expanded={menu==='ozellikler'}
                onClick={()=>toggleClick('ozellikler')}
              >
                Özellikler<span className="chevron" style={{transform:menu==='ozellikler'?'rotate(225deg) translateY(-2px)':'rotate(45deg)'}}/>
              </button>
              <div className={'dropdown developers'+(menu==='ozellikler'?' open':'')}>
                <div className="dropdown-inner">
                  <a href="#canli-tur" onClick={e=>{e.preventDefault();scrollToId('canli-tur');}}>
                    <span className="menu-icon" style={{background:'#e8f2ff',color:'#2563eb'}}>▶</span>
                    <div><strong>Canlı Uygulama Turu</strong><p>Kartları, eşleştirme oyununu ve 3D temaları tarayıcıda dene.</p></div>
                  </a>
                  <a href="#calisma-modlari" onClick={e=>{e.preventDefault();scrollToId('calisma-modlari');}}>
                    <span className="menu-icon">◉</span>
                    <div><strong>Kartlar &amp; Sınav Provası</strong><p>FSRS akıllı tekrar, eşleştirme ve 10 soruluk deneme.</p></div>
                  </a>
                  <a href="#basarimlar" onClick={e=>{e.preventDefault();scrollToId('basarimlar');}}>
                    <span className="menu-icon family-icon">✦</span>
                    <div><strong>Başarımlar &amp; 3D Temalar</strong><p>12 rozet, 10 sanatsal çizim duvar kâğıdı ve bokeh.</p></div>
                  </a>
                </div>
              </div>
            </div>

            <div
              className="navitem"
              onMouseEnter={()=>openHover('kaynaklar')}
              onMouseLeave={closeHover}
            >
              <button
                type="button"
                className="nav-trigger"
                aria-expanded={menu==='kaynaklar'}
                onClick={()=>toggleClick('kaynaklar')}
              >
                Kaynaklar<span className="chevron" style={{transform:menu==='kaynaklar'?'rotate(225deg) translateY(-2px)':'rotate(45deg)'}}/>
              </button>
              <div className={'dropdown resources'+(menu==='kaynaklar'?' open':'')}>
                <div className="dropdown-inner">
                  <a href="#sinav-setleri" onClick={e=>{e.preventDefault();scrollToId('sinav-setleri');}}>8 Sınav Seti</a>
                  <a href="#sss" onClick={e=>{e.preventDefault();scrollToId('sss');}}>Sıkça Sorulanlar</a>
                  <a href="/kaynaklar.html">Kelime Kaynakları</a>
                  <a href="/destek.html">Yardım &amp; Destek</a>
                </div>
              </div>
            </div>

            <a href={REPO} target="_blank" rel="noopener noreferrer">GitHub</a>
          </div>

          <div className="nav-actions">
            <a className="small light" href="#canli-tur" onClick={e=>{e.preventDefault();scrollToId('canli-tur');}}>Canlı Dene</a>
            <button type="button" className="small dark" onClick={()=>{setMenu(null);setModal('platform');}}>Yakında</button>
          </div>
        </nav>
      </header>

      <section id="join">
        <Artwork/>
        <div className="hero-copy">
          <h1><span>En</span> <span>sevdiğin</span><br/><span>kelime</span> <span>uygulaması.</span></h1>
          <p>YDS, YÖKDİL, TOEFL ve IELTS için 3.900 kelime.<br/>3.000’den fazlası sınavlarda gerçekten çıktı.</p>
          <div className="hero-actions" style={{flexWrap:'wrap',justifyContent:'center',height:'auto',gap:'10px'}}>
            <button type="button" className="pill dark" onClick={()=>setModal('platform')} dangerouslySetInnerHTML={{__html: APPLE_ICON + ' iOS · Yakında'}}/>
            <button type="button" className="pill dark" style={{background:'#1b7a43'}} onClick={()=>setModal('platform')} dangerouslySetInnerHTML={{__html: ANDROID_ICON + ' Android · Yakında'}}/>
            <button type="button" className="pill light" onClick={()=>scrollToId('canli-tur')} dangerouslySetInnerHTML={{__html: PLAY_ICON + ' Canlı Dene'}}/>
          </div>
        </div>
      </section>
    </div>

    {modal==='platform' && createPortal(
      <div
        onClick={()=>setModal(null)}
        style={{
          position:'fixed',inset:0,zIndex:9999,
          background:'rgba(18,18,18,0.52)',backdropFilter:'blur(8px)',
          display:'grid',placeItems:'center',padding:'20px',
          fontFamily:"'Outfit', 'Inter', -apple-system, sans-serif",
        }}
      >
        <div
          role="dialog"
          aria-modal="true"
          aria-label="Yakında mağazalarda"
          onClick={e=>e.stopPropagation()}
          style={{
            width:'min(720px, 100%)',background:'#fff',borderRadius:'24px',
            padding:'28px',boxShadow:'0 24px 80px rgba(0,0,0,0.28)',
          }}
        >
          <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:'22px'}}>
            <strong style={{fontFamily:"'Outfit', Inter, sans-serif",fontSize:'19px',fontWeight:700,color:'#171717'}}>Yakında App Store ve Google Play’de</strong>
            <button
              type="button"
              aria-label="Kapat"
              onClick={()=>setModal(null)}
              style={{border:0,background:'#f4f3f0',width:'34px',height:'34px',borderRadius:'999px',fontSize:'22px',lineHeight:'1',cursor:'pointer',color:'#171717'}}
            >×</button>
          </div>
          <div style={{display:'grid',gridTemplateColumns:'repeat(auto-fit,minmax(250px,1fr))',gap:'16px'}}>
            <a href={REPO} target="_blank" rel="noopener noreferrer" style={{display:'flex',flexDirection:'column',gap:'14px',padding:'20px',borderRadius:'18px',background:'#f8f7f5',border:'1px solid #efeeeb',textDecoration:'none',color:'#171717'}}>
              <div style={{height:'190px',borderRadius:'14px',overflow:'hidden',background:'#edf2fa',display:'flex',justifyContent:'center',paddingTop:'12px'}}>
                <img src="/app-screens/bugun.png" alt="iOS uygulaması" style={{height:'230px',borderRadius:'16px',boxShadow:'0 12px 28px rgba(0,0,0,0.14)'}}/>
              </div>
              <div style={{display:'flex',alignItems:'center',gap:'8px'}}>
                <strong style={{fontSize:'17px'}}>iPhone &amp; iPad</strong>
                <span style={{background:'#0086fc',color:'#fff',fontSize:'12px',fontWeight:600,padding:'2px 9px',borderRadius:'999px'}}>iOS</span>
              </div>
              <p style={{margin:0,fontSize:'14px',color:'#6b6967',lineHeight:1.45}}>Yayına hazırlanıyor. Çizim arka planlar, ana ekran widget’ı ve çevrimdışı tekrar. Kaynak kodu GitHub’da.</p>
            </a>
            <a href={REPO} target="_blank" rel="noopener noreferrer" style={{display:'flex',flexDirection:'column',gap:'14px',padding:'20px',borderRadius:'18px',background:'#f8f7f5',border:'1px solid #efeeeb',textDecoration:'none',color:'#171717'}}>
              <div style={{height:'190px',borderRadius:'14px',overflow:'hidden',background:'#eef6f1',display:'flex',justifyContent:'center',paddingTop:'12px'}}>
                <img src="/app-screens/kart-arka.png" alt="Android uygulaması" style={{height:'230px',borderRadius:'16px',boxShadow:'0 12px 28px rgba(0,0,0,0.14)'}}/>
              </div>
              <div style={{display:'flex',alignItems:'center',gap:'8px'}}>
                <strong style={{fontSize:'17px'}}>Telefon &amp; katlanır</strong>
                <span style={{background:'#16a34a',color:'#fff',fontSize:'12px',fontWeight:600,padding:'2px 9px',borderRadius:'999px'}}>Android</span>
              </div>
              <p style={{margin:0,fontSize:'14px',color:'#6b6967',lineHeight:1.45}}>Yayına hazırlanıyor. Eşleştirme oyunu, sınav provası ve tam çevrimdışı çalışma. Kaynak kodu GitHub’da.</p>
            </a>
          </div>
        </div>
      </div>,
      document.body
    )}
  </>;
}
