# Keypop 🩷

Little floating keycaps for your Mac desktop. No window, no background — just cute 3D pixel keys that do things.

![Keypop keys](docs/keypop.png)

| Key | What it does |
|---|---|
| **COPY** | Copies what you have selected (⌘C) |
| **PASTE** | Pastes (⌘V) |
| **▶ MUSIC** | Brings your music app to the center — click again to send it back to the side (the music keeps playing). Works with **YouTube Music, Spotify or Apple Music**: pick yours in the menu bar heart → *Music key opens* |
| **★** | Next window — with Stage Manager it brings the next window from the side strip to the center (keep pressing to cycle through all of them) |
| **♡** | Just for decoration (for now!) |

- Click a key to use it — it works on the app you're in, Keypop never steals the focus.
- **Drag any key** to move the keys around your screen.
- The **pixel heart in the menu bar** lets you hide/show the keys, keep them on top, pick a **color** (Pink, Blue or Navy), choose your music app, or quit.

## Install

1. Download **Keypop.zip** from [Releases](../../releases/latest) and unzip it.
2. Drag **Keypop.app** into your **Applications** folder and open it.
3. macOS will say it can't verify the app (it's a free app, not from the App Store). Go to
   **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
4. Allow **Accessibility** when asked (System Settings → Privacy & Security → Accessibility → turn on Keypop).
   This is what lets the COPY and PASTE keys press ⌘C / ⌘V for you.

Works on macOS 13 Ventura or newer, Apple Silicon and Intel.

## Windows (beta) 🪟

There's a Windows version too, with the same keys, colors and music choices!

1. Download **Keypop-Windows.zip** from [Releases](../../releases) and unzip it.
2. Open **Keypop.exe**. If Windows shows *"Windows protected your PC"*, click **More info → Run anyway** (it's a free app without a paid certificate).
3. The keys appear in the bottom-right corner. The **pixel heart next to the clock** (click the ^ arrow if you don't see it) has the menu: hide/show, always on top, **Color**, **Music key opens** and Quit.

On Windows: **★** switches to the next window (like Alt+Esc), and **▶ MUSIC** opens your music app, and a second click minimizes it (the music keeps playing).
It's a beta: if something doesn't work, tell me in the community! 💌

Works on Windows 10 and 11 (64-bit), nothing to install.

## Want your own keys?

This version has my keys. Want different keys or functions? Ask me in the community 💌 — or build your own:

```bash
# needs Xcode
git clone https://github.com/jungcookgf/keypop.git && cd keypop
# change the keys in Sources/Keypop/Keys.swift, then:
./scripts/build-app.sh
```

Made with love by [@jungcookgf](https://github.com/jungcookgf) ✨
