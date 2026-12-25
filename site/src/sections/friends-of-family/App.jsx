import rows from './words.json';

const REPO = 'https://github.com/kutluhangil/dil-sinavi-hazirlik';

function BadgeIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
      <path d="M8 1.2L9.9 5.3L14.4 5.9L11.1 9.1L11.9 13.6L8 11.4L4.1 13.6L4.9 9.1L1.6 5.9L6.1 5.3L8 1.2Z" fill="currentColor" />
    </svg>
  );
}

function Card({card}) {
  return (
    <article className="card" style={{width: card.width, minWidth: card.width}}>
      <div className="card-content">
        <header className="card-header">
          <div className="identity">
            <span
              aria-hidden="true"
              style={{
                width: '40px',
                height: '40px',
                borderRadius: '999px',
                background: card.color,
                color: '#fff',
                display: 'grid',
                placeItems: 'center',
                fontWeight: 700,
                fontSize: '15px',
                flexShrink: 0,
              }}
            >
              {card.initials}
            </span>
            <div>
              <span className="name" style={{display:'block'}}>{card.word}</span>
              <div className="handle">{card.label}</div>
            </div>
          </div>
          <span className="social" style={{color: card.color}}><BadgeIcon /></span>
        </header>
        <p className="quote"><strong>{card.meaning}</strong><br />{card.text}</p>
      </div>
    </article>
  );
}

export default function App() {
  return (
    <main>
      <section className="friends" aria-labelledby="friends-title">
        <div className="inner">
          <header className="section-header">
            <div className="intro">
              <h1 id="friends-title">Bunlar gerçekten çıktı.</h1>
              <p>Geçmiş YDS’lerde bir kelime sorusunun doğru cevabı olan kelimelerden bazıları. Örnek cümleler bize ait.</p>
            </div>
            <div className="follow-wrap">
              <a className="follow-link" href={REPO} target="_blank" rel="noopener noreferrer">
                <span className="follow">
                  Projeyi GitHub’da İncele
                  <svg className="arrow" width="18" height="15" viewBox="0 0 18 15" aria-hidden="true">
                    <path d="M9.94417 0.373474L17.2534 7.49997L9.94417 14.6265L8.7225 13.3735L13.8492 8.37497H0L0 6.62497L13.8492 6.62497L8.7225 1.62647L9.94417 0.373474Z" fill="currentColor" />
                  </svg>
                </span>
              </a>
            </div>
          </header>
        </div>
        <div className="word-cards">
          {rows.map((cards, i) => (
            <div className={`row row-${i}`} key={i}>
              {[...cards, ...cards].map((card, j) => <Card key={j} card={card} />)}
            </div>
          ))}
        </div>
      </section>
    </main>
  );
}
