# game-focus-keeper

Makes a game believe it still has focus after you Alt+Tab away, so it keeps
running at full speed in the background instead of pausing or throttling
itself.

## Scope: any game that idles when it loses focus

**Not game-specific.** This targets a behaviour common to most game engines,
not a feature of one game. If a game pauses, caps its frame rate, or stops
accepting input when it is not the foreground window, this is worth trying.
Adding it is one line in `GAME_PROCESSES`.

No Man's Sky and LOTRO are the two it was built against, and they are useful
examples precisely because they idle in completely different ways. Neither
is a special case in the code.

The one class it cannot help is games that decide they are unfocused by some
means other than the `WM_ACTIVATE` message. See [Limits](#limits).

## The problem

Games deliberately go idle when they lose focus. It saves power and GPU
time, and most of the time that is exactly right. It is unhelpful when you
tabbed out **on purpose** and want the game to carry on without you.

What "going idle" means differs per game, and so does the reason you would
want to prevent it. Two worked examples below, because they are genuinely
different problems with the same fix.

### No Man's Sky: the game pauses outright

In single-player, No Man's Sky **pauses when it loses focus**. Not
throttles, stops. This makes a common play pattern impossible: parking at a
space station and waiting for ships to fly into the hangar so you can check
their class and inventory, tabbing back in every so often to look. With the
game paused, no ships ever arrive. You are waiting on a still image.

The same applies to any situation where you want time to pass while you do
something else, such as long flights between planets or systems, or waiting
out a timer.

Two pieces of fine print:

- **Multiplayer is different.** With multiplayer enabled and other players
  in your system, the game keeps running while tabbed out on its own. Ships
  fly, pirates attack, weather hurts you. The pause is a single-player
  behaviour.
- **The pause is not total.** Some background simulation continues either
  way, notably refiners and planetary time. What stops is the part you are
  actually watching.

Ship spawning at station hangars is the case this was built for and the one
to trust. Whether *everything* you might care about resumes with this script
is worth verifying for your own situation before relying on it. The game has
changed a lot across updates, and Hello Games do not document this
behaviour.

### The Lord of the Rings Online: the frame rate collapses

LOTRO does not pause. It drops to a low frame rate when it is not the
focused window, low enough to stutter visibly. Functionally that is fine,
nothing is lost. Visually it is not.

If you play windowed or borderless with a browser next to the game, that
stuttering client sits in your peripheral vision the whole time you are
reading something else. It is distracting in a way a still image would not
be, and for some people a juddering image at the edge of vision is a
reliable way to end up with a headache.

So here the motivation is purely comfort, not mechanics: keep the client
rendering smoothly so the window you are *not* looking at stops demanding
attention.

### One fix for both

Both behaviours have the same trigger. Pausing and frame rate throttling are
the engine reacting to "I am not the focused window". Convince it otherwise
and both stop happening. The script does not know or care which of the two a
given game does.

What it cannot do is make a game behave differently from how it reacts to
focus. If a game throttles based on something other than window focus, this
has no effect on it. See *Limits* below.

## How it works

Windows tells a window it gained or lost focus with the `WM_ACTIVATE`
message (`0x0006`). The script posts that message with `WA_ACTIVE`
**directly to the game window**, whenever the game is not currently the
active window.

The engine's own state then says "focused" and it keeps running. Windows
still considers your browser the active window, so your keyboard input goes
where you expect. Nothing is stolen from you. The game is simply told
something that is not true.

Two mechanisms do this:

**A keep-alive timer**, every 250 ms, for as long as you are away. This is
the important one. A single message is not enough: the window manager sends
its own deactivate notification as focus settles after the switch, which can
land *after* yours and undo it, and some engines re-check their focus state
periodically anyway. Re-asserting on a timer repairs both. It is also what
makes a twenty-minute browsing session work rather than just the first few
seconds.

**A fast pulse during Alt+Tab**, every 20 ms while Alt is held. The
keep-alive would fix things within 250 ms anyway, but a quarter second of a
stuttering or frozen game right after the switch is visible. While Alt is
held the task switcher keeps moving focus around, so this covers the switch
itself. It stops when you release Alt, with an 8-second safety cap in case
the release is never seen.

Neither one does anything while the game is in the foreground.

## Hotkeys

| Key | Effect |
| --- | --- |
| <kbd>Alt</kbd>+<kbd>Tab</kbd> | Starts the fast pulse (automatic; Alt+Tab still works normally) |
| <kbd>Win</kbd> | Re-asserts focus 80 ms later (automatic; Start menu still opens) |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>K</kbd> | Turns focus keeping on/off, with a banner |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>Q</kbd> | Exits the script |

The toggle exists because you do not always want this. Sometimes a paused
game is the point: you want to step away from a dangerous spot and have the
world stop. Ctrl+Alt+K turns it off without closing the script.

## Configuration

| Setting | Default | Meaning |
| --- | --- | --- |
| `GAME_PROCESSES` | `NMS.exe`, `lotroclient64.exe`, `lotroclient.exe` | Process names to watch, in priority order. First one with a window wins. |
| `KEEP_ALIVE_ON_START` | `true` | Start with focus keeping active. Set `false` to arm it manually. |
| `KEEP_ALIVE_INTERVAL_MS` | `250` | How often to re-assert focus while away. Below ~50 is load without benefit. |
| `ALT_TAB_PULSE_INTERVAL_MS` | `20` | Fast pulse rate during the switch. |
| `ALT_TAB_PULSE_TIMEOUT_MS` | `8000` | Hard stop for the pulse if an Alt release is never seen. |
| `WIN_KEY_DELAY_MS` | `80` | Wait after the Windows key. Raise if the Start menu still wins. |
| `TOGGLE_HOTKEY` | `^!k` | On/off hotkey. |
| `SHOW_STATUS` | `true` | Show the banner when toggling. |

Adding a game is one line in `GAME_PROCESSES`. Running with several
configured at once is fine, since only one of them will have a foreground
window.

To find a process name: start the game, open Task Manager, go to the
**Details** tab. Or use AutoHotkey's bundled **Window Spy**.

## Administrator rights

The script relaunches itself elevated on startup and Windows shows a UAC
prompt. This is required: a normal-privilege process cannot post messages to
a window owned by an elevated one, and most game launchers and anti-cheat
services run elevated. Without it the script runs and silently does nothing.

## Tested with

| Game | Behaviour without the script | Result |
| --- | --- | --- |
| No Man's Sky | Pauses when unfocused (single-player) | Works |
| The Lord of the Rings Online | Frame rate drops sharply when unfocused | Works |

Tested it somewhere else? Please open an issue or a PR adding a row.

## Limits

- **Some engines ignore `WM_ACTIVATE`.** They track focus through raw input,
  DirectInput device state, or `GetForegroundWindow` polling instead. For
  those this simply has no effect, and it will not make anything worse.
- **Exclusive fullscreen is fragile.** Alt+Tabbing out of exclusive
  fullscreen involves a display mode change and some games rebuild their
  entire graphics state. Borderless windowed is more predictable, and often
  makes the whole problem go away.
- **Alternatives worth knowing about.** For No Man's Sky there is a [*Solved
  Always Focus* mod on Nexus](https://www.nexusmods.com/nomanssky/mods/3308)
  that patches the behaviour directly. A mod is a cleaner solution than an
  external script when one exists, though it needs updating after game
  patches, which this does not.
- **This does not defeat a game's own idle or AFK timer.** A server that
  logs you out after twenty idle minutes still will. The game client
  thinking it is focused says nothing about you sending input.

## Anti-cheat

This script sends **no input to the game at all**. It posts one window
message and reads window state, nothing else. That is about as harmless as
AutoHotkey gets. It is still an AutoHotkey process running next to your
game, and kernel-level anti-cheat can flag AutoHotkey's mere presence. See
[../../../docs/safety.md](../../../docs/safety.md).

Note separately that keeping a game unpaused while you are away is close to
unattended play, which some online games treat as a rules violation
regardless of how it is achieved. For LOTRO the use case above (you are at
your desk, looking at another window) is not that. Leaving a character in
the world overnight is.

## Sources

- [No Man's Sky: Alt Tabbing and game on
  hold/Pause](https://steamcommunity.com/app/275850/discussions/0/601899610404881119/):
  single-player pause, and the multiplayer exception
- [No Man's Sky: Alt Tab Don't
  Pause](https://steamcommunity.com/app/275850/discussions/0/3279192886584731431/):
  which background simulation keeps running
- [Solved Always Focus (Nexus
  Mods)](https://www.nexusmods.com/nomanssky/mods/3308): the mod-based
  alternative

The LOTRO behaviour above is from direct observation rather than a document.
Standing Stone Games do not publish anything on background frame rates, and
the community write-ups on it are not sources worth sending anyone to.
