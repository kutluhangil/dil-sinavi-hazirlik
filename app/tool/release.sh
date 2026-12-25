#!/usr/bin/env bash
# Phase 7 release verification & build gate.
# Usage:
#   ./app/tool/release.sh --draft    # skips expert-word & legal --release gates (for internal/TestFlight builds)
#   ./app/tool/release.sh --release  # enforces every store gate (expert review + legal texts + builds)
set -euo pipefail

cd "$(dirname "$0")/../.."
MODE="${1:---release}"

echo "=== 1/6 Word tables ($MODE) ==="
if [ "$MODE" = "--release" ]; then
  python3 content/build.py --release
else
  python3 content/build.py
fi

echo "=== 2/6 Legal web pages ($MODE) ==="
if [ "$MODE" = "--release" ]; then
  python3 web/build.py --release
else
  python3 web/build.py
fi

echo "=== 3/6 Server rules ==="
(cd firebase/tests && npm ci && npm test)
(cd supabase/tests && npm ci && npm test)

echo "=== 4/6 Flutter analyze & test ==="
(cd app && flutter pub get --enforce-lockfile && flutter analyze && flutter test --exclude-tags shots)

echo "=== 5/6 Android release bundle ==="
(cd app && flutter build appbundle --release)

echo "=== 6/6 iOS release build ==="
if [ "$(uname -s)" = "Darwin" ]; then
  (cd app && flutter build ios --release --no-codesign)
else
  echo "Skipping iOS build on non-macOS host."
fi

echo "All release checks passed ($MODE)."
