const posts = [
  {
    slug: 'cikmis-kelimeler',
    date: '25 Aralık 2026',
    title: '3.900 Kelime, 3.000’den Fazlası Gerçekten Çıkmış',
    description: 'Kartın altında “Çıkmış soru · YDS 2021/2” ya da “12 sınavda” yazar. YDS’de önce çıkmış kelimeler gelir.',
    screens: ['/app-screens/kart.png', '/app-screens/kelime.png'],
    bg: 'linear-gradient(135deg, #eef4ff 0%, #e0edff 55%, #f5f0ff 100%)',
  },
  {
    slug: 'dokulen-kelimeler',
    date: '25 Aralık 2026',
    title: 'Öğrendiğin Kelimeler Profiline Dökülüyor',
    description: 'Kelimeler yukarıdan düşüp yığılır. Telefonu eğince kayar, sallayınca zıplar; ilk açılışta da öyle.',
    screens: ['/app-screens/profil.png', '/app-screens/giris.png'],
    bg: 'linear-gradient(135deg, #fff3eb 0%, #f5f0ff 55%, #ecfdf5 100%)',
  },
  {
    slug: 'cizim-arka-planlar',
    date: '25 Aralık 2026',
    title: '14 Çizim Arka Plan, Açık ya da Koyu',
    description: 'Kelime Treni, Posta Kuşları ve 12 sahne daha. Görünümü sen seç: açıkta kemik rengi, koyuda kömür rengi olur.',
    screens: ['/app-screens/arkaplan.png', '/app-screens/profil-dark.png'],
    bg: 'linear-gradient(135deg, #f8f3e8 0%, #eef4ff 60%, #e7e5f5 100%)',
  },
  {
    slug: 'ikon-widget-basarim',
    date: '24 Aralık 2026',
    title: '10 Uygulama İkonu, Widget ve 12 Başarım',
    description: 'Günün kelimesini ana ekranda gör, uygulamanın ikonunu değiştir, seriler için animasyonlu rozetler topla.',
    screens: ['/app-screens/basarim-kutlama.png', '/app-screens/basarimlar.png'],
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
