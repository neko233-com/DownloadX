#!/bin/bash
# Register the host in the current user's Chrome and Edge profiles.
set -euo pipefail
if [[ "$(uname -s)" != Darwin ]]; then echo 'macOS only' >&2; exit 1; fi
app="${1:-/Applications/DownloadX.app}"
host="$app/Contents/MacOS/downloadx-host"
if [[ ! -x "$host" ]]; then echo "Host not found: $host" >&2; exit 1; fi
for browser in 'Google/Chrome' 'Microsoft Edge'; do
  dir="$HOME/Library/Application Support/$browser/NativeMessagingHosts"
  mkdir -p "$dir"
  tmp="$(mktemp "$dir/.downloadx.XXXXXX")"
  /usr/bin/plutil -create xml1 "$tmp"
  /usr/bin/plutil -insert name -string com.neko233.downloadx "$tmp"
  /usr/bin/plutil -insert description -string 'DownloadX native messaging host' "$tmp"
  /usr/bin/plutil -insert path -string "$host" "$tmp"
  /usr/bin/plutil -insert type -string stdio "$tmp"
  /usr/bin/plutil -insert allowed_origins -json '["chrome-extension://pdlpjmbjgipkbjekncinhchgbahpgbng/"]' "$tmp"
  /usr/bin/plutil -convert json "$tmp"
  mv -f "$tmp" "$dir/com.neko233.downloadx.json"
  echo "Registered $browser host in $dir"
done
