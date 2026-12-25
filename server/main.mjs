import { makeServer } from './app.mjs';
import { Store } from './store.mjs';
import { Tokens } from './tokens.mjs';

const env = process.env, client = 'app.dilsinavihazirlik';
const store = new Store(env.DB_FILE ?? '/data/hesaplar.sqlite');
const tokens = new Tokens({
  audiences: { apple: [client], google: (env.GOOGLE_CLIENT_IDS ?? '').split(',').filter(Boolean) },
  apple: env.APPLE_KEY && env.APPLE_KEY_ID ? { team: env.APPLE_TEAM_ID, keyId: env.APPLE_KEY_ID, key: Buffer.from(env.APPLE_KEY, 'base64').toString('utf8'), client } : null,
});

const tidy = () => {
  try {
    store.tidy(env.BACKUP_DIR);
  } catch (e) {
    console.error(`daily work failed: ${e.message}`);
  }
};
tidy();
setInterval(tidy, 3600e3);

const server = makeServer({ store, tokens });
server.listen(Number(env.PORT ?? 8080), () => console.log(`ready, apple key: ${tokens.apple ? 'yes' : 'no'}`));
for (const s of ['SIGTERM', 'SIGINT']) {
  process.on(s, () => server.close(() => {
    store.close();
    process.exit(0);
  }));
}
