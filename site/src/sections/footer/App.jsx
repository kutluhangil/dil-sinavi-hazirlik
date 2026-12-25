import {useState} from 'react';

const REPO = 'https://github.com/kutluhangil/dil-sinavi-hazirlik';

const groups = [
  ['Uygulama', [['Özellikler', '#ozellikler'], ['Çalışma Modları', '#calisma-modlari'], ['Başarımlar', '#basarimlar'], ['8 Sınav Seti', '#sinav-setleri']]],
  ['Kaynaklar', [['Kelime Kaynakları', '/kaynaklar.html'], ['Sıkça Sorulanlar', '#sss'], ['Yardım & Destek', '/destek.html'], ['GitHub', REPO]]],
  ['Yasal', [['Gizlilik Politikası', '/gizlilik.html'], ['Kullanım Koşulları', '/kosullar.html'], ['Aydınlatma Metni', '/aydinlatma.html'], ['İletişim', '/destek.html']]],
];

function Link({href, children, ...props}) {
  const external = href.startsWith('https:');
  return <a href={href} target={external ? '_blank' : undefined} rel={external ? 'noopener noreferrer' : undefined} {...props}>{children}</a>;
}

function BrandMark() {
  const [hover, setHover] = useState(false);
  return <div
    className="family-mark"
    onMouseEnter={() => setHover(true)}
    onMouseLeave={() => setHover(false)}
    aria-label="Hafızamda"
    style={{width: '44px', height: '44px', cursor: 'pointer'}}
  >
    <svg
      viewBox="0 0 140 140"
      aria-hidden="true"
      style={{
        width: '44px',
        height: '44px',
        borderRadius: '12px',
        boxShadow: '0 6px 16px rgba(180,75,9,0.2)',
        transform: hover ? 'rotate(-6deg) scale(1.07)' : 'none',
        transition: 'transform 220ms cubic-bezier(0.22,1,0.36,1)',
      }}
    >
      <defs>
        <linearGradient id="ftBg1" x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stopColor="#FFFBF0"/><stop offset="100%" stopColor="#FFE9C7"/></linearGradient>
        <linearGradient id="ftCov1" x1="0" y1="0" x2="0.9" y2="1"><stop offset="0%" stopColor="#FFB938"/><stop offset="55%" stopColor="#FF941A"/><stop offset="100%" stopColor="#EA6B0A"/></linearGradient>
        <linearGradient id="ftSp1" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stopColor="#E25812"/><stop offset="65%" stopColor="#F16A1B"/><stop offset="100%" stopColor="#C8460A"/></linearGradient>
      </defs>
      <rect width="140" height="140" fill="url(#ftBg1)"/>
      <circle cx="110" cy="28" r="18" fill="#FFD98A" opacity="0.45"/>
      <rect x="27" y="21" width="86" height="98" rx="22" fill="url(#ftCov1)"/>
      <path d="M27 43 C27 30 35 21 47 21 L47 119 C35 119 27 110 27 97 Z" fill="url(#ftSp1)"/>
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
  </div>;
}

function SocialIcon({kind}) {
  const icons = {
    github: <path fillRule="evenodd" d="M8.00621 0.5C3.85547 0.5 0.5 3.93749 0.5 8.19012C0.5 11.5895 2.64996 14.467 5.63253 15.4854C6.00543 15.562 6.14202 15.3199 6.14202 15.1163C6.14202 14.9381 6.12973 14.327 6.12973 13.6903C4.04169 14.1487 3.60687 12.7735 3.60687 12.7735C3.27131 11.8823 2.77411 11.6532 2.77411 11.6532C2.09069 11.1821 2.82389 11.1821 2.82389 11.1821C3.58198 11.2331 3.97977 11.9715 3.97977 11.9715C4.65074 13.1428 5.73194 12.8118 6.16691 12.6081C6.22899 12.1115 6.42796 11.7678 6.63922 11.5768C4.97386 11.3985 3.22168 10.7365 3.22168 7.78263C3.22168 6.94232 3.51975 6.25482 3.99206 5.72013C3.91754 5.5292 3.6565 4.73967 4.06673 3.68296C4.06673 3.68296 4.70052 3.47921 6.12958 4.47233C6.74141 4.30399 7.37238 4.21836 8.00621 4.21764C8.63999 4.21764 9.28607 4.30686 9.88268 4.47233C11.3119 3.47921 11.9457 3.68296 11.9457 3.68296C12.3559 4.73967 12.0947 5.5292 12.0202 5.72013C12.505 6.25482 12.7907 6.94232 12.7907 7.78263C12.7907 10.7365 11.0386 11.3857 9.36075 11.5768C9.63424 11.8187 9.87024 12.277 9.87024 13.0028C9.87024 14.034 9.85794 14.8617 9.85794 15.1162C9.85794 15.3199 9.99469 15.562 10.3674 15.4856C13.35 14.4668 15.5 11.5895 15.5 8.19012C15.5123 3.93749 12.1445 0.5 8.00621 0.5Z"/>,
    mail: <><path d="M0.003 1.884L8 5.882L15.997 1.884C15.9674 1.37444 15.7441 .895488 15.3728 .545227C15.0016 .194965 14.5104 0 14 0H2C1.48958 0 .998447 .194965 .627178 .545227C.255908 .895488 .0326041 1.37444 .003 1.884Z"/><path d="M16 4.118L8 8.118L0 4.118V10C0 10.5304 .210714 11.0391 .585786 11.4142C.960859 11.7893 1.46957 12 2 12H14C14.5304 12 15.0391 11.7893 15.4142 11.4142C15.7893 11.0391 16 10.5304 16 10V4.118Z"/></>,
  };
  return <svg viewBox={kind === 'mail' ? '0 0 16 12' : '0 0 16 16'} fill="currentColor" aria-hidden="true">{icons[kind]}</svg>;
}

export default function App() {
  return <main className="demo-root"><div className="section-container"><footer>
    <div className="footer-inner"><BrandMark /><nav aria-label="Alt menü"><ul>{groups.map(([title, links]) => <li key={title}><h5>{title}</h5><ul>{links.map(([label, href]) => <li key={label}><Link href={href}><span>{label}</span></Link></li>)}</ul></li>)}</ul></nav></div>
    <div className="footer-info"><p>© 2026 Hafızamda</p><ul className="socials">{[['github', REPO, 'GitHub'], ['mail', '/destek.html', 'Destek']].map(([kind, href, label]) => <li key={kind}><Link href={href} aria-label={label}><SocialIcon kind={kind} /></Link></li>)}</ul></div>
  </footer></div></main>;
}
