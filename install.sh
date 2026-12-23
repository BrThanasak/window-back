#!/bin/sh
# Builds window-back, installs it and starts it now and at every login.
# Remove it with: ./install.sh remove
set -e
cd "$(dirname "$0")"
case ${1:-} in ""|remove) ;; *) echo "usage: ./install.sh [remove]"; exit 1;; esac
label=local.window-back
bin=$HOME/.local/bin/window-back
log=$HOME/Library/Logs/window-back.log
plist=$HOME/Library/LaunchAgents/$label.plist
[ "${1:-}" = remove ] || swiftc -O window-back.swift -o window-back
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null && sleep 1 || true
if [ "${1:-}" = remove ]; then rm -f "$plist" "$bin"; echo "removed window-back"; exit; fi
mkdir -p "$HOME/.local/bin" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
install -m 755 window-back "$bin"
cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array><string>$bin</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
  <key>StandardOutPath</key><string>$log</string>
  <key>StandardErrorPath</key><string>$log</string>
</dict></plist>
PLIST
plutil -lint -s "$plist"
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "installed window-back"
