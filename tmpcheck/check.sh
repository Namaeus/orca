#!/bin/bash
V=$1; R=$PWD; T=$RUNNER_TEMP/c; mkdir -p $T
xcrun clang -dynamiclib -framework AppKit -fobjc-arc tmpcheck/hook.m -o $T/hook.dylib
xcrun clang -framework AppKit -framework CoreGraphics -F/System/Library/PrivateFrameworks -framework SkyLight -fobjc-arc tmpcheck/probe.m -o $T/probe
cp -RL node_modules/electron/dist/Electron.app $T/ReopenCI.app 2>/dev/null || cp -R node_modules/electron/dist/Electron.app $T/ReopenCI.app
P=$T/ReopenCI.app/Contents/Info.plist
plutil -replace CFBundleIdentifier -string dev.reopencheck.ci $P; plutil -replace CFBundleDisplayName -string ReopenCI $P
codesign -s - -f --deep $T/ReopenCI.app 2>/dev/null
key(){ osascript -e "tell application \"System Events\" to key code $1 using control down"; sleep 2; }
start(){ # profile action probe-at
  mkdir -p $1/home
  open -n -a $T/ReopenCI.app --stdout $T/out.log --stderr $T/err.log --env HOME=$1/home --env ORCA_E2E_USER_DATA_DIR=$1 --env ORCA_E2E_HOME_DIR=$1/home --env ORCA_E2E_FOREGROUND=1 --env ORCA_DISABLE_MACOS_LOGIN_SHELL=1 --env DO_NOT_TRACK=1 --env CHECK_DO=$2 --env DYLD_INSERT_LIBRARIES=$T/hook.dylib --args $R --use-mock-keychain --password-store=basic
  sleep $3; $T/probe; screencapture -x $T/shot-$V-$4.png
  for i in $(seq 1 60); do pgrep -f "ReopenCI.app/Contents/MacOS/Electron" >/dev/null || break; sleep .5; done; sleep 1.5
}
sw_vers -productVersion; $T/probe
osascript -e 'tell application "System Events" to key code 126 using control down'; sleep 3
osascript <<'A'
tell application "System Events" to tell process "Dock"
  set mc to group "Mission Control"
  set b to group "Spaces Bar" of group 1 of mc
  click button 1 of b
end tell
A
sleep 2; osascript -e 'tell application "System Events" to key code 53'; sleep 2; echo "after adding a desktop:"; $T/probe
for keep in unset true; do
  [ $keep = true ] && defaults write dev.reopencheck.ci NSQuitAlwaysKeepsWindows -bool true
  echo "#### build=$V  keep-windows-on-quit=$keep"
  D=$(mktemp -d /tmp/f.XXXX); echo "full screen, before"; start $D full 16 full-$keep-1; echo "full screen, after restart"; start $D none 15 full-$keep-2
  D=$(mktemp -d /tmp/m.XXXX); echo "minimized, before"; start $D mini 13 mini-$keep-1; echo "minimized, after restart"; start $D none 15 mini-$keep-2
  D=$(mktemp -d /tmp/d.XXXX); key 124; echo "desktop 2, before"; start $D move 15 desk-$keep-1; key 123; echo "back on desktop 1:"; $T/probe; echo "desktop 2, after restart"; start $D none 15 desk-$keep-2
done
tail -5 $T/err.log
