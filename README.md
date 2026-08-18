# move_to_safari

A one-keystroke hotkey that yanks the active Chrome tab into Safari and closes it in Chrome.

## Why this exists

**AirPods Pro spatial audio.**

On macOS, Apple's spatialized audio with head tracking is a system feature that only kicks in for
apps that render audio through the frameworks it hooks into. Safari does. Chrome does not — it
drives Core Audio directly, so a YouTube video playing in Chrome comes out as flat, plain stereo
even when the AirPods are set to "Spatialized Stereo" and the Control Center toggle says head
tracking is on.

The practical result: the same video sounds noticeably wider, more room-like, and stays anchored to
the screen when you turn your head *only* in Safari. Chrome playback sounds like ordinary headphones.

The problem is that Chrome is the browser you actually live in. Links arrive there, tabs pile up
there, and manually copying a URL over to Safari every time you want to watch something is enough
friction that you just don't bother — you settle for worse audio.

So: bind this script to a key. Hit the key while a YouTube video (or anything else) is in the front
Chrome tab, and it reopens in Safari and disappears from Chrome. Zero copy-paste, and you get the
spatial mix on everything you actually sit down to watch.

## What it does

`move_to_safari.sh`:

1. Asks Chrome (via AppleScript) for the URL of the active tab in the front window.
2. Bails out silently if there is no window, no tab, or the URL is not `http://` / `https://`
   (Safari can't meaningfully open `chrome://settings`, `devtools://`, etc.).
3. `open -a Safari "$url"` — hands the URL to Safari, which focuses it.
4. Closes the tab in Chrome, so you don't end up with the video playing twice.

It's deliberately dumb and fast: no dependencies beyond what ships with macOS, no state, no config
file. About 15 lines of shell.

### Known limitations

- **Playback position is not carried over.** Safari opens the video from the beginning. Getting the
  current timestamp would require scraping the page's `<video>` element through Chrome's JavaScript
  automation, which needs "Allow JavaScript from Apple Events" enabled in Chrome's Develop menu.
  Not worth it for the usual case of "I'm about to start watching this."
- **Chrome only.** Hardcoded to `Google Chrome`. If you use Brave/Arc/Edge, change the two
  `tell application` lines to that app's name — they're all Chromium and speak the same AppleScript.
- **Front window only.** It moves the active tab of the frontmost Chrome window, not every tab.

## Requirements

- macOS
- Google Chrome
- Safari (ships with macOS)
- [skhd](https://github.com/koekeishiya/skhd) — a lightweight hotkey daemon, for the keybinding
- Homebrew (to install skhd)

## Install

### 1. Get the script

```sh
git clone https://github.com/mayaanhafeez/move_to_safari.git ~/personal/move_to_safari
chmod +x ~/personal/move_to_safari/move_to_safari.sh
```

Verify it works before wiring up a hotkey — open a page in Chrome, then run:

```sh
~/personal/move_to_safari/move_to_safari.sh
```

The first run will trigger a macOS permission prompt (see [Permissions](#permissions) below).

### 2. Install skhd

```sh
brew install koekeishiya/formulae/skhd
```

### 3. Bind a key

Add a line to `~/.skhdrc` (create the file if it doesn't exist):

```sh
# Move the active Chrome tab to Safari (for AirPods Pro spatial audio)
cmd + shift - s : ~/personal/move_to_safari/move_to_safari.sh
```

Pick whatever chord you like — just make sure it isn't already claimed by Chrome or macOS.
`cmd + shift - s` is Chrome's "Save page as…" replacement-free in most setups; if it collides,
`hyper - y` or `cmd + alt - s` are safe bets.

skhd's modifier syntax, for reference:

| Token   | Key            |
| ------- | -------------- |
| `cmd`   | ⌘              |
| `shift` | ⇧              |
| `alt`   | ⌥ (option)     |
| `ctrl`  | ⌃ (control)    |
| `hyper` | ⌘ + ⇧ + ⌥ + ⌃  |

Modifiers are joined with `+`, and separated from the key with ` - `.

### 4. Start skhd as a service

```sh
skhd --start-service
```

This registers a launchd agent so skhd comes back automatically after a reboot.

Other service commands you'll want:

```sh
skhd --restart-service   # after editing ~/.skhdrc
skhd --stop-service
```

You can also run `skhd` in the foreground while debugging — it prints parse errors for `~/.skhdrc`
straight to the terminal, which is much easier than digging through logs.

### Permissions

macOS will gate this in two places. Both prompts appear the first time the relevant action runs;
if you dismissed one, grant it manually in **System Settings → Privacy & Security**.

- **Accessibility** → add `skhd`. Without this, skhd can't observe keystrokes and no hotkey fires.
  If you installed skhd via Homebrew, the binary to add is `/opt/homebrew/bin/skhd`.
- **Automation** → whichever process runs the script (`skhd`, or your terminal when testing by
  hand) needs a checkmark for **Google Chrome**. This is what lets the AppleScript read the tab URL
  and close it. Without it, the script exits silently doing nothing.

After granting Accessibility, restart the daemon:

```sh
skhd --restart-service
```

### 5. Set AirPods to spatial audio

The script only gets the video into Safari — you still need spatial audio turned on:

1. Put the AirPods Pro in and start playing something.
2. Open **Control Center** → click the volume slider's name / the AirPods tile.
3. Choose **Spatialize Stereo** with **Head Tracking** on (or **Spatial Audio → Fixed** if you'd
   rather the soundstage not follow your head).

This setting is remembered per app, so set it once while Safari is the thing playing audio.

## Troubleshooting

**The hotkey does nothing at all.**
skhd isn't running or lacks Accessibility. Check with `skhd --start-service` and confirm
`/opt/homebrew/bin/skhd` is checked under Privacy & Security → Accessibility. Then
`skhd --restart-service`.

**The hotkey fires but nothing happens.**
Automation permission for Chrome is missing, or the front tab's URL isn't `http(s)`. Run the script
directly from a terminal — you'll get the permission prompt, and you can add `set -x` at the top of
the script to see exactly which step exits.

**Safari opens the page but Chrome keeps its tab.**
The close step is best-effort (`2>/dev/null`) so a failure there never blocks the move. It usually
means Automation permission was granted after the script had already been running; restart skhd.

**Still flat audio in Safari.**
Confirm the *Safari* audio session is what Control Center is showing — the spatial-audio toggle is
per-app, so if Chrome is still playing something in the background you may be looking at Chrome's
setting. Also note that spatial audio needs a stereo (or better) source; some content is genuinely mono.

## License

MIT
