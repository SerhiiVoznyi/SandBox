Set wshShell = WScript.CreateObject("WScript.Shell")
startDate = Date

MsgBox "Keep-alive started. It will stop automatically when a new day begins.", _
    vbInformation, "Keep Alive"

' Give yourself 15 seconds to switch to the correct window
WScript.Sleep 15000

Do While Date = startDate
    ' Sends the F15 key
    wshShell.SendKeys "{F15}"
    
    ' Wait 20000 milliseconds (20 seconds)
    WScript.Sleep 20000
Loop