#!/bin/zsh
# Builds and publishes the site to the home server: https://dil-sinavi.kutluhangil.dev
# Run on the Mac: site/deploy/deploy-server.sh   (needs site/deploy/tunnel.env, not in git)
set -euo pipefail

here=${0:A:h}
root=${here:h}
host=kutluhan@macmini-server
dir=/srv/data/apps/dil-sinavi
url=https://dil-sinavi.kutluhangil.dev
[[ -f $here/tunnel.env ]] || { echo "deploy/tunnel.env is missing" >&2; exit 1; }

cd "$root"
npm run build

ssh $host "mkdir -p $dir/site"
rsync -az --delete --exclude '.DS_Store' --exclude 'mockup.html' --exclude 'logo-mockup.html' "$root/dist/" "$host:$dir/site/"
scp -q "$here/nginx.conf" "$host:$dir/nginx.conf"

docker --context macmini compose -f "$here/compose.yaml" up -d --remove-orphans
docker --context macmini compose -f "$here/compose.yaml" exec -T site nginx -s reload

for i in {1..20}; do
  if curl -fsS --max-time 5 "$url/health" >/dev/null 2>&1; then
    echo "live: $url"
    exit 0
  fi
  sleep 3
done
echo "health check failed" >&2
exit 1
