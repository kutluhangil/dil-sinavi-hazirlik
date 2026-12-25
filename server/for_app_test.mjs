// The real server with made-up proofs, for app/test/server_cloud_test.dart: the ID token is the name of the user.
import { makeServer } from './app.mjs';
import { Store } from './store.mjs';
import { Refused } from './tokens.mjs';

const tokens = {
  read: async (provider, idToken) => {
    if (idToken === 'bad') throw new Refused('form');
    return { provider, subject: idToken, email: `${idToken}@example.com` };
  },
  revokeApple: async (code) => code === 'code',
};
const server = makeServer({ store: new Store(':memory:'), tokens });
server.listen(0, '127.0.0.1', () => console.log(server.address().port));
