#Requires AutoHotkey v2.0

; --- Globals ---
global AOTActive  := false      ; whether we've toggled AOT on any window
global TopWinID   := 0          ; the hwnd we last set AOT on
global IndicatorGui := 0        ; the little red square GUI
global IndicatorSize := 20      ; size of the red square (px)

; Show a tiny red square in the top-left of the primary monitor
ShowIndicator() {
    global IndicatorGui, IndicatorSize
    if !IndicatorGui {
        IndicatorGui := Gui("+AlwaysOnTop -Caption +ToolWindow") ; stays above everything
        IndicatorGui.BackColor := "Red"
        ; If the indicator is clicked, clear all AOT
        OnMessage(0x201, IndicatorClick) ; WM_LBUTTONDOWN
    }
    MonitorGet(1, &L, &T, &R, &B)  ; primary monitor coords
    IndicatorGui.Show("x" L " y" T " w" IndicatorSize " h" IndicatorSize " NoActivate")
}

; Hide the indicator (if present)
HideIndicator() {
    global IndicatorGui
    if IndicatorGui
        IndicatorGui.Hide()
}

; Clear AlwaysOnTop from *all* windows
RemoveAlwaysOnTop(*) {
    global AOTActive, TopWinID
    HideIndicator()
    for win in WinGetList() {
        try WinSetAlwaysOnTop(false, "ahk_id " win)
    }
    TopWinID := 0
    AOTActive := false
}

; If the red square is clicked, clear all AOT
IndicatorClick(wParam, lParam, msg, hwnd) {
    global IndicatorGui
    if IndicatorGui && hwnd = IndicatorGui.Hwnd
        RemoveAlwaysOnTop()
}

; --- Hotkey: Ctrl+Space ---
^Space::{
    global AOTActive, TopWinID
    if !AOTActive {
        win := WinGetID("A")                   ; active window
        ; Set only this window to always on top
        try WinSetAlwaysOnTop(true, "ahk_id " win)
        TopWinID := win
        AOTActive := true
        ShowIndicator()
    } else {
        ; Second press: clear AOT from all windows
        RemoveAlwaysOnTop()
    }
}
