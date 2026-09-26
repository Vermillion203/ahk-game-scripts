# center-window

Centers the active window on the monitor it is currently on, with one
hotkey.

## Scope: any Windows program

**Not game-specific, and not even game-only.** This works on any window on
the system: browsers, editors, file explorers, anything. There is no process
name to configure.

It earns its place here because windowed-mode games, launchers and mod tools
are unusually bad at window placement, and love to open half off-screen or
on the monitor you were not looking at. But nothing about it is tied to
games.

## Why not just use the usual snippet

Most "center window" one-liners you find online do this:

```ahk
WinMove((A_ScreenWidth - w) / 2, (A_ScreenHeight - h) / 2)
```

That breaks in two ways. `A_ScreenWidth` describes the **primary** monitor
only, so on a multi-monitor setup the window jumps to a screen you did not
ask for. And it uses the full screen size rather than the work area, so the
result sits slightly too low, with the taskbar unaccounted for.

This script calls `MonitorFromWindow` to find which monitor actually holds
the window, then reads that monitor's **work area** from `GetMonitorInfo`.
The window stays where it is and gets centered there, taskbar excluded.

## Hotkeys

| Key | Effect |
| --- | --- |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>C</kbd> | Centers the active window |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>Q</kbd> | Exits the script |

## Configuration

| Setting | Default | Meaning |
| --- | --- | --- |
| `CENTER_HOTKEY` | `^+c` | The hotkey. `^` Ctrl, `!` Alt, `+` Shift, `#` Win. |
| `SHOW_NOTICE` | `true` | Show a short confirmation banner. Set to `false` for silent operation. |
| `NOTICE_TEXT` | `Window centered` | Banner text. |
| `NOTICE_DURATION_MS` | `1200` | How long the banner stays. |
| `NOTICE_BACKGROUND` / `NOTICE_FOREGROUND` | green / white | Banner colors, `RRGGBB` hex without `#`. |

## Behaviour notes

- **Maximized and minimized windows are skipped.** Centering them is
  meaningless, and un-maximizing behind the user's back is surprising.
- **The desktop and taskbar are skipped** by window class (`Progman`,
  `WorkerW`, `Shell_TrayWnd`). Without this, pressing the hotkey with no
  window focused would try to move your desktop.
- **The banner never takes focus.** It is created with `WS_EX_NOACTIVATE`
  and shown with `NoActivate`, so the window you just centered keeps focus.
- **Elevated windows.** If the active window belongs to an elevated process
  and this script is not elevated, Windows refuses the move and the script
  quietly does nothing. Run it as administrator if you need it to work on
  those too.

## Anti-cheat

This script never touches a game process. It moves the active window and
reads monitor geometry, and it sends no input anywhere. Running it alongside
a game is still an AutoHotkey process next to that game, which is the part
anti-cheat notices, so [../../../docs/safety.md](../../../docs/safety.md)
still applies.

## Tested with

Windows 11, three monitors at mixed resolutions and DPI scaling.
