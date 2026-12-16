<div align="center">

<img src="assets/banner.gif" alt="Telegram Messenger: pixel-art rooftops at dusk with paper planes gliding across the sky, under the title and the line: any chat or topic, from your own Telegram Web" width="100%"/>

<br/>

![Claude Code](https://img.shields.io/badge/Claude%20Code-skill-1d8fd1?style=flat-square)
![Version](https://img.shields.io/badge/release-v1.0.0-161616?style=flat-square)
![OpenCLI](https://img.shields.io/badge/OpenCLI-%E2%89%A5%202.0-161616?style=flat-square)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-161616?style=flat-square)
![Platform](https://img.shields.io/badge/Windows-10%20%7C%2011-161616?style=flat-square)

**Say who and what. The message lands in the right chat, and a screenshot proves it.**

[Quick start](#-quick-start) · [How it works](#-how-it-works) · [Guardrails](#-guardrails) · [Learning loop](#-learning-loop) · [Layout](#-repository-layout)

</div>

<br/>

## ✨ What it does

| | |
|---|---|
| 🎯 **Finds the target** | Resolves chat, forum topic and exact text from a plain request, using a chat book it keeps up to date. |
| 🌐 **Uses your own session** | Drives Telegram Web in your browser through OpenCLI. No bot token, no API keys, no third-party server. |
| ⌨️ **Types any language** | Sends Vietnamese and other non-ASCII text intact, by typing from a UTF-8 file. |
| 📸 **Proves delivery** | Checks a screenshot before sending (right header, exact text) and after (bubble with ✓✓, empty box). |
| 🧠 **Learns** | New chats, topics and workarounds are written back into its references in the same turn. |

<br/>

## 🧭 How it works

```mermaid
flowchart TD
    A[Request: chat, topic, text] --> B{In known-chats?}
    B -->|Yes| C[Open Telegram Web<br/>and click the chat]
    B -->|No| D[Find the chat in the sidebar] --> C
    C --> E[Screenshot: header matches?]
    E -->|No| X[Stop and ask]
    E -->|Yes| F[Type text from UTF-8 file]
    F --> G[Blocked-name guard]
    G --> H[Send, then screenshot]
    H --> I[Record new chat or gotcha]
```

<br/>

## 🚀 Quick start

### 1. Install

```bash
gh auth login && gh auth setup-git          # private repo
git clone https://github.com/duckop102/telegram-messenger-skill.git ~/.claude/skills/telegram-messenger
cd ~/.claude/skills/telegram-messenger/references
cp known-chats.example.md known-chats.md        # your chat book (gitignored)
cp blocked-chats.example.txt blocked-chats.txt  # chats it must never touch (gitignored), then edit it
```

### 2. Prepare the browser (one time)

| Requirement | Version | Why |
|---|---|---|
| [OpenCLI](https://github.com/jackwener/OpenCLI) + Browser Bridge extension | ≥ 2.0 | drives Telegram Web in your browser (Chrome or ego lite) |
| Node.js | 20.18+ | runs OpenCLI |
| Windows PowerShell | 5.1+ | `scripts/tg.ps1` helpers |
| Telegram Web, signed in | — | [web.telegram.org/a](https://web.telegram.org/a/), in the browser that has the extension |

```bash
npm i -g @jackwener/opencli
opencli doctor          # expect: Extension connected
opencli profile list    # note the contextId of the profile where Telegram is signed in
```

### 3. Check it (sends nothing)

```powershell
. "$HOME\.claude\skills\telegram-messenger\scripts\tg.ps1"
Tg-Start -Profile <contextId>                          # opens Telegram Web in the foreground
Tg-Shot  -Profile <contextId> -Out "$env:TEMP\tg.png"  # open the PNG: you should see your chat list
```

### 4. Ask Claude

```text
nhắn lên nhóm Team: build 1.2 đã lên store
báo lên topic Release của nhóm Team: hotfix xong rồi
```

<br/>

## 🛡 Guardrails

| Rule | How it is enforced |
|---|---|
| One request = one message | Anything extra (another chat, an attachment, a reworded text) is confirmed first. |
| Blocked chat names | `Tg-Type` and `Tg-Send` read the open chat header in the page and refuse when it matches `references/blocked-chats.txt`. No file, no sending: the guard fails closed. |
| Ambiguous names | Two chats with similar names → the agent asks which one. |
| No secrets | File contents and credentials are never sent unless you supplied them for sending. |

<br/>

## 🔁 Learning loop

| Event | Written to |
|---|---|
| New chat or topic | `references/known-chats.md`: name, profile, href, how verified, date |
| A step failed or needed a workaround | a dated line under *Gotchas* in `references/telegram-web.md` |
| The same fix twice | promoted into a function in `scripts/tg.ps1` |

`known-chats.md` and `blocked-chats.txt` are personal and **gitignored**: your chat list and blocklist stay on your machine. The repo ships `.example` templates.

<br/>

## 📁 Repository layout

```text
telegram-messenger/
├── SKILL.md                          # the skill Claude loads: steps, learning loop, guardrails
├── references/
│   ├── known-chats.example.md        # template for your local chat book
│   ├── blocked-chats.example.txt     # template for your local blocklist
│   └── telegram-web.md               # selectors, tested recipe, dated gotchas
├── scripts/
│   └── tg.ps1                        # Tg-Start, Tg-Open, Tg-Type, Tg-Send, Tg-Shot
└── assets/
    └── banner.gif
```

<br/>

## ⚠️ Known limits

- Native clicks need a visible window, so Telegram opens in the foreground.
- Opening a chat by URL hash does nothing in Telegram Web A; the skill clicks the sidebar link instead.
- Attachments, replies and reactions are not supported yet.

<br/>

## 📝 Changelog and license

Versions follow [SemVer](https://semver.org); see [CHANGELOG.md](CHANGELOG.md). Personal toolkit, not licensed for reuse.

<div align="center">
<br/>
<sub>Built for <a href="https://claude.com/claude-code">Claude Code</a> · Banner: original generated pixel art; text in <a href="https://fonts.google.com/specimen/Workbench">Workbench</a> (OFL)</sub>
</div>
