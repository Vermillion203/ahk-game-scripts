#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
;  game-focus-keeper
;  Makes a game believe it still has focus after you Alt+Tab away, so it keeps
;  running at full speed in the background instead of pausing or throttling.
;
;  Scope        any game that pauses or throttles when it loses focus
;  Hotkeys      Alt+Tab      re-assert focus during the switch (automatic)
;               Win          re-assert focus after the Start menu (automatic)
;               Ctrl+Alt+K   turn focus keeping on / off
;               Ctrl+Alt+Q   exit the script
;  Admin        yes, relaunches itself elevated
;  Tested with  No Man's Sky, The Lord of the Rings Online
;  Repo         https://github.com/Vermillion203/ahk-game-scripts
; ============================================================================
;
;  The problem
;  -----------
;  Games deliberately go idle when they lose focus. Depending on the game that
;  means a hard pause, a sharply reduced frame rate, or input that
;  stops arriving. Useful most of the time, actively unhelpful when you tabbed
;  out on purpose and want the game to carry on.
;
;  The mechanism
;  -------------
;  Windows tells a window it gained or lost focus with WM_ACTIVATE (0x0006).
;  This script posts that message with WA_ACTIVE directly to the game window
;  whenever the game is *not* the active window. The engine's own state says
;  "focused" and it keeps running; Windows still considers your browser the
;  active window, so your typing goes where you expect.
;
;  Two things happen:
;
;    1. A keep-alive timer re-asserts focus every 250 ms for as long as you are
;       away. One message is not enough: the window manager sends its own
;       deactivate notification as focus settles, and some engines re-check
;       later. The timer repairs both cases.
;
;    2. A fast pulse during Alt+Tab itself. While Alt is held the task switcher
;       repeatedly moves focus, and messages sent then get overwritten. Pulsing
;       every 20 ms until Alt is released covers that window.
;
;  The keep-alive is the part that actually matters, and it is why this script
;  is not simply "post one message after Alt+Tab".
;
; ============================================================================


; ---------------------------------------------------------------- CONFIGURATION

; Process names of the games to watch, in priority order. The first one that
; currently has a window wins. Find yours in Task Manager -> Details, or with
; AutoHotkey's Window Spy.
GAME_PROCESSES := [
    "NMS.exe",
    "lotroclient64.exe",
    "lotroclient.exe"
]

; Start with focus keeping switched on. Set to false if you would rather arm it
; manually with the toggle hotkey when you actually need it.
KEEP_ALIVE_ON_START := true

; How often to re-assert focus while you are away, in milliseconds. 250 is
; frequent enough that no engine notices the gap and costs nothing measurable.
; Do not go below ~50. That is pointless load, not extra reliability.
KEEP_ALIVE_INTERVAL_MS := 250

; Fast pulse while Alt is held during Alt+Tab, in milliseconds.
ALT_TAB_PULSE_INTERVAL_MS := 20

; Safety cap for that pulse, in case an Alt release is never observed.
ALT_TAB_PULSE_TIMEOUT_MS := 8000

; Delay after the Windows key before re-asserting focus, in milliseconds. Too
; short and the Start menu animation takes focus back afterwards anyway.
WIN_KEY_DELAY_MS := 80

; Hotkey to turn focus keeping on and off.
TOGGLE_HOTKEY := "^!k"

; Show a banner when you toggle.
SHOW_STATUS := true

; ------------------------------------------------------------ END CONFIGURATION


KeyHistory 0
ListLines 0
ProcessSetPriority "N"

RelaunchAsAdmin()

global keepAliveEnabled := false
global pulseActive := false
global pulseDeadline := 0
global statusGui := ""
global statusText := ""

Hotkey(TOGGLE_HOTKEY, (*) => ToggleKeepAlive())

if KEEP_ALIVE_ON_START
    SetKeepAlive(true, false)


^!q::ExitApp()

; The ~ prefix means the key keeps its normal function; we only observe it.
~!Tab::StartAltTabPulse()

~LAlt Up::StopPulseIfRunning()
~RAlt Up::StopPulseIfRunning()

~LWin::SetTimer(() => ActivateGame(), -WIN_KEY_DELAY_MS)
~RWin::SetTimer(() => ActivateGame(), -WIN_KEY_DELAY_MS)


; Finds the first configured game that currently has a window.
; Returns the window handle, or 0 if none of them is running.
FindGameWindow() {
    for processName in GAME_PROCESSES {
        hwnd := WinExist("ahk_exe " processName)

        if hwnd
            return hwnd
    }

    return 0
}

; Tells the game it is focused, but only when it actually is not. Sending this
; to a genuinely active window is pointless, and on some engines re-entering the
; active state repeatedly causes visible hitches.
;
; Returns true if a message was posted.
ActivateGame() {
    hwnd := FindGameWindow()

    if !hwnd
        return false

    if WinActive("ahk_id " hwnd)
        return false

    try {
        ; 0x0006 = WM_ACTIVATE, wParam 1 = WA_ACTIVE
        PostMessage(0x0006, 1, 0, , "ahk_id " hwnd)
        return true
    } catch {
        ; The window closed between the check and the post.
        return false
    }
}

; The keep-alive loop. Runs for as long as focus keeping is enabled, and does
; nothing at all while the game is in the foreground.
KeepAliveTick() {
    if !keepAliveEnabled {
        SetTimer(KeepAliveTick, 0)
        return
    }

    ActivateGame()
}

SetKeepAlive(enabled, showBanner := true) {
    global keepAliveEnabled

    keepAliveEnabled := enabled

    if enabled
        SetTimer(KeepAliveTick, KEEP_ALIVE_INTERVAL_MS)
    else
        SetTimer(KeepAliveTick, 0)

    if showBanner && SHOW_STATUS
        ShowStatus(enabled ? "Focus keeping: ON" : "Focus keeping: off", enabled)
}

ToggleKeepAlive() {
    SetKeepAlive(!keepAliveEnabled)
}

; ---------------------------------------------------------------------------
;  Alt+Tab pulse
;
;  The keep-alive timer alone would eventually fix things, but up to 250 ms of
;  a paused or stuttering game right after the switch is visible. Pulsing fast
;  while Alt is held closes that gap.
; ---------------------------------------------------------------------------

StartAltTabPulse() {
    global pulseActive, pulseDeadline

    if !keepAliveEnabled
        return

    pulseDeadline := A_TickCount + ALT_TAB_PULSE_TIMEOUT_MS

    if !pulseActive {
        pulseActive := true
        SetTimer(AltTabPulse, ALT_TAB_PULSE_INTERVAL_MS)
    }
}

AltTabPulse() {
    global pulseActive

    if !pulseActive || !keepAliveEnabled {
        SetTimer(AltTabPulse, 0)
        pulseActive := false
        return
    }

    if A_TickCount > pulseDeadline {
        StopPulse()
        return
    }

    ActivateGame()

    ; Alt was released without the Up hotkey firing, which the task switcher can
    ; swallow it. Stop here rather than waiting for the timeout.
    if !(GetKeyState("LAlt", "P") || GetKeyState("RAlt", "P"))
        StopPulse()
}

StopPulseIfRunning() {
    if pulseActive
        StopPulse()
}

StopPulse() {
    global pulseActive

    SetTimer(AltTabPulse, 0)
    pulseActive := false

    ; One more shot once the task switcher has closed and focus has settled.
    ; From here the keep-alive timer takes over.
    SetTimer(() => ActivateGame(), -60)
}

; ---------------------------------------------------------------------------
;  Status banner
; ---------------------------------------------------------------------------

; A borderless NoActivate window rather than a ToolTip or a MsgBox: readable
; over a game, and it can never steal focus from a fullscreen window.
ShowStatus(text, isOn) {
    global statusGui, statusText

    InitStatusGui()

    statusText.Value := text

    if isOn {
        statusGui.BackColor := "203820"
        statusText.Opt("cD8FFD8")
    } else {
        statusGui.BackColor := "382020"
        statusText.Opt("cFFD8D8")
    }

    statusGui.Show("AutoSize xCenter y80 NoActivate")
    SetTimer(HideStatus, -900)
}

InitStatusGui() {
    global statusGui, statusText

    if IsObject(statusGui)
        return

    ; +E0x08000000 is WS_EX_NOACTIVATE.
    statusGui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x08000000")
    statusGui.BackColor := "202020"
    statusGui.MarginX := 14
    statusGui.MarginY := 8
    statusGui.SetFont("s10 cFFFFFF", "Segoe UI")
    statusText := statusGui.Add("Text", "w210 Center", "")
}

HideStatus() {
    global statusGui

    if IsObject(statusGui)
        try statusGui.Hide()
}

; Windows blocks a normal-privilege process from posting messages to a window
; owned by an elevated one, and game launchers routinely run elevated.
RelaunchAsAdmin() {
    fullCommandLine := DllCall("GetCommandLine", "str")
    wasRestarted := RegExMatch(fullCommandLine, " /restart(?!\S)")

    if A_IsAdmin
        return

    if wasRestarted {
        MsgBox("This script must run as administrator, but elevation failed.", "game-focus-keeper", "Icon!")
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
