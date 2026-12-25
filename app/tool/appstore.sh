#!/bin/zsh
# Builds the App Store package with accounts switched on, signs it for distribution and, with --upload, sends it to App Store Connect.
# Usage: app/tool/appstore.sh [--upload]   (needs app/config/release.json and an Apple account signed in to Xcode)
# Uploading does not publish anything: a build is submitted for review by hand.
set -euo pipefail
cd "${0:A:h}/.."
[[ -f config/release.json ]] || { echo "app/config/release.json is missing: without it the app has no sign-in" >&2; exit 1; }
destination=export
[[ "${1:-}" == --upload ]] && destination=upload

out=build/appstore
rm -rf $out
mkdir -p $out
cat > $out/options.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>$destination</string>
  <key>teamID</key><string>524A9HK5YP</string>
  <key>signingStyle</key><string>automatic</string>
  <key>manageAppVersionAndBuildNumber</key><false/>
  <key>uploadSymbols</key><true/>
</dict></plist>
PLIST

flutter build ios --release --config-only --dart-define-from-file=config/release.json
xcodebuild -quiet -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release -destination "generic/platform=iOS" \
  -allowProvisioningUpdates -derivedDataPath $out/dd -archivePath $out/Hafizamda.xcarchive archive
xcodebuild -exportArchive -archivePath $out/Hafizamda.xcarchive -exportOptionsPlist $out/options.plist -exportPath $out/ipa -allowProvisioningUpdates
