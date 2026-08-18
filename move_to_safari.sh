#!/bin/bash
# Move Chrome's active tab to Safari. Bind via skhd.

set -u

url=$(osascript -e 'tell application "Google Chrome"
  if (count of windows) is 0 then return ""
  if (count of tabs of front window) is 0 then return ""
  return URL of active tab of front window
end tell' 2>/dev/null)

# Nothing to move, or a URL Safari can not open.
case "$url" in
  http://*|https://*) ;;
  *) exit 0 ;;
esac

open -a Safari "$url" || exit 1

osascript -e 'tell application "Google Chrome" to close active tab of front window' >/dev/null 2>&1
