; NSIS hooks for the Windows installer (bundle.windows.nsis.installerHooks).
;
; Up to 1.6.13 the installer was per user: %LOCALAPPDATA%\RemoteDesktop, registered under HKCU. It is
; per machine now (Program Files, HKLM), and Tauri's installer only looks for an earlier install in HKLM,
; so an old per-user copy would stay next to the new one: a second Start menu shortcut, a second entry
; in Installed apps and HKCU file associations that win over the new HKLM ones. Before installing, run
; the old copy's own uninstaller silently. That keeps the app data (the database lives in %APPDATA%,
; and a silent uninstall never deletes it).
;
; The installer runs elevated; HKCU is still the user's own hive unless a different admin account was
; entered at the UAC prompt, and then the old copy stays and can be uninstalled from Installed apps.

!macro NSIS_HOOK_PREINSTALL
  ReadRegStr $R0 HKCU "${UNINSTKEY}" "UninstallString"
  ${If} $R0 != ""
    ReadRegStr $R1 HKCU "${MANUPRODUCTKEY}" ""
    ${If} $R1 != ""
      ; `_?=` makes ExecWait wait for the uninstaller (which then leaves itself and the folder behind).
      ExecWait '$R0 /S _?=$R1'
      Delete "$R1\uninstall.exe"
      RMDir "$R1"
    ${Else}
      ExecWait '$R0 /S'
    ${EndIf}
    DeleteRegKey HKCU "${UNINSTKEY}"
    ; Only the old install dir: the installer keeps its language under the same key.
    DeleteRegValue HKCU "${MANUPRODUCTKEY}" ""
    DeleteRegKey /ifempty HKCU "${MANUPRODUCTKEY}"
    DeleteRegKey /ifempty HKCU "${MANUKEY}"
  ${EndIf}
!macroend
