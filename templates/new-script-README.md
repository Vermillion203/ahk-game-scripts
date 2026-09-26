# script-name

One sentence on what it does, and for whom.

## Scope: <one game only / any game that ... / any Windows program>

Say plainly whether this is tied to one game or generally useful, and
**why**. This is the first thing a reader needs, so it comes before
everything else. Nobody should install a script and then discover it was
never going to help them.

- If it is **general**, say what the common behaviour or problem is, and
  that the games it was tested against are examples rather than special
  cases.
- If it is **game-specific**, say what the script depends on. Usually it is
  a feature of that game doing the real work, with the script just driving
  it. Name that feature.
- If it is **general but needs adapting**, say what has to change before it
  does anything useful.

## The problem

What is annoying. Be concrete: describe the situation the user recognises,
not the abstraction.

## How it fixes it

What the script does and why that approach works. If there is an obvious
simpler version that breaks, show it and say what breaks:

```ahk
; The version you find on forums. Breaks because ...
```

This section is why someone reads the README instead of just downloading the
file.

## Hotkeys

| Key | Effect |
| --- | --- |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>X</kbd> | Does the thing |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>Q</kbd> | Exits the script |

## Configuration

Open the `.ahk` file and edit the block near the top.

| Setting | Default | Meaning |
| --- | --- | --- |
| `GAME_PROCESS` | `game.exe` | Process name. Hotkeys only exist while this game is focused. |
| `EXAMPLE_DELAY_MS` | `100` | What it controls, and when to raise or lower it. |

To find your game's process name: start the game, open Task Manager, go to
the **Details** tab. Or use AutoHotkey's bundled **Window Spy**.

## Administrator rights

State plainly: not required / required and self-elevating / optional, needed
when the game runs elevated. If required, say what breaks without it.

## Tested with

| Game | Result |
| --- | --- |
| Game name | Works |

Tested it elsewhere? Please open an issue or a PR adding a row.

## Notes and limits

- Known cases where it does not work, and why.
- Anything surprising about the behaviour.

## Anti-cheat warning

State what the script actually does to the game, whether that is posting a
window message or sending synthetic input, and link
`../../../docs/safety.md`. That path is relative to the script folder this
template gets copied into, so it only resolves once the file is in place.
