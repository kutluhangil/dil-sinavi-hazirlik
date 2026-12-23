// Phase 6 load test (PLAN.md section 9): p95 < 100 ms for sync, league and friends RPCs.
// Usage: SUPABASE_URL=https://xxx.supabase.co SUPABASE_KEY=sb_publishable_... TEST_JWT=... k6 run supabase/tests/load.k6.js
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '20s', target: 20 },
    { duration: '40s', target: 50 },
    { duration: '15s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.01'],
    http_req_duration: ['p(95)<100'],
  },
};

const BASE = __ENV.SUPABASE_URL;
const KEY = __ENV.SUPABASE_KEY;
const JWT = __ENV.TEST_JWT;

export default function () {
  const headers = { apikey: KEY, authorization: `Bearer ${JWT}`, 'content-type': 'application/json' };
  const league = http.post(`${BASE}/rest/v1/rpc/league_table`, '{}', { headers });
  check(league, { 'league 200': (r) => r.status === 200 });

  const friends = http.post(`${BASE}/rest/v1/rpc/friends_table`, '{}', { headers });
  check(friends, { 'friends 200': (r) => r.status === 200 });

  const days = http.post(`${BASE}/rest/v1/rpc/my_days`, '{}', { headers });
  check(days, { 'days 200': (r) => r.status === 200 });

  sleep(0.5);
}
