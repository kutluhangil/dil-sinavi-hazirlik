// For somebody who asks by mail to delete their account:
//   docker --context macmini exec -it hafizamda-api-api-1 node admin.mjs find ADDRESS
//   docker --context macmini exec -it hafizamda-api-api-1 node admin.mjs delete ACCOUNT_ID
import { Store } from './store.mjs';

const [what, value] = process.argv.slice(2), store = new Store(process.env.DB_FILE ?? '/data/hesaplar.sqlite');
if (what === 'find' && value) {
  for (const u of store.byEmail(value)) console.log(u.id, u.provider, new Date(u.created_at).toISOString().slice(0, 10));
} else if (what === 'delete' && value) {
  store.deleteUser(value);
  console.log('deleted');
} else {
  console.log('find ADDRESS | delete ACCOUNT_ID');
}
store.close();
