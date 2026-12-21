#NoTrayIcon
; EDv9 26v6 native ISO seal - builds into the original AutoIt SCRIPT.
; Not a standalone launcher; strict UDF ISO-only policy.
; SEALED ISO hash normalization: overwrite ONLY 64 ASCII hex hash bytes with zero
; before SHA-256. The 64-byte slot remains at the same raw ISO offset.
; Guard data is embedded in the final EXE's dedicated PE section by the builder.
; The resulting ISO must be sealed and verified in the builder before distribution.

Func __SONG_ISO_Stop($reason)
    ProgressOff()
    MsgBox(16, "EDv9 26v6 ISO 무결성 오류", _
        "ISO 무결성 검증에 실패하여 실행을 중단합니다." & @CRLF & @CRLF & _
        $reason & @CRLF & @CRLF & _
        "제작자: SoNG / 무단변조 금지" & @CRLF & _
        "정상 배포 ISO를 Windows에서 마운트한 후 실행해 주세요.")
    Exit 91
EndFunc

Func __SONG_ISO_ReadSeal()
    Local $f = FileOpen(@ScriptFullPath, 16)
    If $f = -1 Then Return SetError(1, 0, 0)
    Local $data = FileRead($f)
    FileClose($f)
    If @error Or BinaryLen($data) < 1024 Then Return SetError(2, 0, 0)
    Local $s = BinaryToString($data, 1)
    $data = 0
    Local $needle = "EDV9_ISO_SEAL_V1|O="
    Local $at = StringInStr($s, $needle, 1)
    If $at = 0 Then Return SetError(3, 0, 0)
    Local $tail = StringMid($s, $at, 140)
    $s = ""
    Local $matches = StringRegExp($tail, "^EDV9_ISO_SEAL_V1\|O=([0-9A-F]{16})\|S=([0-9A-F]{16})\|H=([0-9A-F]{64})\|END", 1)
    If Not IsArray($matches) Or UBound($matches) <> 3 Then Return SetError(4, 0, 0)
    If StringRegExp($matches[2], "^0{64}$") Then Return SetError(5, 0, 0)
    Local $out[3]
    ; O stores the START of the seal marker. SHA normalization must target
    ; the 64-byte H field, which begins exactly 57 bytes into that marker.
    ; Using O directly corrupts the hash and rejects even untouched ISO images.
    $out[0] = Dec($matches[0]) + 57
    $out[1] = Dec($matches[1])
    $out[2] = StringUpper($matches[2])
    If $out[0] <= 0 Or $out[1] < 1000000 Then Return SetError(6, 0, 0)
    If $out[0] + 64 > $out[1] Then Return SetError(7, 0, 0)
    Return $out
EndFunc

Func __SONG_ISO_BCryptStart()
    Local $hAlg = DllCall("bcrypt.dll", "long", "BCryptOpenAlgorithmProvider", _
        "ptr*", 0, "wstr", "SHA256", "ptr", 0, "ulong", 0)
    If @error Or Not IsArray($hAlg) Or $hAlg[0] <> 0 Or $hAlg[1] = 0 Then Return SetError(1, 0, 0)
    Local $hHash = DllCall("bcrypt.dll", "long", "BCryptCreateHash", _
        "ptr", $hAlg[1], "ptr*", 0, "ptr", 0, "ulong", 0, "ptr", 0, "ulong", 0, "ulong", 0)
    If @error Or Not IsArray($hHash) Or $hHash[0] <> 0 Or $hHash[2] = 0 Then
        DllCall("bcrypt.dll", "long", "BCryptCloseAlgorithmProvider", "ptr", $hAlg[1], "ulong", 0)
        Return SetError(2, 0, 0)
    EndIf
    Local $out[2] = [$hAlg[1], $hHash[2]]
    Return $out
EndFunc

Func __SONG_ISO_BCryptEnd($ctx)
    If Not IsArray($ctx) Then Return
    If $ctx[1] Then DllCall("bcrypt.dll", "long", "BCryptDestroyHash", "ptr", $ctx[1])
    If $ctx[0] Then DllCall("bcrypt.dll", "long", "BCryptCloseAlgorithmProvider", "ptr", $ctx[0], "ulong", 0)
EndFunc

Func __SONG_ISO_VerifySync()
    Local $seal = __SONG_ISO_ReadSeal()
    If Not IsArray($seal) Then Return SetError(1, 0, False)

    If StringMid(@ScriptFullPath, 2, 1) <> ":" Then Return SetError(2, 0, False)
    Local $drive = StringLeft(@ScriptFullPath, 2)
    Local $dtype = DllCall("kernel32.dll", "uint", "GetDriveTypeW", "wstr", $drive & "\")
    If @error Or Not IsArray($dtype) Or $dtype[0] <> 5 Then Return SetError(3, 0, False)

    ; Read complete raw CD-ROM media with buffered I/O. Unbuffered I/O
    ; requires sector-aligned buffers and can fail with ERROR_INVALID_PARAMETER.
    ; Metadata and added/removed files count, unlike per-file metadata checks.
    Local $dev = "\\.\" & $drive
    Local $fd = DllCall("kernel32.dll", "handle", "CreateFileW", "wstr", $dev, _
        "dword", 0x80000000, "dword", 3, "ptr", 0, "dword", 3, _
        "dword", 0, "ptr", 0)
    If @error Or Not IsArray($fd) Or $fd[0] = Ptr(-1) Or $fd[0] = 0 Then Return SetError(4, 0, False)
    Local $handle = $fd[0]

    Local $ctx = __SONG_ISO_BCryptStart()
    If Not IsArray($ctx) Then
        DllCall("kernel32.dll", "bool", "CloseHandle", "handle", $handle)
        Return SetError(5, 0, False)
    EndIf

    Local Const $CHUNK = 4194304
    Local $buf = DllStructCreate("byte[" & $CHUNK & "]")
    Local $got = DllStructCreate("dword")
    Local $pos = 0
    Local $errorCode = 0
    Local $lastPercent = -1

    ProgressOn("EDv9 ISO 전체 무결성 검사", "승인된 배포 ISO인지 검증 중입니다.", "0%", -1, -1, 16)
    While $pos < $seal[1]
        Local $take = $CHUNK
        If $seal[1] - $pos < $CHUNK Then $take = $seal[1] - $pos
        DllStructSetData($got, 1, 0)
        Local $r = DllCall("kernel32.dll", "bool", "ReadFile", _
            "handle", $handle, "ptr", DllStructGetPtr($buf), _
            "dword", $take, "ptr", DllStructGetPtr($got), "ptr", 0)
        Local $n = DllStructGetData($got, 1)
        If @error Or Not IsArray($r) Or Not $r[0] Or $n <> $take Then
            $errorCode = 6
            ExitLoop
        EndIf

        ; Normalization of the self-referential hash slot only.
        Local $lo = $seal[0]
        If $lo < $pos Then $lo = $pos
        Local $hi = $seal[0] + 64
        If $hi > $pos + $n Then $hi = $pos + $n
        If $lo < $hi Then
            For $j = $lo To $hi - 1
                DllStructSetData($buf, 1, Asc("0"), ($j - $pos) + 1)
            Next
        EndIf

        Local $s = DllCall("bcrypt.dll", "long", "BCryptHashData", _
            "ptr", $ctx[1], "ptr", DllStructGetPtr($buf), "ulong", $n, "ulong", 0)
        If @error Or Not IsArray($s) Or $s[0] <> 0 Then
            $errorCode = 7
            ExitLoop
        EndIf
        $pos += $n
        Local $pct = Int($pos * 100 / $seal[1])
        If $pct <> $lastPercent Then
            $lastPercent = $pct
            ProgressSet($pct, "ISO 전체 SHA-256 검사 중 (" & $pct & "%)")
        EndIf
    WEnd

    ; Detect an image that was extended beyond the approved byte count.
    If $errorCode = 0 Then
        Local $extra = DllStructCreate("byte[2048]")
        DllStructSetData($got, 1, 0)
        Local $tail = DllCall("kernel32.dll", "bool", "ReadFile", _
            "handle", $handle, "ptr", DllStructGetPtr($extra), _
            "dword", 2048, "ptr", DllStructGetPtr($got), "ptr", 0)
        If Not @error And IsArray($tail) And $tail[0] Then
            If DllStructGetData($got, 1) <> 0 Then $errorCode = 8
        EndIf
    EndIf

    Local $hash = ""
    If $errorCode = 0 Then
        Local $result = DllStructCreate("byte[32]")
        Local $done = DllCall("bcrypt.dll", "long", "BCryptFinishHash", _
            "ptr", $ctx[1], "ptr", DllStructGetPtr($result), "ulong", 32, "ulong", 0)
        If @error Or Not IsArray($done) Or $done[0] <> 0 Then
            $errorCode = 9
        Else
            $hash = StringUpper(Hex(DllStructGetData($result, 1)))
        EndIf
    EndIf

    __SONG_ISO_BCryptEnd($ctx)
    DllCall("kernel32.dll", "bool", "CloseHandle", "handle", $handle)
    ProgressOff()
    If $errorCode Then Return SetError($errorCode, 0, False)
    If StringLen($hash) <> 64 Or $hash <> $seal[2] Then Return SetError(10, 0, False)
    Return True
EndFunc


; PERF01: two 4 MiB buffers. Each byte is hashed in its original order.
; Fallback is a fresh, complete verification, never an acceptance shortcut.
Func __SONG_ISO_PipeBegin($k, $fd, $buf, $ov, $event, $pos, $n)
    Local $res = DllCall($k, "bool", "ResetEvent", "handle", $event)
    If @error Or Not IsArray($res) Or Not $res[0] Then Return SetError(1, 0, False)
    DllStructSetData($ov, "Internal", 0)
    DllStructSetData($ov, "InternalHigh", 0)
    DllStructSetData($ov, "Offset", Mod($pos, 4294967296))
    DllStructSetData($ov, "OffsetHigh", Int($pos / 4294967296))
    DllStructSetData($ov, "Event", $event)
    $res = DllCall($k, "bool", "ReadFile", "handle", $fd, "ptr", DllStructGetPtr($buf), "dword", $n, "ptr", 0, "ptr", DllStructGetPtr($ov))
    Local $dllErr = @error
    If $dllErr Or Not IsArray($res) Then Return SetError(2, 0, False)
    If $res[0] Then Return True
    Local $e = DllCall($k, "dword", "GetLastError")
    If @error Or Not IsArray($e) Then Return SetError(2, 0, False)
    If $e[0] = 997 Then Return True
    Return SetError(3, $e[0], False)
EndFunc

Func __SONG_ISO_PipeEnd($k, $fd, $ov)
    Local $res = DllCall($k, "bool", "GetOverlappedResult", "handle", $fd, "ptr", DllStructGetPtr($ov), "dword*", 0, "bool", True)
    If @error Or Not IsArray($res) Then __SONG_ISO_Stop("Overlapped completion API failed")
    If $res[0] Then Return $res[3]
    Local $e = DllCall($k, "dword", "GetLastError")
    If @error Or Not IsArray($e) Then __SONG_ISO_Stop("Overlapped error API failed")
    Return SetError(1, $e[0], 0)
EndFunc

Func __SONG_ISO_PipeScan($dev, $seal)
    If Mod($seal[1], 2048) <> 0 Then Return SetError(6, 0, False)
    Local $k = DllOpen("kernel32.dll"), $b = DllOpen("bcrypt.dll")
    If $k = -1 Or $b = -1 Then
        If $k <> -1 Then DllClose($k)
        If $b <> -1 Then DllClose($b)
        Return SetError(4, 0, False)
    EndIf
    Local $opened = DllCall($k, "handle", "CreateFileW", "wstr", $dev, "dword", 0x80000000, "dword", 3, "ptr", 0, "dword", 3, "dword", 0x40000000, "ptr", 0)
    If @error Or Not IsArray($opened) Or $opened[0] = Ptr(-1) Or $opened[0] = 0 Then
        DllClose($k)
        DllClose($b)
        Return SetError(4, 0, False)
    EndIf
    Local $fd = $opened[0], $ctx = __SONG_ISO_BCryptStart(), $err = 0
    Local Const $CHUNK = 4194304
    Local $buf[2], $ov[2], $events[2] = [0, 0], $active[2] = [False, False]
    Local $i, $res, $pos = 0, $cur = 0, $next = 1, $take, $nextTake, $count, $end, $lo, $hi, $j, $pct, $last = -1, $hash = ""
    Local $tailErr, $tailCode, $done
    If Not IsArray($ctx) Then $err = 5
    If $err = 0 Then
        For $i = 0 To 1
            $buf[$i] = DllStructCreate("byte[" & $CHUNK & "]")
            $ov[$i] = DllStructCreate("ulong_ptr Internal;ulong_ptr InternalHigh;dword Offset;dword OffsetHigh;handle Event")
            If Not IsDllStruct($buf[$i]) Or Not IsDllStruct($ov[$i]) Then
                $err = 6
                ExitLoop
            EndIf
            If DllStructGetSize($ov[$i]) <> 32 Then
                $err = 6
                ExitLoop
            EndIf
            $res = DllCall($k, "handle", "CreateEventW", "ptr", 0, "bool", True, "bool", False, "ptr", 0)
            If @error Or Not IsArray($res) Or $res[0] = 0 Then
                $err = 6
                ExitLoop
            EndIf
            $events[$i] = $res[0]
        Next
    EndIf
    ProgressOn("EDv9 ISO 전체 무결성 검사", "승인된 배포 ISO인지 검증 중입니다.", "0%", -1, -1, 16)
    If $err = 0 Then
        $take = $CHUNK
        If $seal[1] < $take Then $take = $seal[1]
        If __SONG_ISO_PipeBegin($k, $fd, $buf[$cur], $ov[$cur], $events[$cur], 0, $take) Then
            $active[$cur] = True
        Else
            $err = 6
        EndIf
    EndIf
    While $err = 0 And $pos < $seal[1]
        $count = __SONG_ISO_PipeEnd($k, $fd, $ov[$cur])
        Local $readErr = @error
        $active[$cur] = False
        If $readErr Or $count <> $take Then
            $err = 6
            ExitLoop
        EndIf
        $end = $pos + $count
        ; Submit the next read BEFORE hashing this buffer.
        If $end < $seal[1] Then
            $nextTake = $CHUNK
            If $seal[1] - $end < $nextTake Then $nextTake = $seal[1] - $end
            If Not __SONG_ISO_PipeBegin($k, $fd, $buf[$next], $ov[$next], $events[$next], $end, $nextTake) Then
                $err = 6
                ExitLoop
            EndIf
            $active[$next] = True
        EndIf
        $lo = $seal[0]
        If $lo < $pos Then $lo = $pos
        $hi = $seal[0] + 64
        If $hi > $end Then $hi = $end
        If $lo < $hi Then
            For $j = $lo To $hi - 1
                DllStructSetData($buf[$cur], 1, Asc("0"), ($j - $pos) + 1)
            Next
        EndIf
        $res = DllCall($b, "long", "BCryptHashData", "ptr", $ctx[1], "ptr", DllStructGetPtr($buf[$cur]), "ulong", $count, "ulong", 0)
        If @error Or Not IsArray($res) Or $res[0] <> 0 Then
            $err = 7
            ExitLoop
        EndIf
        $pos = $end
        $pct = Int($pos * 100 / $seal[1])
        If $pct <> $last Then
            $last = $pct
            ProgressSet($pct, "ISO 전체 SHA-256 검사 중 (" & $pct & "%)")
        EndIf
        $cur = $next
        $next = 1 - $cur
        $take = $nextTake
    WEnd
    ; Check the same extra-sector condition. Unknown I/O errors force
    ; the original full synchronous verifier; extra data always fails.
    If $err = 0 Then
        $res = __SONG_ISO_PipeBegin($k, $fd, $buf[0], $ov[0], $events[0], $seal[1], 2048)
        $tailErr = @error
        $tailCode = @extended
        If $res Then
            $active[0] = True
            $count = __SONG_ISO_PipeEnd($k, $fd, $ov[0])
            $tailErr = @error
            $tailCode = @extended
            $active[0] = False
            If Not $tailErr And $count <> 0 Then $err = 8
        EndIf
        If $tailErr And $tailCode <> 38 And $tailCode <> 87 And $tailCode <> 27 Then $err = 6
    EndIf
    If $err = 0 Then
        Local $result = DllStructCreate("byte[32]")
        $done = DllCall($b, "long", "BCryptFinishHash", "ptr", $ctx[1], "ptr", DllStructGetPtr($result), "ulong", 32, "ulong", 0)
        If @error Or Not IsArray($done) Or $done[0] <> 0 Then
            $err = 9
        Else
            $hash = StringUpper(Hex(DllStructGetData($result, 1)))
        EndIf
    EndIf
    ; Cancel and drain all pending requests before freeing buffers/events.
    For $i = 0 To 1
        If $active[$i] Then
            DllCall($k, "bool", "CancelIoEx", "handle", $fd, "ptr", DllStructGetPtr($ov[$i]))
            __SONG_ISO_PipeEnd($k, $fd, $ov[$i])
            $active[$i] = False
        EndIf
        If $events[$i] Then DllCall($k, "bool", "CloseHandle", "handle", $events[$i])
    Next
    __SONG_ISO_BCryptEnd($ctx)
    DllCall($k, "bool", "CloseHandle", "handle", $fd)
    DllClose($k)
    DllClose($b)
    ProgressOff()
    If $err Then Return SetError($err, 0, False)
    If StringLen($hash) <> 64 Or $hash <> $seal[2] Then Return SetError(10, 0, False)
    Return True
EndFunc

Func __SONG_ISO_Verify()
    Local $seal = __SONG_ISO_ReadSeal()
    If Not IsArray($seal) Then Return SetError(1, 0, False)
    If StringMid(@ScriptFullPath, 2, 1) <> ":" Then Return SetError(2, 0, False)
    Local $drive = StringLeft(@ScriptFullPath, 2)
    Local $dtype = DllCall("kernel32.dll", "uint", "GetDriveTypeW", "wstr", $drive & "\")
    If @error Or Not IsArray($dtype) Or $dtype[0] <> 5 Then Return SetError(3, 0, False)
    Local $ok = __SONG_ISO_PipeScan("\\.\" & $drive, $seal)
    Local $err = @error
    If $ok Then Return True
    If $err = 8 Or $err = 10 Then Return SetError($err, 0, False)
    ; Compatibility fallback always starts a new whole-media SHA-256 scan.
    Local $verified = __SONG_ISO_VerifySync()
    Local $syncErr = @error
    Return SetError($syncErr, 0, $verified)
EndFunc

Func __SONG_ISO_VerifyOrExit()
    Local $verified = __SONG_ISO_Verify()
    If $verified Then Return
    Local $reason = "오류 코드: " & @error
    __SONG_ISO_Stop($reason)
EndFunc
