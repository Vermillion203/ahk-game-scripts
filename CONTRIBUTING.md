# Contributing

Scripts, fixes, and "I tested this on game X" reports are all welcome.

## Ways to contribute

**Report that a script works (or does not) on another game.** This is the
most useful thing you can do and it takes two minutes. Open an issue, or a
PR adding a row to the script's *Tested with* table.

**Fix something.** Wrong process name, a game that changed its executable, a
race condition: open a PR. Small fixes need no prior discussion.

**Add a script.** Open an issue first describing what it does. Not to
gatekeep, but because the answer is sometimes "that already exists as a
setting in the game" and that saves you the work.

## What belongs here

A script fits this repository if it:

- solves a real, recurring annoyance rather than being a demonstration of a
  technique
- is genuinely useful to someone who is not you
- is small enough to read in one sitting
- explains *why* it works, not just what it does

A script does not fit if it reads the game (pixel search, memory access,
OCR), plays the game for you, or is aimed at competitive multiplayer. See
[docs/safety.md](docs/safety.md).

## Requirements for a new script

Everything in [docs/conventions.md](docs/conventions.md) applies. In short:

1. `scripts/<category>/<script-name>/<script-name>.ahk` plus a `README.md`
2. AutoHotkey **v2** only, `#Requires AutoHotkey v2.0` on line 1
3. Self-contained: one file, no `#Include`
4. Header block and a labelled `CONFIGURATION` block
5. A `Scope` line in the header and a *Scope* section opening the README: is
   this tied to one game, or generally useful, and why?
6. Hotkeys scoped to the game with `HotIfWinActive`
7. `^!q::ExitApp()` so it can always be stopped
8. A row in the root [README](README.md) table, *Works with* column included

Start from [templates/new-script.ahk](templates/new-script.ahk) and
[templates/new-script-README.md](templates/new-script-README.md). They are
the conventions already applied.

## Testing your script

There is no test framework for AutoHotkey, so at minimum:

**Syntax-check it.** AutoHotkey v2 has a validate switch that parses without
running:

```bash
"%LOCALAPPDATA%\Programs\AutoHotkey\v2\AutoHotkey64.exe" /validate "path\to\script.ahk"
```

Exit code `0` means the syntax is clean. Anything else prints the error and
the line. The same check runs in CI on every push, so a script that fails
here will fail there.

**Load-test it.** Run the script and confirm it starts without an error
dialog. A syntax check does not catch mistakes that only surface when the
script actually loads.

**Test it in the game**, including the parts that are easy to skip:

- Does the exit hotkey work?
- Do your hotkeys leave other applications alone when the game is not
  focused?
- Does anything misbehave when the game is closed while the script runs?
- If the script needs admin rights, does it say so and elevate itself?

Say in your PR which games and which Windows version you tested on. "Tested
on one game, one machine" is an honest and perfectly acceptable answer.

## Style

Follow the surrounding code. The essentials: 4-space indent,
`UPPER_SNAKE_CASE` for configuration and `camelCase` for everything else,
comments that explain *why*, no magic numbers outside the configuration
block, and English throughout: code, comments, UI strings, and docs.

## Commit messages

A commit message records what changed, so the subject reads as a statement
rather than an instruction. Prefix it with the script name where it applies:

```
game-focus-keeper: Elden Ring process name added
center-window: windows on hidden monitors skipped
docs: elevation requirement explained
```

The body, where one is needed, says what the code or the documentation looks
like now and why. Not the path that led there.

## Licensing

Contributions are published under the [MIT license](LICENSE). By opening a
PR you confirm you wrote the code or have the right to contribute it. If a
script is adapted from a forum post or another repository, say so in its
README and link the original.
