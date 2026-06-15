#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn All, Off

; ===== CONFIG =====
global destDir := "C:\Users\gabri\Desktop\Fotos"
if !DirExist(destDir)
    DirCreate(destDir)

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

    ; 1) PNG direto
    fmtPNG := DllCall("RegisterClipboardFormat", "str", "PNG", "uint")
    if fmtPNG {
        hPng := DllCall("GetClipboardData", "uint", fmtPNG, "ptr")
        if hPng
            ok := WriteFileFromHGlobal(hPng, fullPath)
    }

    ; 2) DIB → PNG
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

    ; 3) BITMAP → PNG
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
        TrayTip "Imagem salva", target, 1000
        SoundBeep 750, 60
        return true
    } else {
        TrayTip "Falhou", "Clipboard nao contem imagem compativel", 1000
        SoundBeep 300, 120
        return false
    }
}

; ===== HOTKEYS =====
!c:: {  ; Alt + C = salvar imagem copiada
    global destDir
    SaveCurrentClipboardImage(destDir)
}

q:: ExitApp  ; tecla Q encerra o script
