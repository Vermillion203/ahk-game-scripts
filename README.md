# ahk-game-scripts

A few [AutoHotkey v2](https://www.autohotkey.com/) scripts that fix small
annoyances in and around games. Each one is a single file. Download it,
double-click it, done.

> [!WARNING]
> **Online games can ban you for running AutoHotkey.** Anti-cheat
> systems detect the program itself, not just what it does, and every game
> decides its own rules. Read [docs/safety.md](docs/safety.md) before using
> any of this with a game you care about. Single-player games are not
> affected.

## What's in here

| Script | What it does | Works with |
| --- | --- | --- |
| [game-focus-keeper](scripts/focus/game-focus-keeper/) | Stops a game pausing or stuttering while you have another window open | Any game that idles when you tab away |
| [center-window](scripts/window/center-window/) | Centers the active window on the monitor it is on. One hotkey | Any Windows program |
| [search-macro](scripts/macros/search-macro/) | Types a saved search filter into a vendor or stash window, so the good items light up | Path of Exile 1 and 2 only |

Click a script for its own page: what it does, every setting, which games it
was tested on, and what it means for that game's rules.

**Check the "Works with" column first.** Two of these solve a general
problem and will work with almost anything. The third is built around one
game and is useless outside it.

## What you need

- Windows 10 or 11
- [AutoHotkey v2](https://www.autohotkey.com/), not v1. The two are not
  compatible, and a v1 installation will refuse to run these with a
  confusing error.

## Using a script

1. Install AutoHotkey v2.
2. Open the script's page above and read it. These are small files. It is
   worth the two minutes.
3. Download the `.ahk` file. On GitHub: open it, click **Raw**, save.
4. Open it in any text editor and check the `CONFIGURATION` block at the
   top. Most scripts need your game's process name, which you can look up in
   Task Manager under **Details**.
5. Double-click the file. A green **H** appears in the system tray. Every
   script here also exits with
   <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>Q</kbd>.

game-focus-keeper asks for administrator rights when it starts. That is
expected: Windows blocks a normal program from sending anything to a game
running with higher rights. Each script's page says whether it needs this
and why.

To start a script with Windows, press <kbd>Win</kbd>+<kbd>R</kbd>, type
`shell:startup`, and put a shortcut to the `.ahk` file in the folder that
opens.

## Contributing

Bug reports, fixes, new scripts, and "I tried this on game X and it worked"
are all welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). No warranty. If a script gets your account banned, that is
on you, so please read [docs/safety.md](docs/safety.md) first.
