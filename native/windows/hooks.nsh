; Stop the app and its backend before install/uninstall: a running backend locks resources\*.exe.
; japanophile-mcp-app.exe is the name the app had up to 0.3.1.
!macro KillJapanophileProcesses
  DetailPrint "Stopping Japanophile MCP..."
  ExecWait 'taskkill /F /IM japanophile-mcp-backend.exe /T' $0
  ExecWait 'taskkill /F /IM japanophile-mcp-native.exe /T' $0
  ExecWait 'taskkill /F /IM japanophile-mcp-app.exe /T' $0
  Sleep 2000
!macroend

!macro NSIS_HOOK_PREINSTALL
  !insertmacro KillJapanophileProcesses
  Delete "$INSTDIR\japanophile-mcp-app.exe"
!macroend

!macro NSIS_HOOK_PREUNINSTALL
  !insertmacro KillJapanophileProcesses
!macroend
