const posts = [
  {
    slug: 'uzamsal-tema-ve-profil',
    date: '24 Nisan 2026',
    title: '3D Uzamsal Arka Planlar, Bokeh ve Yenilenen Profil',
    description: 'Telefonunun hareketine duyarlı 3D paralaks derinlik, 10 sanatsal çizim arka plan teması, iOS tarzı bokeh buğulama ayarı ve kapak fotoğrafıyla tamamen kişiselleştirilebilen yeni profil deneyimi.',
    screens: ['/app-screens/arkaplan.png', '/app-screens/profil.png'],
    bg: 'linear-gradient(135deg, #eef4ff 0%, #f5f0ff 52%, #fff3eb 100%)',
  },
  {
    slug: 'basarimlar-ve-cift-dil',
    date: '20 Nisan 2026',
    title: '12 Animasyonlu Başarım, TR/EN Dil ve İnteraktif Tur',
    description: 'Uygulamayı ilk açtığında her özelliği adım adım tanıtan rehber tur, anında Türkçe/İngilizce dil değişimi, Apple ve Google ile tek dokunuşta giriş ve tam ekran başarım kutlamaları.',
    screens: ['/app-screens/basarim-kutlama.png', '/app-screens/giris.png'],
    bg: 'linear-gradient(135deg, #ecfdf5 0%, #eff6ff 55%, #fef9c3 100%)',
  },
];

export default function App() {
  return <main className="section-frame">
    <div className="container">
      <section className="latest" aria-labelledby="latest-title">
        <h1 id="latest-title">Uygulamadaki yenilikler</h1>
        <ul className="posts">
          {posts.map(post => <li key={post.slug}>
            <article className="post">
              <a href="#detaylar">
                <div className="post-content">
                  <div className="post-media">
                    <div
                      className="image-container"
                      style={{
                        background: post.bg,
                        aspectRatio: '2160 / 1140',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        gap: '18px',
                        padding: '18px 24px 0',
                        overflow: 'hidden',
                      }}
                    >
                      <img
                        src={post.screens[0]}
                        alt={post.title}
                        style={{
                          width: '34%',
                          height: 'auto',
                          borderRadius: '18px 18px 0 0',
                          boxShadow: '0 14px 36px rgba(15, 23, 42, 0.16)',
                          transform: 'translateY(10px) rotate(-2deg)',
                        }}
                      />
                      <img
                        src={post.screens[1]}
                        alt=""
                        style={{
                          width: '34%',
                          height: 'auto',
                          borderRadius: '18px 18px 0 0',
                          boxShadow: '0 14px 36px rgba(15, 23, 42, 0.16)',
                          transform: 'translateY(22px) rotate(2deg)',
                        }}
                      />
                    </div>
                    <p className="date">Yayınlandı · {post.date}</p>
                  </div>
                  <div className="post-copy">
                    <h2>{post.title}</h2>
                    <p className="description">{post.description}</p>
                  </div>
                </div>
              </a>
            </article>
          </li>)}
        </ul>
      </section>
    </div>
  </main>;
}
