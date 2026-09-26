#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
;  search-macro
;  Types a canned search string on a hotkey: vendor and stash filters.
;
;  Scope        Path of Exile 1 and 2 only - it relies on their regex search box
;  Hotkeys      configured below, active only while the game is focused
;               Ctrl+Alt+Q   exit the script
;  Admin        optional, see README
;  Tested with  Path of Exile 2
;  Repo         https://github.com/Vermillion203/ahk-game-scripts
; ============================================================================
;
;  What this is for
;  ----------------
;  Path of Exile's vendor, stash and inventory windows have a search box that
;  highlights every item matching what you type, and it takes regular
;  expressions, so `rare|quality|socket` highlights items matching any of those
;  terms at once.
;
;  Vendor inventories are refreshed constantly and are mostly junk with a few
;  things worth buying. Typing the same filter into every vendor you talk to,
;  dozens of times a session, is exactly the kind of work a hotkey should do.
;
;  This does nothing a player could not do by hand, and nothing the game does
;  not already offer: one key press, one search string, one press of Enter.
;
;  The text goes out with SendText, which types the string literally. A plain
;  Send would treat !, ^, +, # and {...} as modifier and key syntax, and filter
;  strings contain those characters all the time.
;
; ============================================================================


; ---------------------------------------------------------------- CONFIGURATION

; Process names the macros apply to. Both Path of Exile 1 and 2 have the same
; regex search box, and the executable differs by client and by build, so all
; the plausible names are listed rather than one. Extra entries cost nothing:
; a name that is never running simply never matches.
;
; Confirm yours in Task Manager -> Details while the game runs.
GAME_PROCESSES := [
    "PathOfExileSteam.exe",         ; Path of Exile 2, Steam
    "PathOfExile.exe",              ; standalone
    "PathOfExileEGS.exe",           ; Epic
    "PathOfExile_x64Steam.exe",     ; Path of Exile 1, Steam 64-bit
    "PathOfExile_x64.exe"           ; Path of Exile 1, standalone 64-bit
]

; The macros: "hotkey" -> "text to type".
; Modifier syntax: ^ = Ctrl, ! = Alt, + = Shift, # = Win
;
; The search box treats the text as a regular expression, so | means OR and
; each term is matched anywhere in an item's text. There is a character limit,
; so keep filters short and abbreviate where you can ("sbo" matches Crossbow).
MACROS := Map(
    "^c", "rare|skill|quality|socket|movement"
)

; Press Enter after typing. True for search boxes, false if you only want the
; text inserted so you can edit it first.
SEND_ENTER := true

; Clear whatever is already in the field before typing. The search box keeps
; its previous contents between vendors.
CLEAR_FIELD_FIRST := true

; Milliseconds to wait before typing. Raise to ~50 if the first characters go
; missing on a loaded machine.
PRE_TYPE_DELAY_MS := 0

; ------------------------------------------------------------ END CONFIGURATION


KeyHistory 0
ListLines 0
SetKeyDelay 0, 10

; Each hotkey is registered once per process name. A hotkey registered under
; different HotIf conditions creates independent variants, so this is five
; harmless registrations of which at most one can ever be active.
for processName in GAME_PROCESSES {
    HotIfWinActive("ahk_exe " processName)

    for hotkeyCombo, macroText in MACROS
        Hotkey(hotkeyCombo, MakeMacroHandler(macroText))
}

HotIf()

^!q::ExitApp()


; Built as a factory so each hotkey closes over its own text rather than all of
; them sharing the loop variable.
MakeMacroHandler(macroText) {
    return (*) => TypeMacro(macroText)
}

TypeMacro(macroText) {
    if PRE_TYPE_DELAY_MS > 0
        Sleep PRE_TYPE_DELAY_MS

    if CLEAR_FIELD_FIRST {
        Send("^a")
        Send("{Delete}")
    }

    ; SendText types every character literally, with no modifier interpretation.
    SendText(macroText)

    ; Only the Enter is a real key, so it goes through Send.
    if SEND_ENTER
        Send("{Enter}")
}
