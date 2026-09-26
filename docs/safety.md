# Safety, anti-cheat, and Terms of Service

Read this before running anything from this repository against an online
game.

## The short version

**AutoHotkey is detectable, and being detected can cost you your account.**
Not because the scripts here do anything clever or hidden, but because
anti-cheat systems look for AutoHotkey itself: running processes, loaded
modules, installed keyboard hooks, synthetic input. A script that only
rebinds a key looks, from the outside, much like one that does not.

Nobody in this repository can tell you whether a given script is safe for a
given game. The game's publisher decides that, and they change their minds.
When in doubt, do not run it.

## What anti-cheat systems actually detect

| Signal | What triggers it |
| --- | --- |
| Process and module scanning | An `AutoHotkey*.exe` process running, or a compiled AHK script |
| Input injection | Keystrokes flagged as synthetic (`SendInput`, `SendEvent`, `keybd_event`) |
| Global hooks | The keyboard hook AutoHotkey installs for many kinds of hotkey |
| Timing analysis | Inputs with machine-perfect spacing, or superhuman reaction times |
| Window messages | Messages posted directly to the game window |

Kernel-level systems such as **Riot Vanguard**, **Easy Anti-Cheat**,
**BattlEye** and **nProtect GameGuard** see all of it. Server-side
heuristics catch the timing patterns even when the client sees nothing.

## Risk by script type

This is a rough ordering, not a guarantee. There is no safe category.

**Lowest risk: no input sent to the game.**
[game-focus-keeper](../scripts/focus/game-focus-keeper/) posts a window
message and sends no keystrokes at all.
[center-window](../scripts/window/center-window/) does not touch the game
process.

Note that game-focus-keeper raises a *rules* question rather than a
detection one: keeping a game unpaused while you are away edges towards
unattended play, which several online games forbid however it is achieved.

**Moderate risk: synthetic input, no automation.**
[search-macro](../scripts/macros/search-macro/) sends real keystrokes. Many
games explicitly permit simple text macros and rebinds; others forbid any
external input tool. Check the rules for *your* game.

**Automated gameplay is not part of this repository.** No script here
plays the game for you, and practically every online game's Terms of Service
forbids that, whether or not it grants an advantage.

## Where the line usually sits

Most publishers converge on a similar rule, phrased differently:

- **One key press must produce one game action.** Rebinding is generally
  accepted.
- **Nothing may act while you are not.** Sequences, loops, timers, and
  anything that keeps playing when you step away are forbidden almost
  everywhere.
- **Nothing may read the game.** Pixel-scanning, memory reading, and
  reacting to what is on screen are treated far more harshly than input
  alone.

Notable specifics, as of writing and subject to change without notice:

| Game / publisher | Position |
| --- | --- |
| Blizzard | One keystroke per action; no automation, no multi-action macros |
| Riot (Vanguard) | Blocks AHK outright; the game will often refuse to start |
| Path of Exile (GGG) | Simple text and rebind macros tolerated; automation banned |
| Standing Stone (LOTRO) | Automation and unattended play explicitly forbidden |
| Most single-player games | No enforcement, no risk |

Verify this yourself against the current ToS before relying on it.

## Practical precautions

- **Single-player first.** If a game has no multiplayer and no anti-cheat,
  none of this applies.
- **Scope input to the game.** A hotkey here that sends input to a game
  exists only while that game is focused, through `HotIfWinActive`. Keep it
  that way when you modify one.
- **Do not run scripts you have not read.** This one is not about
  anti-cheat. An `.ahk` file is a program with full access to your machine,
  and it looks exactly like a harmless one. Read before you run, including
  the files in this repository.
- **Never enter credentials through a script.** No script here does, and
  none ever should.
- **Elevation is not free.** game-focus-keeper relaunches itself as
  administrator because Windows otherwise blocks it from reaching elevated
  game windows. That gives the script full system rights. It is another
  reason to read the source first.

## Disclaimer

The scripts in this repository are provided as-is under the [MIT
license](../LICENSE), with no warranty of any kind. Bans, suspensions, lost
characters, and lost progress are your own risk. If you are not willing to
lose the account, do not run a script against it.
