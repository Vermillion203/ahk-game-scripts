#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
;  center-window
;  Centers the active window on the monitor it is currently on.
;
;  Scope        any Windows program, not just games
;  Hotkeys      Ctrl+Shift+C   center the active window
;               Ctrl+Alt+Q     exit the script
;  Admin        no
;  Tested with  Windows 11, mixed-DPI triple monitor setup
;  Repo         https://github.com/Vermillion203/ahk-game-scripts
; ============================================================================
;
;  Most "center window" snippets compute the position from A_ScreenWidth and
;  A_ScreenHeight, which describe the *primary* monitor only. On a multi-monitor
;  setup that flings windows onto the wrong screen, and it ignores the taskbar.
;
;  This one asks Windows which monitor the window is actually on
;  (MonitorFromWindow) and centers it inside that monitor's *work area*, the
;  usable region with the taskbar and any docked toolbars excluded.
;
; ============================================================================


; ---------------------------------------------------------------- CONFIGURATION

; Hotkey that centers the active window. AHK modifier syntax:
;   ^ = Ctrl   ! = Alt   + = Shift   # = Win
CENTER_HOTKEY := "^+c"

; Show a short confirmation banner after centering.
SHOW_NOTICE := true

; Text shown in the banner, and how long it stays, in milliseconds.
NOTICE_TEXT := "Window centered"
NOTICE_DURATION_MS := 1200

; Banner colors, as RRGGBB hex without a leading #.
NOTICE_BACKGROUND := "236B45"
NOTICE_FOREGROUND := "FFFFFF"

; ------------------------------------------------------------ END CONFIGURATION


SetWinDelay -1
KeyHistory 0
ListLines 0

global noticeGui := ""
global noticeText := ""

Hotkey(CENTER_HOTKEY, (*) => CenterActiveWindow())

^!q::ExitApp()


CenterActiveWindow() {
    hwnd := WinExist("A")

    if !hwnd
        return

    target := "ahk_id " hwnd

    try {
        ; The desktop and the taskbar are windows too. Moving them is never
        ; what the user meant.
        windowClass := WinGetClass(target)

        if (windowClass = "Progman"
            || windowClass = "WorkerW"
            || windowClass = "Shell_TrayWnd")
            return

        ; Maximized and minimized windows have no meaningful position.
        if WinGetMinMax(target) != 0
            return

        WinGetPos(, , &windowWidth, &windowHeight, target)

        if (windowWidth <= 0 || windowHeight <= 0)
            return

        workArea := GetWorkArea(hwnd)

        if !workArea
            return

        centeredX := Round(workArea.left + (workArea.right - workArea.left - windowWidth) / 2)
        centeredY := Round(workArea.top + (workArea.bottom - workArea.top - windowHeight) / 2)

        WinMove(centeredX, centeredY, , , target)

        if SHOW_NOTICE
            ShowNotice(NOTICE_TEXT, workArea)
    } catch {
        ; Windows owned by an elevated process throw here when this script is
        ; not elevated. Nothing sensible to do but ignore it.
        return
    }
}

; Returns the work area of the monitor that contains most of the given window,
; as an object with .left/.top/.right/.bottom, or 0 if Windows would not say.
GetWorkArea(hwnd) {
    ; MONITOR_DEFAULTTONEAREST = 2
    monitor := DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr")

    ; MONITORINFO: cbSize(4) + rcMonitor(16) + rcWork(16) + dwFlags(4) = 40
    monitorInfo := Buffer(40, 0)
    NumPut("UInt", 40, monitorInfo, 0)

    if !DllCall("GetMonitorInfo", "Ptr", monitor, "Ptr", monitorInfo)
        return 0

    return {
        left:   NumGet(monitorInfo, 20, "Int"),
        top:    NumGet(monitorInfo, 24, "Int"),
        right:  NumGet(monitorInfo, 28, "Int"),
        bottom: NumGet(monitorInfo, 32, "Int")
    }
}

ShowNotice(message, workArea) {
    global noticeGui, noticeText

    InitNoticeGui()
    SetTimer(HideNotice, 0)

    noticeWidth := 280
    noticeHeight := 42
    noticeX := Round(workArea.left + (workArea.right - workArea.left - noticeWidth) / 2)
    noticeY := workArea.top + 30

    noticeText.Text := "OK  " message

    ; NoActivate keeps the banner from stealing focus from the window we just
    ; moved. Without it, the window you centered loses focus to a tooltip.
    noticeGui.Show("x" noticeX " y" noticeY " w" noticeWidth " h" noticeHeight " NoActivate")

    SetTimer(HideNotice, -NOTICE_DURATION_MS)
}

InitNoticeGui() {
    global noticeGui, noticeText

    if IsObject(noticeGui)
        return

    ; +E0x08000000 is WS_EX_NOACTIVATE: the banner can never take focus.
    noticeGui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x08000000")
    noticeGui.BackColor := NOTICE_BACKGROUND
    noticeGui.SetFont("s10 c" NOTICE_FOREGROUND, "Segoe UI")
    noticeText := noticeGui.Add("Text", "x0 y0 w280 h42 Center +0x200", "")
}

HideNotice() {
    global noticeGui

    if IsObject(noticeGui)
        try noticeGui.Hide()
}
