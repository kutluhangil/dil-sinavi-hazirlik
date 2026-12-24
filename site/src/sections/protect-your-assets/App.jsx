import { useEffect, useState } from 'react';

function StudyBadge() {
  const [safe, setSafe] = useState(false);
  useEffect(() => {
    const timer = setInterval(() => setSafe(value => !value), 1900);
    return () => clearInterval(timer);
  }, []);
  return <svg className={`transaction-badge ${safe ? 'is-safe' : ''}`} width="287" height="56" viewBox="0 0 287 56" role="img" aria-label={safe ? 'FSRS Kalıcı Hafıza' : 'FSRS Tekrar Hesaplanıyor'}>
    <rect className="pill-white" y="0.5" height="55" rx="27.5" fill="white" />
    <rect className="pill-tint" y="0.5" height="55" rx="27.5" />
    <g className="spinner-position"><g className="spinner-size"><g className="spinner-rotation">
      <circle cx="32.5" cy="28" r="8.75" fill="none" stroke="var(--graphic-blue-alt)" strokeOpacity=".3" strokeWidth="3.125" />
      <path d="M41.25 28C41.25 32.8325 37.3325 36.75 32.5 36.75" fill="none" stroke="var(--graphic-blue-alt)" strokeWidth="3.125" strokeLinecap="round" />
    </g></g></g>
    <g className="check-position"><g className="check-size">
      <rect x="20.5" y="16" width="24" height="24" rx="12" fill="var(--green)" />
      <path d="M27.5 28.6111L30.6451 31.6667L37.5 25" fill="none" stroke="white" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
    </g></g>
    <text className="transaction" x="151" y="35" style={{fontFamily:'Outfit, Inter, sans-serif'}}>FSRS</text>
    <text className="analyzing" x="55" y="35" style={{fontFamily:'Outfit, Inter, sans-serif'}}>Hesapla</text>
    <text className="safe" x="148" y="35" style={{fontFamily:'Outfit, Inter, sans-serif'}}>Kalıcı!</text>
  </svg>;
}

export default function App() {
  return <main className="section-canvas"><div className="content-grid"><article className="protect-assets" aria-labelledby="protect-title">
    <div className="demo-panel"><StudyBadge /></div>
    <div className="copy"><p id="protect-title" className="eyebrow">Bilimsel Aralıklı Tekrar</p><p className="description">FSRS v4.5 motoru her kelimedeki hatırlama hızını ve hata geçmişini ölçer. Unutmaya yaklaştığın anı milimetrik hesaplayarak kelimeyi kalıcı hafızana taşır.</p></div>
  </article></div></main>;
}
