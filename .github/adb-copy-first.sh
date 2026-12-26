#!/bin/bash
# For the CI emulator with Android 7: "adb install" streams the package there and can hang without an end.
# Puts a small adb in front of the real one that copies the package to the phone first and installs it then.
set -euo pipefail
adb=$(readlink -f "$(command -v adb)")
[ -e "$adb.real" ] && exit 0
mv "$adb" "$adb.real"
cat > "$adb" <<'ADB'
#!/bin/bash
args=()
for a in "$@"; do
  args+=("$a")
  [ "$a" = install ] && args+=(--no-streaming)
done
exec "$0.real" "${args[@]}"
ADB
chmod +x "$adb"
