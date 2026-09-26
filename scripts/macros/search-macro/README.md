# search-macro

Types a canned search string on a hotkey, only while a specific game is
focused. Built for Path of Exile's vendor and stash search boxes.

## Scope: Path of Exile 1 and 2 only

**This one is game-specific.** It works in both Path of Exile 1 and Path of
Exile 2, which have the same regex-capable search box in vendor, stash and
inventory windows, and it is of no use anywhere else.

The reason is that the script contributes almost nothing on its own. All it
does is type text. The entire value comes from a Path of Exile feature: a
search box that accepts regular expressions and highlights every matching
item. Take that away and you have a hotkey that types a sentence.

If another game has an equivalent search box, adapting this is a matter of
changing `GAME_PROCESSES` and `MACROS`. Do not expect the filter strings to
transfer, though. They are Path of Exile's item vocabulary.

## The problem

Path of Exile's vendor, stash and inventory windows have a search box that
**highlights every item matching what you type**. It takes regular
expressions, so one string can match several things at once.

Vendor inventories are large, refresh constantly, and are mostly junk with a
few genuinely worthwhile items in them. Reading every entry by hand is slow
and you will miss things. The search box solves that, but only if you type
the filter into it, and you talk to a lot of vendors in a session.

So you end up typing the same string over and over. That is what this
replaces: one key press per vendor.

It types text into a search field the game provides and presses Enter. It
reads nothing, decides nothing, and buys nothing. The highlighting is the
game's own feature.

## What it looks like

![A Path of Exile 2 vendor window. The default filter has been typed into
the search box at the bottom, and the items matching it are highlighted
while the rest stay dim.](../../../docs/vendor-search.jpg)

One press of <kbd>Ctrl</kbd>+<kbd>C</kbd> in front of a vendor. The filter
lands in the search box at the bottom of the window, and the items worth a
second look are picked out of a full inventory immediately.

The search box shows only the tail of the filter, `uality|socket|movement`,
because the field is narrower than the text. The whole string is in there
and doing its work.

## Vendor regex

These filter strings are called **vendor regex** or **stash regex**. Online
generators build them from checkboxes ("flat maximum life", "movement
speed", "crossbows") and fit them into the character limit, which beats
writing one by hand.

This script does not generate anything. It stores strings you already have
and types them. Generator output pastes straight into `MACROS`.

<kbd>Ctrl</kbd>+<kbd>F</kbd> opens the same search box almost everywhere in
Path of Exile, including vendor windows, stash tabs, the passive tree and
the atlas. Anywhere it opens, this macro works.

## The search syntax

The box treats your input as a regular expression matched against each
item's text:

| Syntax | Meaning | Example |
| --- | --- | --- |
| `\|` | OR, match any of these | `rare\|quality` |
| plain text | matches anywhere in the item's text | `socket` |
| `"..." "..."` | separate quoted blocks all have to match | `"!quiver" "sbo"` |
| `!term` | exclude | `!quiver` |

Keep filters reasonably short. The box has a character limit, so
abbreviating pays off: `sbo` matches Crossbow in four fewer characters. A
[bug report on the official
forum](https://www.pathofexile.com/forum/view-thread/3897083) puts Path of
Exile 2 at 50 characters while Path of Exile 1 was raised to 250. Treat that
as a player observation rather than a specification, and check it yourself
if you are writing something long.

## Hotkeys

| Key | Effect |
| --- | --- |
| <kbd>Ctrl</kbd>+<kbd>C</kbd> | Types the filter and presses Enter (only in-game) |
| <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>Q</kbd> | Exits the script |

## Configuration

| Setting | Default | Meaning |
| --- | --- | --- |
| `GAME_PROCESSES` | all known PoE 1 and 2 executables | Process names. Macros only exist while one of these is focused. |
| `MACROS` | `^c` sends `rare\|skill\|quality\|socket\|movement` | Hotkey and text. One line per macro. |
| `SEND_ENTER` | `true` | Press Enter after typing. `false` inserts the text so you can edit it. |
| `CLEAR_FIELD_FIRST` | `true` | Select-all and delete before typing. The box keeps its previous contents between vendors. |
| `PRE_TYPE_DELAY_MS` | `0` | Wait before typing. Raise to ~50 if the first characters go missing. |

Adding a macro is one line:

```ahk
MACROS := Map(
    "^c", "rare|skill|quality|socket|movement",
    "^v", "sbo|ent sp|to att"                    ; <- crossbows, move speed, attack mods
)
```

Modifier syntax in hotkeys: `^` Ctrl, `!` Alt, `+` Shift, `#` Win. So `^+f`
is Ctrl+Shift+F.

Several filters on different hotkeys, one per item class, costs one line
each.

### Process names

The executable name differs by game, client and build, so all the plausible
ones ship in `GAME_PROCESSES` and you should not have to touch it:

| Game and client | Process |
| --- | --- |
| Path of Exile 2, Steam | `PathOfExileSteam.exe` |
| Standalone | `PathOfExile.exe` |
| Epic | `PathOfExileEGS.exe` |
| Path of Exile 1, Steam 64-bit | `PathOfExile_x64Steam.exe` |
| Path of Exile 1, standalone 64-bit | `PathOfExile_x64.exe` |

Listing names that are not running costs nothing, since they simply never
match. If the macro does nothing, confirm the name in Task Manager under
**Details** while the game runs, and add it if it is missing. Reports of
names not covered here are welcome as issues.

## Why `SendText` and not `Send`

`Send` treats `!`, `^`, `+`, `#` and `{...}` as key syntax. A filter
containing `+1 to level` would be sent as *Shift, then "1 to level"*, and
`{Fire}` would be read as a key name and throw an error. `SendText` types
every character literally.

Only the closing Enter goes through `Send`, because there it really is a
key.

## Administrator rights

Not required by default. If nothing is typed while the game is focused, the
game is probably running elevated. Start the script as administrator too.

## Tested with

| Game | Result |
| --- | --- |
| Path of Exile 2 (Steam) | Works |
| Path of Exile 1 | Expected to work, same search box, not verified |

Confirmation for Path of Exile 1 would be welcome as an issue.

## Anti-cheat

This sends synthetic keystrokes to the game. Grinding Gear Games permit
simple client-side text macros of this kind while forbidding anything that
automates gameplay. Other games draw the line elsewhere, so check before
reusing this pattern, and read
[../../../docs/safety.md](../../../docs/safety.md).

## Sources

- [Path of Exile forum: search textbox limited to 50
  characters](https://www.pathofexile.com/forum/view-thread/3897083): a
  player report on the character limit in both games. Not an official
  specification, and subject to change.
