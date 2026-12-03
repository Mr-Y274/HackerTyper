# HackerTyper

A **fake** macOS “hacker IDE” toy — mash the keyboard and dramatic Python appears while a terminal pane pretends to run exploits.

Inspired by [hackertyper.net](https://hackertyper.net/). Pure joke / **Attrappe**. Nothing real hacks anything. No network calls. No credentials. No malware.

> **Disclaimer:** This is a theatrical demo for impressing friends. It does **not** scan, sniff, SSH, exploit, or connect to anything. The “ShadowNet” script and terminal output are preloaded fiction.

## Requirements

- macOS 12+
- Xcode Command Line Tools (`xcode-select --install`) so `swiftc` is available

## Build & run

```bash
git clone https://github.com/Mr-Y274/HackerTyper.git
cd HackerTyper
chmod +x scripts/build.sh
./scripts/build.sh
open dist/HackerTyper.app
```

Or install the built app somewhere convenient:

```bash
./scripts/build.sh ~/Desktop/HackerTyper.app
open ~/Desktop/HackerTyper.app
```

### Double-click

After building, double-click `HackerTyper.app`. If macOS Gatekeeper complains (unsigned / ad-hoc signed):

1. Right-click the app → **Open** → **Open**, or  
2. `xattr -cr path/to/HackerTyper.app`

## How to use

| Action | Effect |
|--------|--------|
| Any keys | Types fake “movie hacker” Python into the editor (~1 char/key) |
| **Tab** | Accepts gray ghost autocomplete when shown |
| **Esc** | Resets editor + terminal |
| First key | Starts the independent fake terminal “run” (spinner / progress) |

Typing only fills the editor. The bottom terminal animates on its own after the first keypress.

## What’s inside

```
HackerTyper/
├── src/main.swift          # Native WKWebView window (Cocoa)
├── Resources/index.html    # Fake VS Code UI + typer logic
├── Info.plist
├── scripts/build.sh        # Builds .app + ad-hoc codesign
└── README.md
```

## License

MIT — see [LICENSE](LICENSE).
