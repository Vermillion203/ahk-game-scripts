## What this changes

<!-- One or two sentences. -->

## Tested on

| Game | Windows | AutoHotkey | Result |
| --- | --- | --- | --- |
|  |  |  |  |

<!-- "One game, one machine" is an honest and acceptable answer. -->

## Checklist

<!-- Only the boxes that apply to your change. Delete the rest. -->

- [ ] `#Requires AutoHotkey v2.0` on line 1
- [ ] Header block filled in (purpose, scope, hotkeys, admin, tested with)
- [ ] README opens with a *Scope* section: one game only, or generally
      useful, and why
- [ ] Configuration in one labelled block, every setting commented
- [ ] Hotkeys scoped to the game with `HotIfWinActive` or a `HotIf` callback
- [ ] `^!q::ExitApp()` present
- [ ] No magic numbers outside the configuration block
- [ ] Syntax-checked with `AutoHotkey64.exe /validate`
- [ ] Script has its own `README.md`
- [ ] Row added to the table in the root `README.md`
- [ ] Read [docs/conventions.md](../docs/conventions.md)
