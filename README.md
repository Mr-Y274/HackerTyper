# HackerTyper

A **fake** multi-window macOS “hacker IDE” toy — mash the keyboard, watch Exploit-Flow “Access Granted” moments, and see the network map light up.

Inspired by [hackertyper.net](https://hackertyper.net/). Pure joke / **Attrappe**. Nothing real hacks anything. No network calls. No credentials. No malware.

> **Disclaimer:** Theatrical demo for impressing friends. It does **not** scan, sniff, SSH, exploit, or connect to anything.

## Windows

| Window | What it fakes |
|--------|----------------|
| **IDE** | VS Code–style editor + terminal (idea “current”) |
| **Exploit-Flow** | Left payload staging, right live attack log with Access Granted |
| **Map + Terminal** | Horizontal left→right path with full-height lanes + terminal; 1–4 ways ahead, green trail / red divert |

On launch you get a multi-select dialog. Later: **Dock right-click**, **Window** menu, or **⌘O** / “Open Windows…”.

Cross-window sync: when Exploit-Flow (or the IDE chain) fires Access Granted/Denied, other open windows flash and update (map nodes, IDE banner/status).

## Icon

Static Matrix-rain ICNS in Finder; while running, the Dock tile animates falling green glyphs (theatrical).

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

Or:

```bash
./scripts/build.sh ~/Desktop/HackerTyper.app
open ~/Desktop/HackerTyper.app
```

### Gatekeeper

Ad-hoc signed. If macOS blocks open: right-click → **Open** → **Open**, or `xattr -cr path/to/HackerTyper.app`.

## How to use

| Action | Effect |
|--------|--------|
| Launch dialog | Pick IDE / Exploit-Flow / Map+Terminal (multi-select) |
| Dock right-click | Open any window later |
| Keys in IDE | Types fake movie-hacker Python (~1 char/key) |
| **Tab** | Accepts gray ghost autocomplete when shown |
| **Esc** | Resets the focused window’s theatrical state |
| First IDE key | Starts independent fake terminal run |

## Layout

```
HackerTyper/
├── src/main.swift              # Multi-window Cocoa + WKWebView + event bus
├── Resources/
│   ├── index.html              # IDE
│   ├── exploit-flow.html       # Exploit-Flow
│   ├── map-terminal.html       # Map + Terminal
│   └── shared.js               # Cross-window bridge
├── Info.plist
├── scripts/build.sh
└── README.md
```

## License

MIT — see [LICENSE](LICENSE).
