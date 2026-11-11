# Telegram Web helper for opencli. Dot-source it, then call the functions.
#   . "$HOME\.claude\skills\telegram-messenger\scripts\tg.ps1"
#   Tg-Open  -Profile <id> -Href '#-100XXXXXXXXXX_NNN'
#   Tg-Type  -Profile <id> -Text 'Xin chào'      # types into the box, does NOT send
#   Tg-Shot  -Profile <id> -Out "$env:TEMP\tg.png"
#   Tg-Send  -Profile <id>                       # sends what is in the box
# Every function acts on the opencli session named $Session (default tg2).

$script:TgDir = Join-Path $env:TEMP 'tg-skill'
New-Item -ItemType Directory -Force $script:TgDir | Out-Null

# Blocklist: never type or send in a chat whose name contains any line of references/blocked-chats.txt
# (personal, gitignored; case-insensitive substring; lines starting with # are comments).
# Fail closed: a missing or empty file makes Tg-Type and Tg-Send refuse everything.
# The check runs inside the page; it reads the open chat header and the group name.
$script:TgBlockFile = Join-Path $PSScriptRoot '..\references\blocked-chats.txt'
$script:TgBlocked = @()
if (Test-Path $script:TgBlockFile) {
  $script:TgBlocked = @(Get-Content $script:TgBlockFile -Encoding UTF8 | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') })
}
if ($script:TgBlocked.Count -eq 0) {
  $script:TgGuardJs = "return 'BLOCKED: references/blocked-chats.txt is missing or empty, create it before sending';"
} else {
  # eval arguments must stay ASCII without double quotes, so names travel as char codes.
  $codes = ($script:TgBlocked | ForEach-Object { '[' + (([int[]][char[]]$_.ToLower()) -join ',') + ']' }) -join ','
  $script:TgGuardJs = "const names = [$codes].map(a => String.fromCharCode(...a)); const heads = [...document.querySelectorAll('.MiddleHeader, .fullName, .ChatInfo .title')].map(e => (e.innerText || '').toLowerCase()); if (names.some(n => heads.some(h => h.includes(n)))) return 'BLOCKED: chat name is on the blocklist';"
}

function Tg-Eval([string]$Profile, [string]$Js, [string]$Session = 'tg2') {
  # eval goes through a .cmd wrapper: keep JS in a UTF-8 file, ASCII only, no double quotes inside selectors.
  $f = Join-Path $script:TgDir 'eval.js'
  [IO.File]::WriteAllText($f, $Js, (New-Object Text.UTF8Encoding($false)))
  opencli --profile $Profile browser eval (Get-Content $f -Raw) --session $Session 2>$null
}

function Tg-Start([string]$Profile, [string]$Session = 'tg2') {
  opencli --profile $Profile browser open 'https://web.telegram.org/a/' --session $Session --window foreground *> $null
  Start-Sleep 12
}

function Tg-Open([string]$Profile, [string]$Href, [string]$Session = 'tg2') {
  # $Href is the chat link from the sidebar, e.g. '#-100XXXXXXXXXX' (group) then '#-100XXXXXXXXXX_NNN' (forum topic).
  foreach ($h in ($Href -split '_' | Select-Object -First 1), $Href | Select-Object -Unique) {
    $sel = "a[href='$h']"
    opencli --profile $Profile browser click $sel --session $Session 2>$null
    Start-Sleep 3
  }
}

function Tg-Type([string]$Profile, [string]$Text, [string]$TextFile, [string]$Session = 'tg2') {
  # Non-ASCII text must come from -TextFile (UTF-8): Windows PowerShell 5.1 reads a literal in a BOM-less script as ANSI and garbles it.
  if ($TextFile) { $Text = [IO.File]::ReadAllText($TextFile, (New-Object Text.UTF8Encoding($false))).TrimEnd("`r", "`n") }
  $codes = ($Text.ToCharArray() | ForEach-Object { [int]$_ }) -join ','
  $js = "(() => { $($script:TgGuardJs) const ed = document.getElementById('editable-message-text'); if (!ed) return 'no editor'; ed.focus(); document.execCommand('selectAll'); document.execCommand('delete'); document.execCommand('insertText', false, String.fromCharCode($codes)); return 'typed: ' + ed.innerText; })()"
  Tg-Eval $Profile $js $Session
}

function Tg-Shot([string]$Profile, [string]$Out, [string]$Session = 'tg2') {
  $o = opencli --profile $Profile browser screenshot --session $Session 2>$null | ConvertFrom-Json
  [IO.File]::WriteAllBytes($Out, [Convert]::FromBase64String($o.data))
  $Out
}

function Tg-Send([string]$Profile, [string]$Session = 'tg2') {
  $js = "(async () => { $($script:TgGuardJs) const ed = document.getElementById('editable-message-text'); if (!ed ||!ed.innerText.trim()) return 'editor empty'; const btn = [...document.querySelectorAll('button')].find(b => /send/i.test(b.getAttribute('aria-label') || '')); if (!btn) return 'no send button'; btn.click(); await new Promise(r => setTimeout(r, 2000)); return 'sent, editor now [' + ed.innerText.trim() + ']'; })()"
  Tg-Eval $Profile $js $Session
}
