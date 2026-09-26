#Requires AutoHotkey v2.0

; ============================================================================
;  Admin.ahk: restart the script with administrator rights
;
;  Windows refuses to let a normal-privilege process send input to, or post
;  messages at, a window owned by an elevated process. Game launchers and
;  anti-cheat services routinely run elevated, so an un-elevated script appears
;  to run fine and silently does nothing at all.
;
;  Usage: call RelaunchAsAdmin() near the top of the auto-execute section.
; ============================================================================


; Restarts this script elevated and exits the current instance. Returns
; immediately (doing nothing) if it is already running as administrator.
RelaunchAsAdmin(scriptName := "AutoHotkey") {
    ; The relaunched copy is started with a /restart switch. Checking for it is
    ; what stops an infinite elevate-fail-elevate loop: if we were restarted and
    ; are *still* not admin, elevation is genuinely impossible on this machine
    ; (policy, or the user declined UAC), so bail out with a clear message.
    fullCommandLine := DllCall("GetCommandLine", "str")

    ; (?!\S) makes sure we match the switch " /restart" and not a path that
    ; merely happens to contain it, such as C:\games\/restarter\.
    wasRestarted := RegExMatch(fullCommandLine, " /restart(?!\S)")

    if A_IsAdmin
        return

    if wasRestarted {
        MsgBox("This script must run as administrator, but elevation failed.", scriptName, "Icon!")
        ExitApp()
    }

    try {
        ; A compiled script is its own executable; an uncompiled one has to be
        ; relaunched through the interpreter with the script path as argument.
        if A_IsCompiled
            Run('*RunAs "' A_ScriptFullPath '" /restart')
        else
            Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
    }
    ; A failed Run means the user declined the UAC prompt. Nothing to report,
    ; they know they clicked No. Exit either way: the elevated copy is taking
    ; over, or there is nothing useful this instance can do.

    ExitApp()
}
