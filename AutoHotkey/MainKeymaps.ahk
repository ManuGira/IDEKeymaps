#Requires AutoHotkey v2.0
#SingleInstance Force

#Include Utils/Utils.ahk
#Include Utils/FullKeyboardObserver.ahk

#Include Nodes/include.ahk
#Include Layers/JKIL.ahk
#Include Layers/J4K5.ahk
#Include Layers/MouseController.ahk
#Include Layers/FXX.ahk

FullKeyboardObserver.Init()

; Deactivate CapsLock at initialisation
SetCapsLockState(0)

;winHold := ChangeNode(KeyStateNode("LWin", , true))
;altHold := ChangeNode(KeyStateNode("LAlt", , true))
;ctrlHold := ChangeNode(KeyStateNode("LCtrl", , true))
;shiftHold := ChangeNode(KeyStateNode("LShift", , true))

rshiftHold := ChangeNode(KeyStateNode("RShift", , false))

capsHold := ChangeNode(KeyStateNode("Capslock", , false))
;capsHold.Subscribe((s) => Utils.SendCharIfNoCombo("CapsLock", s))

agraveHold := ChangeNode(KeyStateNode("à", , false))
agraveHold.Subscribe((s) => Utils.SendCharIfNoCombo("à", s))

egraveHold := ChangeNode(KeyStateNode("è", , false))
egraveHold.Subscribe((s) => Utils.SendCharIfNoCombo("è", s))

smallerThanHold := ChangeNode(KeyStateNode("<", , false))
smallerThanHold.Subscribe((s) => Utils.SendCharIfNoCombo("<", s))

spaceHold := ChangeNode(KeyStateNode("Space", , false))
spaceHold.Subscribe((s) => Utils.SendCharIfNoCombo("{Space}", s))

; --------------- JKIL DIRECTION LAYER ------------------------
jkilLayerNode := capsHold
jkilLayerNode.Subscribe((s) => Utils.ShowState("JKIL", jkilLayerNode, s))
jkilCondition := (k) => jkilLayerNode.GetState()
JKIL.Init(jkilCondition, spaceHold)

; --------------- J4K5 NUMPAD LAYER ------------------------
j4k5LayerNode := OrNode([smallerThanHold])
j4k5LayerNode.Subscribe((s) => Utils.ShowState("J4K5", j4k5LayerNode, s))
j4k5Condition := (k) => j4k5LayerNode.GetState()
J4K5.Init(j4k5Condition)

; ---------------- MOUSE CONTROLLER LAYER ----------------
mouseLayerNode := egraveHold
mouseLayerNode.Subscribe((s) => Utils.ShowState("Mouse", mouseLayerNode, s))
MouseController.Init(mouseLayerNode, spaceHold)

; --------------- SPACE AS SHIFT ---------------------
OnSpace(state, condition){
    if not condition("")
        return

    isDown := state = 1
    if isDown 
        SendInput("{Blind}{ShiftDown}")
    else
        SendInput("{ShiftUp}")
}

spaceHoldCondition := (k) => not mouseLayerNode.GetState()
spaceHold.Subscribe((s) => OnSpace(s, spaceHoldCondition))

; --------------- NUMPADAWAN LAYER ------------------------
#Include Layers/NumpadAwan.ahk
numpadAwanCondition := (k) => GetKeyState("NumLock", "T")
NumpadAwan.Init(numpadAwanCondition)

; ---------------- FXX LAYER ------------------------
ffxLayerNode := OrNode([agraveHold, rshiftHold])
ffxLayerNode.Subscribe((s) => Utils.ShowState("FXX", ffxLayerNode, s))
ffxCondition := (k) => ffxLayerNode.GetState()
FXX.Init(ffxCondition)

; --------------- WIN CONTROLLER ---------------------
#Include ThirdParty/WinController.ahk
; Alt + Left Button  : Drag to move a window.
; Alt + Right Button : Drag to resize a window.
; Double-Alt + Left Button   : Maximize/Restore a window.
; Double-Alt + Right Button  : Minimize a window.

#LButton::
{
    doubleClick := (A_PriorHotkey = A_ThisHotkey and A_TimeSincePriorHotkey < DllCall("GetDoubleClickTime"))
    ; Sleep 0

    if doubleClick {
        WinController.ToggleMaximize()
        return
    }
    WinController.Move()
}

#RButton::
{
    doubleClick := (A_PriorHotkey = A_ThisHotkey and A_TimeSincePriorHotkey < DllCall("GetDoubleClickTime"))
    ; Sleep 0

    if doubleClick {
        WinController.Minimize()
        return
    }
    WinController.Resize()
}

#MButton::WinController.Close()

; ---------------- DEACTIVATE ORIGINAL KEYS (force learning) ----------------
; Must not be observed by FullKeyboardObserver, otherwise they won't be deactivated
;Hotkey("*Left", (*) => "")
;Hotkey("*Up", (*) => "")
;Hotkey("*Right", (*) => "")
;Hotkey("*Down", (*) => "")
;Hotkey("*Home", (*) => "")
;Hotkey("*End", (*) => "")

; ---------------- REMAP COPILOT KEY ----------------
; remaps copilot key (seen as F23) to open Windows Terminal with Python profile
Hotkey("*F23", (k) => Run("wt.exe -p Python"))
