#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
;  script-name
;  One sentence describing what this does.
;
;  Scope        one game only / any game with <behaviour> / any Windows program
;  Hotkeys      Ctrl+Alt+X   what it does
;               Ctrl+Alt+Q   exit the script
;  Admin        no
;  Tested with  Game name
;  Repo         https://github.com/Vermillion203/ahk-game-scripts
; ============================================================================
;
;  The problem
;  -----------
;  What is annoying, and why the obvious fix does not work.
;
;  The fix
;  -------
;  What this script does about it, and why that approach is the right one.
;  This section is the reason someone reads the file instead of copying it.
;
; ============================================================================


; ---------------------------------------------------------------- CONFIGURATION

; Process name of the game. Find it in Task Manager -> Details, or with
; AutoHotkey's Window Spy. Hotkeys only exist while this game is focused.
GAME_PROCESS := "game.exe"

; What this setting does, and when you would want to change it.
EXAMPLE_DELAY_MS := 100

; ------------------------------------------------------------ END CONFIGURATION


KeyHistory 0
ListLines 0

; Uncomment if the script must send input to an elevated game.
; RelaunchAsAdmin()

HotIfWinActive("ahk_exe " GAME_PROCESS)
Hotkey("^!x", (*) => DoTheThing())
HotIf()

^!q::ExitApp()


DoTheThing() {
    ; Anything touching another process's windows can throw, since a window can
    ; close between the check and the action. Fail quietly; a MsgBox behind a
    ; fullscreen game is an invisible modal.
    try {
        ; ...
    } catch {
        return
    }
}


; ---------------------------------------------------------------------------
;  Optional building blocks. Delete what you do not use.
;  Full versions with comments: ../lib/
; ---------------------------------------------------------------------------

; Windows blocks input sent from a normal-rights process to an elevated
; window, and many game launchers run elevated.
RelaunchAsAdmin() {
    fullCommandLine := DllCall("GetCommandLine", "str")
    wasRestarted := RegExMatch(fullCommandLine, " /restart(?!\S)")

    if A_IsAdmin
        return

    if wasRestarted {
        MsgBox("This script must run as administrator, but elevation failed.", "script-name", "Icon!")
        ExitApp()
    }

    try {
        if A_IsCompiled
            Run('*RunAs "' A_ScriptFullPath '" /restart')
        else
            Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
    }

    ExitApp()
}
