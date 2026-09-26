# Conventions

Rules every script in this repository follows. They exist so that a new
script fits in without discussion, and so that a user who has read one
script can read any of them.

## One folder per script

```
scripts/<category>/<script-name>/
    <script-name>.ahk
    README.md
```

Categories in use: `focus`, `window`, `macros`. Add one when a script
genuinely does not fit. Do not stretch an existing category to
breaking point.

Folder and file names are `kebab-case` and identical to each other.

## Self-contained files, deliberately

A script is **one `.ahk` file that runs on its own**. No `#Include`, no
shared runtime dependency.

This costs some duplication: the status-banner helper, for instance,
appears in more than one script. That is a conscious trade. The people
who use this repository want to grab one script, not clone a framework, and
"download this file and double-click it" is an instruction that cannot go
wrong.

`lib/` holds the reusable versions of those blocks as reference and
copy-paste source. It is documentation, not a dependency.

## Every script starts with a header block

```ahk
#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
;  script-name
;  One sentence on what it does.
;
;  Scope        one game only / any game with <behaviour> / any Windows program
;  Hotkeys      Key          what it does
;               Ctrl+Alt+Q   exit the script
;  Admin        yes / no / optional
;  Tested with  Game names
;  Repo         https://github.com/Vermillion203/ahk-game-scripts
; ============================================================================
;
;  A few paragraphs on the problem being solved and why the approach works.
;  This is the part people actually learn from. Do not skip it.
;
; ============================================================================
```

## Configuration lives in one labelled block

Directly after the header, before any code:

```ahk
; ---------------------------------------------------------------- CONFIGURATION

; What this does, and when you would change it.
SETTING_NAME := value

; ------------------------------------------------------------ END CONFIGURATION
```

Rules:

- `UPPER_SNAKE_CASE` for configuration, `camelCase` for everything else.
- Every setting gets a comment explaining *when you would change it*, not
  just what it is.
- Durations are named `..._MS` and given in milliseconds.
- **No magic numbers below the configuration block.** If a number matters,
  it belongs up there.

Users edit the file directly. That is fine and normal for AutoHotkey. Do not
build a settings GUI.

## AutoHotkey v2 only

v1 is end-of-life and the two versions are not compatible. `#Requires
AutoHotkey v2.0` goes on line 1 of every script so a v1 interpreter fails
with a clear message instead of a confusing syntax error.

## Scope hotkeys to the game

Game hotkeys must exist only while the game is focused, via
`HotIfWinActive("ahk_exe " GAME_PROCESS)` or a `HotIf` callback. A user
should be able to leave the script running while typing in a browser.

Global hotkeys are for the script's own controls, such as exit and on/off,
and for scripts whose job is any window rather than one game. The controls
use a `Ctrl+Alt+…` combination that games do not bind.

## Every script can be exited

`^!q::ExitApp()` in every script. `#SingleInstance Force` so re-running
replaces the old instance rather than stacking up.

## Comment the *why*

```ahk
; Bad
SetTimer(Pulse, 20)   ; start a timer with a 20 ms period

; Good
; While Alt is held the task switcher keeps taking focus back, so a single
; message gets overwritten. Re-post until the user lets go.
SetTimer(Pulse, PULSE_INTERVAL_MS)
```

Non-obvious Windows API constants get named in a comment: `;
MONITOR_DEFAULTTONEAREST = 2`, `; +E0x08000000 is WS_EX_NOACTIVATE`.

## Fail quietly, never loudly

Games are fullscreen. A `MsgBox` behind a fullscreen window is an invisible
modal that hangs the script. Wrap operations that can throw, meaning
anything touching another process's windows, in `try` and return. Only
genuinely fatal startup problems may use `MsgBox`.

For user feedback use a `NoActivate` borderless banner (see
[../lib/Toast.ahk](../lib/Toast.ahk)), never a `ToolTip` or a sound.

## Text encoding and line endings

UTF-8 with CRLF, enforced by [`.gitattributes`](../.gitattributes) and
[`.editorconfig`](../.editorconfig).

If a script contains non-ASCII characters, save it as **UTF-8 with BOM**.
Without the BOM, AutoHotkey may read the file as the system ANSI codepage
and mangle them. Sticking to ASCII in script source avoids the issue
entirely, which is why all UI strings here are English and plain.

## Always state the scope

Every script says, in its header block **and** as the first section of its
README, whether it is tied to one game or generally useful, and why.

The distinction matters more than it looks. A script that fixes a common
engine behaviour helps anyone with that behaviour, and someone should be
able to add their game to it in one line. A script built around one game's
feature is dead weight to everyone else, and saying so up front respects
their time. Both kinds belong here; pretending a game-specific script is
general does not.

The honest test: ask what does the actual work. If the script contributes
the whole mechanism, it is probably general. If a game feature does the work
and the script only drives it, it is specific to that game, so name the
feature.

Where a script is general but useless until configured, say that too, and
say what has to change.

## Every script has a README

Use [../templates/new-script-README.md](../templates/new-script-README.md).
It must cover: the scope, the problem, how the script solves it, the hotkey
table, the configuration table, whether admin rights are needed, which games
it was tested with, and an anti-cheat note.

Where behaviour depends on anything outside the script's control, such as
server round trips, hardware speed or other software, say so and give a
realistic success rate. A user who knows a macro fails one time in ten will
shrug at the tenth; one who was promised reliability files a bug.

Then add one row to the table in the root [README](../README.md), including
the *Works with* column.

## Documentation describes the current state

A README says how the thing works now. Not how it came to exist, not what an
earlier version did differently, not which approach was tried first. Where
an old design genuinely explains a current decision, state the decision and
the reason, without the history.

The same goes for a changelog: it says what a user gets, not which
intermediate steps failed.

Drop framing that talks about the text instead of the subject. "To be clear
about what this does", "it is worth knowing that", "this is a deliberately
basic script": delete the frame and keep the sentence. If a point is worth
making, make it.

Commit messages follow the same rule. The subject records what changed as a
statement rather than an instruction, and the body says what things look
like now.

## Sources: few, and only ones worth clicking

A link in a README is a recommendation whether or not it was meant as one.
Keep the list short and prefer, in this order: the developer's own site or
forum, the game's platform (Steam discussions), an established community
wiki, a reputable mod host. Avoid content farms and SEO guide sites, however
convenient the snippet was.

Check that a link actually loads before committing it, and that it still
says what you claim. Game forums get migrated and old threads vanish. Where
a claim rests on a player report rather than documentation, say so in the
same line.

When no decent source exists, write the claim as an observation and label it
as one. That is better than propping it up with a bad link.

## Checklist before opening a PR

- [ ] `#Requires AutoHotkey v2.0` on line 1
- [ ] Header block filled in, including `Scope`
- [ ] README opens with a *Scope* section
- [ ] Configuration block, every setting commented
- [ ] Hotkeys scoped to the game
- [ ] `^!q::ExitApp()` present
- [ ] No magic numbers outside the configuration block
- [ ] Syntax-checked (see [CONTRIBUTING.md](../CONTRIBUTING.md))
- [ ] Script README written
- [ ] Row added to the root README table
- [ ] No commentary about the writing, in the files or the commit message
