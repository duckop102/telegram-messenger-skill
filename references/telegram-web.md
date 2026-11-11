# Telegram Web through opencli

## Connect

- `opencli profile list`: several Chrome profiles can be connected; Telegram is logged in on only one (record which one in `known-chats.md`). Pass `--profile <id>` on every call. If a profile shows "Log in to Telegram by QR Code", use the other one; if none is logged in, tell the user to log in.
- Open: `opencli --profile <id> browser open https://web.telegram.org/a/ --session tg2 --window foreground`, wait 12 s.
- `--window foreground` matters: native clicks fail with "Native input requires a visible browser page" on a background session.

## Tested recipe (2026-11-11, group topic)

1. Click the group: `opencli --profile <id> browser click "a[href='#-100XXXXXXXXXX']" --session tg2` (CSS selector click works; refs go stale because the chat list reorders).
2. Click the topic: same call with `a[href='#-100XXXXXXXXXX_NNN']`. Screenshot shows the topic header.
3. Type: `Tg-Type -TextFile msg.txt` (focus `#editable-message-text`, `execCommand('insertText')` with char codes).
4. Send: `Tg-Send` (JS `button.click()` on the button whose `aria-label` contains "Send").
5. `Tg-Shot` and read it: message bubble with a tick, input box empty.

## Gotchas

- 2026-11-11: setting `location.hash` or opening a URL with `#<chat>` does nothing; click the sidebar link instead.
- 2026-11-11: synthetic mouse events dispatched from `eval` do not open chats, but a plain `button.click()` does send.
- 2026-11-11: `opencli browser click` on the Send button fails (native input) when the window is not visible; use `Tg-Send`.
- 2026-11-11: non-ASCII text in a PowerShell literal or an `eval` argument is garbled (`Đã` becomes `Ä\u0090Ã£`). Keep message text in a UTF-8 file and type it by char codes, as `Tg-Type -TextFile` does.
- 2026-11-11: `eval` arguments go through a `.cmd` wrapper that strips double quotes; use single quotes in selectors, or filter in JS instead of attribute selectors with digits.
- Forum groups list topics in the sidebar; the chat-list row for the group only shows the first few topic names.
- Topic hrefs are `#<groupId>_<topicId>`; read them with a JS filter over `a` elements whose `href` contains the group id.

## Untested

- `Tg-Start` and `Tg-Open` as packaged functions (the same calls were run by hand).
- Sending to a plain chat (not a forum), replying to a message, attachments.
