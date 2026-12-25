#!/bin/zsh
# Tests and publishes the account server on the home server: https://hafizamda-api.kutluhangil.dev
# Run on the Mac: server/deploy.sh   (needs server/tunnel.env and server/AuthKey_*.p8, neither is in git)
set -euo pipefail
cd "${0:A:h}"
url=https://hafizamda-api.kutluhangil.dev
[[ -f tunnel.env ]] || { echo "server/tunnel.env is missing" >&2; exit 1; }

node --test server.test.mjs >/dev/null || { echo "the server tests fail: node --test server/server.test.mjs" >&2; exit 1; }

keys=(AuthKey_*.p8(N))
if (( $#keys == 1 )); then
  export APPLE_KEY_ID=${${keys[1]#AuthKey_}%.p8} APPLE_KEY=$(base64 < $keys[1] | tr -d '\n')
else
  echo "note: no Apple key (server/AuthKey_*.p8), so deleting an account cannot take back Apple's permission yet"
fi

ssh kutluhan@macmini-server 'mkdir -p -m 700 /srv/data/backups/hafizamda'
docker --context macmini compose up -d --build --remove-orphans

for i in {1..30}; do
  if curl -fsS --max-time 5 "$url/v1/health" >/dev/null 2>&1; then
    echo "live: $url"
    exit 0
  fi
  sleep 2
done
echo "health check failed" >&2
exit 1
