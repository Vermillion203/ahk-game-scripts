#Requires AutoHotkey v2.0

; ============================================================================
;  GameWindow.ahk: finding and re-activating a game window
;
;  Two problems this solves:
;
;  1. A game often has more than one possible process name: 32- and 64-bit
;     builds, or different store versions (Steam / Epic / standalone). Hardcoding
;     one means the script silently does nothing for half your users.
;
;  2. Borderless and fullscreen games regularly end up focused-but-deaf after
;     Alt+Tab: Windows says the window is active, the engine never got the
;     matching activate event, and input goes nowhere.
; ============================================================================


; Returns the handle of the first process in the list that currently has a
; window, or 0 if none of them do. Order is priority order.
;
;   hwnd := FindGameWindow(["lotroclient64.exe", "lotroclient.exe"])
FindGameWindow(processNames) {
    for processName in processNames {
        hwnd := WinExist("ahk_exe " processName)

        if hwnd
            return hwnd
    }

    return 0
}

; Tells a window "you are active now" by posting WM_ACTIVATE directly to it.
;
; This is not the same as WinActivate. It does not change which window Windows
; considers active. It hands the engine the event it missed, which makes it safe
; to call repeatedly and it will not yank focus out of another program.
;
; force := true sends the message even when the window already looks active,
; which is what makes the Alt+Tab pulse below work.
;
; Returns true if the message was posted.
ForceActivate(hwnd, force := false) {
    if !hwnd
        return false

    if !force && WinActive("ahk_id " hwnd)
        return true

    try {
        ; 0x0006 = WM_ACTIVATE, wParam 1 = WA_ACTIVE
        PostMessage(0x0006, 1, 0, , "ahk_id " hwnd)
        return true
    } catch {
        ; The window vanished between the check and the post, or it belongs to
        ; an elevated process and this script is not elevated.
        return false
    }
}

; ---------------------------------------------------------------------------
;  Why Alt+Tab needs a pulse rather than a single message
;
;  While Alt is still held, the task switcher is on screen and keeps moving
;  focus around; a single activate message is immediately overwritten. So:
;  re-post every ~20 ms until Alt is released, then once more afterwards, with
;  a timeout in case the Alt release is never observed (the switcher can
;  swallow it).
;
;  See scripts/focus/game-focus-keeper/ for the complete implementation.
; ---------------------------------------------------------------------------
