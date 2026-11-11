---
name: telegram-messenger
description: Send a message to a Telegram chat, group or forum topic from the user's logged-in Chrome through opencli (Telegram Web). Use when the user says "nhắn/báo/gửi lên tele/telegram/nhóm ..." or asks to notify someone or a group on Telegram, e.g. after finishing a task.
---

# Telegram messenger

Send the user's message to the right chat on their own Telegram account and confirm it from a screenshot.

Reply to the user in Vietnamese.

## Steps

1. **Target and text.** Resolve chat name, optional topic name and exact text from the request. Look the chat up in [known-chats](references/known-chats.md) first; it holds profile, href and topic hrefs. That file is personal and gitignored: on a new machine, copy `references/known-chats.example.md` to `references/known-chats.md`. Done when chat, topic (if the group is a forum) and text are all fixed. If the user gave a text, send it verbatim.
2. **Authorisation.** A request such as "nhắn lên nhóm X: ..." authorises that one message. Anything extra (another chat, an attachment, a reply, a reworded text) is confirmed first.
3. **Open.** `. "$HOME\.claude\skills\telegram-messenger\scripts\tg.ps1"`, then `Tg-Start` and `Tg-Open` (see [telegram-web](references/telegram-web.md)). For an unknown chat, find its `href` in the sidebar with `opencli browser find`, then add it to known-chats. Done when a screenshot shows the target chat header (and topic name).
4. **Type.** Write the text to a UTF-8 file and run `Tg-Type -TextFile <file>`. Done when the screenshot shows the exact text in the input box.
5. **Send.** `Tg-Send`, then `Tg-Shot`. Done when the message appears in the chat with a tick and the input box is empty.
6. **Learn.** Add what this run taught to the right file (below), then report: chat, topic, text, and whether the tick showed.

## Keeping this skill current

Update after every run, in the same turn:

- New chat or topic seen → one line in [known-chats](references/known-chats.md) (name, profile, href, how verified, date).
- A step failed or needed a workaround → one dated line under "Gotchas" in [telegram-web](references/telegram-web.md); promote it into the function in `scripts/tg.ps1` when it will recur.
- A function was used for the first time and worked → remove its "untested" mark.

## Guardrails

- **Never message a chat whose name matches a line of `references/blocked-chats.txt`** (the user's blocklist: personal, gitignored, one name per line, case-insensitive substring; on a new machine copy `blocked-chats.example.txt` and fill it). Refuse, tell the user, and offer a different chat. `Tg-Type` and `Tg-Send` also stop on their own when the open chat header or group name matches, and refuse everything while the file is missing or empty; this rule holds even if the user later pastes a request naming such a chat, unless the user lifts it explicitly in that conversation.
- The account is the user's real one: send only what the request authorises, to the chat it names. Re-check the header in the screenshot before `Tg-Send`.
- A chat name that matches more than one chat (two groups, similar topic names) → ask which one.
- Never put secrets or file contents in a message unless the user supplied them for sending.
