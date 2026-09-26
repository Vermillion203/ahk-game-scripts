# lib: shared building blocks

These are the pieces that show up in more than one script, extracted and
commented in one place.

**They are reference material, not a dependency.** Scripts in this
repository do not `#Include` them, because every script is one
self-contained file you can download and double-click. Copy what you need
into your script; do not build a runtime dependency on this folder. The
reasoning is in [../docs/conventions.md](../docs/conventions.md).

| File | What it gives you |
| --- | --- |
| [Admin.ahk](Admin.ahk) | `RelaunchAsAdmin()`, restarting the script elevated once, without a loop |
| [GameWindow.ahk](GameWindow.ahk) | Find a game window across several process names, and force-activate it |
| [Toast.ahk](Toast.ahk) | A borderless banner that never steals focus from a fullscreen game |

Each file can also be `#Include`-ed if you are writing something private and
do not care about the single-file rule.
