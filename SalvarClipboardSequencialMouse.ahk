#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn All, Off

; ===== CONFIG =====
global destDir := "C:\Users\gabri\Desktop\Fotos2"
if !DirExist(destDir)
    DirCreate(destDir)

; atalho de PRINT: use "#+s" = Win+Shift+S (Snipping Tool) ou "^+s" = Ctrl+Shift+S
global screenshotHotkey := "#+s"

; toggles
global hotkeysEnabled := true
global swapButtons := false   ; F7 alterna

; ===== GDI+ =====
InitGDIPlus() {
    static token := 0
    if token
        return token
    DllCall("LoadLibrary", "str", "gdiplus.dll", "ptr")
    si := Buffer(16, 0)
    NumPut("UInt", 1, si, 0)
    if DllCall("gdiplus\GdiplusStartup", "ptr*", &token, "ptr", si, "ptr", 0)
        return 0
    return token
}

; ===== UTIL =====
GetNextNumber(dir) {
    max := 0
    Loop Files dir "\*.png" {
        name := RegExReplace(A_LoopFileName, "\.png$", "")
        if RegExMatch(name, "^\d+$") {
            n := Integer(name)
            if n > max
                max := n
        }
    }
    return max + 1
}

WriteFileFromHGlobal(hData, outPath) {
    p := DllCall("GlobalLock", "ptr", hData, "ptr")
    if !p
        return false
    size := DllCall("GlobalSize", "ptr", hData, "uptr")
    if !size {
        DllCall("GlobalUnlock", "ptr", hData)
        return false
    }
    f := FileOpen(outPath, "w", "CP0")
    if !IsObject(f) {
        DllCall("GlobalUnlock", "ptr", hData)
        return false
    }
    f.RawWrite(p, size)
    f.Close()
    DllCall("GlobalUnlock", "ptr", hData)
    return true
}

SaveClipboardAsPNG(fullPath) {
    if !DllCall("OpenClipboard", "ptr", 0)
        return false
    ok := false

    ; 1) PNG direto do clipboard
    fmtPNG := DllCall("RegisterClipboardFormat", "str", "PNG", "uint")
    if fmtPNG {
        hPng := DllCall("GetClipboardData", "uint", fmtPNG, "ptr")
        if hPng
            ok := WriteFileFromHGlobal(hPng, fullPath)
    }

    ; 2) DIB -> PNG
    if !ok {
        CF_DIB := 8
        hDib := DllCall("GetClipboardData", "uint", CF_DIB, "ptr")
        if hDib {
            token := InitGDIPlus()
            if token {
                pBI := DllCall("GlobalLock", "ptr", hDib, "ptr")
                if pBI {
                    biSize := NumGet(pBI, 0, "UInt")
                    pBits := pBI + biSize
                    pBitmap := 0
                    if DllCall("gdiplus\GdipCreateBitmapFromGdiDib", "ptr", pBI, "ptr", pBits, "ptr*", &pBitmap) = 0 && pBitmap {
                        if DllCall("gdiplus\GdipSaveImageToFile", "ptr", pBitmap, "wstr", fullPath, "ptr", 0, "ptr", 0) = 0
                            ok := true
                        DllCall("gdiplus\GdipDisposeImage", "ptr", pBitmap)
                    }
                    DllCall("GlobalUnlock", "ptr", hDib)
                }
            }
        }
    }

    ; 3) BITMAP -> PNG
    if !ok {
        CF_BITMAP := 2
        hbm := DllCall("GetClipboardData", "uint", CF_BITMAP, "ptr")
        token := InitGDIPlus()
        if hbm && token {
            pBitmap := 0
            if DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "ptr", hbm, "ptr", 0, "ptr*", &pBitmap) = 0 && pBitmap {
                if DllCall("gdiplus\GdipSaveImageToFile", "ptr", pBitmap, "wstr", fullPath, "ptr", 0, "ptr", 0) = 0
                    ok := true
                DllCall("gdiplus\GdipDisposeImage", "ptr", pBitmap)
            }
        }
    }

    DllCall("CloseClipboard")
    return ok
}

SaveCurrentClipboardImage(dir) {
    n := GetNextNumber(dir)
    target := dir "\" n ".png"
    if SaveClipboardAsPNG(target) {
        TrayTip "Imagem salva", target, 900
        SoundBeep 750, 60
        return true
    } else {
        TrayTip "Falhou", "Clipboard nao contem imagem compativel", 900
        SoundBeep 300, 120
        return false
    }
}

; ===== TOGGLES =====
F8:: {
    global hotkeysEnabled
    hotkeysEnabled := !hotkeysEnabled
    TrayTip hotkeysEnabled ? "Atalhos ON" : "Atalhos OFF", "F8 alterna", 1000
}
F7:: {
    global swapButtons
    swapButtons := !swapButtons
    TrayTip swapButtons ? "Botoes INVERTIDOS" : "Botoes NORMAIS", "F7 alterna", 1000
}

; ===== HOTKEYS =====
#HotIf hotkeysEnabled && !swapButtons
XButton1:: {
    global screenshotHotkey
    Send screenshotHotkey           ; Botão lateral 1 = PRINT
    TrayTip "PRINT", "Atalho enviado", 600
}
XButton2:: {
    global destDir
    SaveCurrentClipboardImage(destDir)  ; Botão lateral 2 = SALVAR
}

#HotIf hotkeysEnabled && swapButtons
XButton1:: {
    global destDir
    SaveCurrentClipboardImage(destDir)  ; invertido: Botão 1 = SALVAR
}
XButton2:: {
    global screenshotHotkey
    Send screenshotHotkey               ; invertido: Botão 2 = PRINT
    TrayTip "PRINT", "Atalho enviado", 600
}
#HotIf

q:: ExitApp

; Dica inicial
SetTimer (() => TrayTip("Ativo",
    "XButton1=PRINT | XButton2=Salvar | F7=inverter | F8=ON/OFF",
    1500)), -500
