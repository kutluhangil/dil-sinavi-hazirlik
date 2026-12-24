import {useEffect,useState} from 'react';
import easyMarkup from './easy.html?raw';
const emojis=[1,2,3,4,5,6,7,8,9];
const colors=['#9553f9','#00c94d','#008dff','#008dff','#ff4bb2','#ffbf20','#ff7212','#ff4bb2','#008dff'];
function Caption({name,children}){return <div className="caption"><h5>{name}</h5><p>{children}</p></div>}
export default function App(){
 const [time,setTime]=useState(0);
 useEffect(()=>{const start=performance.now();let id=setInterval(()=>setTime((performance.now()-start)/1000),80);return()=>clearInterval(id)},[]);
 const cycle=time%9, backup=cycle<2.8?0:cycle<6.8?1:2;
 const speed=cycle<3?0:cycle<6?1:2, count=[10,20,40][speed];
 const emoji=Math.floor(time/1.1)%9, step=cycle<2.8?0:cycle<4?1:cycle<5.1?2:cycle<7.8?3:0;
 return <main><section className="explore" id="ozellikler"><h1>Akademik kelimeleri <span>yepyeni bir yolla öğren.</span></h1><div className="grid">
 <article className="panel easy"><div className={'easy-art row-'+(Math.floor(time/2)%4)} dangerouslySetInnerHTML={{__html:easyMarkup}}/><Caption name="Kolay">İlk kez hazırlananlar için de hedefi 90+ olanlar için de zahmetsiz.</Caption></article>
 <article className="panel secure"><div className="secure-art"><div className={'backup state-'+backup}><div>{backup>0&&<span className={backup===1?'spinner':'check'}>{backup===2?'✓':''}</span>}{['Yedek Al','Yedekleniyor','Güvende'][backup]}</div></div></div><Caption name="Çevrimdışı">İnternetsiz çalış, reklam görme.<br/>Verilerin her an senin kontrolünde.</Caption></article>
 <article className="panel fast"><div className="fast-art"><div className="transaction">{['Yeni Kelime','Pekişiyor','Kalıcı Hafıza'].map((label,i)=><div key={label} className={'transaction-row '+(step>i?'done':'')}><span className="node">{step>i?'✓':''}</span><span>{label}</span><span className="date">{step>i?['Bugün · 09:41','3 gün sonra','21 gün sonra'][i]:''}</span></div>)}</div></div><Caption name="Akıllı">FSRS aralıklı tekrar motoru.<br/>Tam unutmadan önce hatırlatır.</Caption></article>
 <article className="panel powerful"><div className="power-art"><div className="speed-card"><div className="ghost">hedef <span>ℹ</span></div><div className="speed-text" key={speed}><strong>{['Rahat','Dengeli','Yoğun'][speed]}</strong><span>Günde {count} kelime</span></div><div className="speed-icons">{['◷','●','♨'].map((icon,i)=><span key={i} className={speed===i?'chosen':''}>{icon}</span>)}</div></div></div><Caption name="Esnek">Sınav tarihine göre günlük<br/>temponu ve hedefini kendin seç.</Caption></article>
 <article className="panel fun"><div className="fun-art"><div className="emoji-track" style={{transform:`translateX(calc(50% - 36px - ${(emoji+9)*92}px))`}}>{[...emojis,...emojis,...emojis].map((n,i)=><div className={'emoji '+(i===emoji+9?'active':'')} key={i} style={{background:colors[n-1]}}><img src={'https://assets.21st.dev/42nd/studio/1aaf82099220a7571fc031ea2d9000b528951f6431813028af41bc02efbe7c70/assets/emoji-'+n+'.png'} alt=""/>{n===8&&<img className="hat-bottom" src="https://assets.21st.dev/42nd/studio/1aaf82099220a7571fc031ea2d9000b528951f6431813028af41bc02efbe7c70/assets/emoji-10.png" alt=""/>}</div>)}</div></div><Caption name="Keyifli">12 animasyonlu başarım ve seri.<br/>Her dokunuşta canlı bir deneyim.</Caption></article>
 </div></section></main>
}
