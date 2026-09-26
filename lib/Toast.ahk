#Requires AutoHotkey v2.0

; ============================================================================
;  Toast.ahk: a status banner that is safe to show over a game
;
;  Why not ToolTip, MsgBox, or SoundBeep:
;
;    MsgBox    is modal. Behind a fullscreen game it is invisible and the script
;              hangs until someone finds and dismisses it.
;    ToolTip   is unstyled, tiny, follows the cursor, and is unreadable over a
;              busy game frame.
;    SoundBeep gets lost under game audio and says nothing about *what* changed.
;
;  A borderless AlwaysOnTop window with WS_EX_NOACTIVATE is readable, styled,
;  and, the important part, can never take focus. A banner that steals focus
;  from a fullscreen game will minimise it.
;
;  Usage:
;      toast := Toast()
;      toast.Show("Mode: ON", "203820", "D8FFD8")
; ============================================================================

class Toast {
    ; backgroundColor / textColor are RRGGBB hex without a leading #.
    __New(width := 190, durationMs := 900, fontSize := 10) {
        this.durationMs := durationMs

        ; -Caption   no title bar or border
        ; +ToolWindow keeps it out of Alt+Tab and the taskbar
        ; +E0x08000000 is WS_EX_NOACTIVATE: the window can never receive focus
        this.gui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x08000000")
        this.gui.BackColor := "202020"
        this.gui.MarginX := 14
        this.gui.MarginY := 8
        this.gui.SetFont("s" fontSize " cFFFFFF", "Segoe UI")
        this.text := this.gui.Add("Text", "w" width " Center", "")

        this.hideTimer := ObjBindMethod(this, "Hide")
    }

    ; Shows the banner for durationMs. Calling it again while one is visible
    ; replaces the text and restarts the timer, rather than stacking windows.
    Show(message, backgroundColor := "202020", textColor := "FFFFFF", yPosition := 80) {
        SetTimer(this.hideTimer, 0)

        this.gui.BackColor := backgroundColor
        this.text.Opt("c" textColor)
        this.text.Value := message

        ; NoActivate is required in addition to WS_EX_NOACTIVATE: the style
        ; stops the window accepting focus, this stops Show() from asking.
        this.gui.Show("AutoSize xCenter y" yPosition " NoActivate")

        ; Negative period = run once.
        SetTimer(this.hideTimer, -this.durationMs)
    }

    Hide() {
        ; The GUI may already be destroyed if the script is exiting.
        try this.gui.Hide()
    }
}
