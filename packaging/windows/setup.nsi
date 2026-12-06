Unicode true
ManifestDPIAware true
RequestExecutionLevel user
!include "MUI2.nsh"
!include "x64.nsh"
!define PRODUCT "Wasla Connect"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\WaslaConnect"

Name "${PRODUCT}"
OutFile "${SETUP_PATH}"
InstallDir "$LOCALAPPDATA\Programs\Wasla Connect"
Icon "${ICON_PATH}"
UninstallIcon "${ICON_PATH}"
SetCompressor /SOLID lzma
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${PRODUCT}"
VIAddVersionKey "FileDescription" "Wasla Connect Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Wasla Connect"

!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\wasla_connect.exe"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Arabic"
!insertmacro MUI_LANGUAGE "Spanish"
!insertmacro MUI_LANGUAGE "French"
!insertmacro MUI_LANGUAGE "SimpChinese"

LangString ShareVerb ${LANG_ENGLISH} "Send with Wasla"
LangString ShareVerb ${LANG_ARABIC} "إرسال عبر وصلة"
LangString ShareVerb ${LANG_SPANISH} "Enviar con Wasla"
LangString ShareVerb ${LANG_FRENCH} "Envoyer avec Wasla"
LangString ShareVerb ${LANG_SIMPCHINESE} "通过 Wasla 发送"

Function .onInit
  ${IfNot} ${Silent}
    !insertmacro MUI_LANGDLL_DISPLAY
  ${EndIf}
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Wasla Connect requires 64-bit Windows."
    Abort
  ${EndIf}
FunctionEnd

Section "Wasla Connect"
  SetShellVarContext current
  SetRegView 64
  Delete "$INSTDIR\pasteboard_plugin.dll"
  !include "${STAGE}\install.nsh"
  SetOutPath "$INSTDIR"
  WriteRegStr HKCU "Software\Classes\*\shell\WaslaConnect.Send" "" "$(ShareVerb)"
  WriteRegStr HKCU "Software\Classes\*\shell\WaslaConnect.Send" "Icon" "$INSTDIR\wasla_connect.exe"
  WriteRegStr HKCU "Software\Classes\*\shell\WaslaConnect.Send" "MultiSelectModel" "Single"
  WriteRegStr HKCU "Software\Classes\*\shell\WaslaConnect.Send\command" "" '"$INSTDIR\wasla_connect.exe" --share "%1"'
  WriteRegStr HKCU "Software\Classes\Directory\shell\WaslaConnect.Send" "" "$(ShareVerb)"
  WriteRegStr HKCU "Software\Classes\Directory\shell\WaslaConnect.Send" "Icon" "$INSTDIR\wasla_connect.exe"
  WriteRegStr HKCU "Software\Classes\Directory\shell\WaslaConnect.Send" "MultiSelectModel" "Single"
  WriteRegStr HKCU "Software\Classes\Directory\shell\WaslaConnect.Send\command" "" '"$INSTDIR\wasla_connect.exe" --share "%1"'
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortCut "$DESKTOP\Wasla Connect.lnk" "$INSTDIR\wasla_connect.exe" "" "$INSTDIR\wasla_connect.exe"
  CreateShortCut "$SMPROGRAMS\Wasla Connect.lnk" "$INSTDIR\wasla_connect.exe" "" "$INSTDIR\wasla_connect.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${PRODUCT}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\wasla_connect.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  SetRegView 64
  Delete "$DESKTOP\Wasla Connect.lnk"
  Delete "$SMPROGRAMS\Wasla Connect.lnk"
  !include "${STAGE}\uninstall.nsh"
  Delete "$INSTDIR\Uninstall.exe"
  DeleteRegKey HKCU "Software\Classes\*\shell\WaslaConnect.Send"
  DeleteRegKey HKCU "Software\Classes\Directory\shell\WaslaConnect.Send"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  RMDir "$INSTDIR"
SectionEnd
