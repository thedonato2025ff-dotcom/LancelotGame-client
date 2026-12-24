; =====================================================================
;  LANCELOT GAMES CLIENT - Instalador (NSIS 3)
;  Compilar:  makensis.exe LancelotClient.nsi
;  Salida:    LancelotClient_Setup.exe
;
;  NOTA: NO usar $PLUGINSDIR para respaldos: en modo silencioso esta
;  vacio hasta que se carga un plugin (causa por la que se perdian
;  los respaldos). Se usa $INSTDIR\_lg_user_backup (mismo volumen).
; =====================================================================
Unicode true
!include "MUI2.nsh"
!include "FileFunc.nsh"

!define PRODUCT     "LanceLoTGames Client"
!define VERSION     "1.1.0"
!define PUBLISHER   "LanceLoTGames"
!define REGKEY      "Software\LanceLoTGames\Client"
!define UNINSTKEY   "Software\Microsoft\Windows\CurrentVersion\Uninstall\LanceLoTGames"
!define BKDIR       "$INSTDIR\_lg_user_backup"

Name "${PRODUCT} ${VERSION}"
OutFile "LancelotClient_Setup.exe"
InstallDir "C:\LanceLoTGames"
InstallDirRegKey HKLM "${REGKEY}" "InstallDir"
RequestExecutionLevel admin
BrandingText "${PUBLISHER} - ${VERSION}"
ShowInstDetails nevershow
SetCompressor /SOLID lzma
SetCompressorDictSize 64

VIProductVersion "1.1.0.0"
VIAddVersionKey "ProductName"     "${PRODUCT}"
VIAddVersionKey "ProductVersion"  "${VERSION}"
VIAddVersionKey "FileVersion"     "1.1.0.0"
VIAddVersionKey "FileDescription" "Instalador de ${PRODUCT}"
VIAddVersionKey "CompanyName"     "${PUBLISHER}"
VIAddVersionKey "LegalCopyright"  "${PUBLISHER}"

!define MUI_ICON "payload\LancelotClient.ico"
!define MUI_UNICON "payload\LancelotClient.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "Bienvenido a la instalacion de ${PRODUCT}.$\r$\n$\r$\nVersion ${VERSION} - Alpha.$\r$\n$\r$\nSe instalara el cliente completo (aproximadamente 900 MB).$\r$\n$\r$\nSi ya tenes una version instalada, se actualizaran los archivos$\r$\nconservando tu configuracion, binds, avatar y graffitis.$\r$\n$\r$\nPresiona Siguiente para continuar."
!define MUI_FINISHPAGE_RUN "$INSTDIR\hl.exe"
!define MUI_FINISHPAGE_RUN_PARAMETERS "-game cstrike -steam -noforcemparms -noupdate"
!define MUI_FINISHPAGE_RUN_TEXT "Ejecutar ${PRODUCT}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

!insertmacro MUI_LANGUAGE "Spanish"

; =====================================================================
;  Seccion principal
; =====================================================================
Section "Cliente ${PRODUCT}" SecCore
  SectionIn RO

  DetailPrint "Preparando instalacion..."
  DetailPrint "Carpeta: $INSTDIR"

  ; --- ACTUALIZACION: respaldar lo del usuario con Rename (binario-safe) ---
  IfFileExists "$INSTDIR\cstrike\config.cfg" 0 no_backup
    DetailPrint "Actualizacion detectada: se conserva tu configuracion, avatar y graffitis."
    RMDir /r "${BKDIR}"
    CreateDirectory "${BKDIR}"
    Rename "$INSTDIR\cstrike\config.cfg" "${BKDIR}\config.cfg"

    IfFileExists "$INSTDIR\platform\userdata\avatar.tga" 0 bk_av
      Rename "$INSTDIR\platform\userdata\avatar.tga" "${BKDIR}\avatar.tga"
    bk_av:
    IfFileExists "$INSTDIR\platform\userdata\avatar_64blank.tga" 0 bk_av2
      Rename "$INSTDIR\platform\userdata\avatar_64blank.tga" "${BKDIR}\avatar_64blank.tga"
    bk_av2:

    ; graffitis del usuario (todos menos los de Lancelot)
    CreateDirectory "${BKDIR}\logos"
    FindFirst $0 $1 "$INSTDIR\cstrike\logos\*.bmp"
    logos_loop:
      StrCmp $1 "" logos_done
      StrCmp $1 "lancelot.bmp" logos_next
      StrCmp $1 "argentum.bmp" logos_next
      Rename "$INSTDIR\cstrike\logos\$1" "${BKDIR}\logos\$1"
    logos_next:
      FindNext $0 $1
      Goto logos_loop
    logos_done:
    FindClose $0
  no_backup:

  ; --- extraer el cliente ---
  DetailPrint "Instalando archivos (esto puede tardar unos minutos)..."
  SetOverwrite on
  SetOutPath "$INSTDIR"
  File /r "payload\*.*"

  ; --- devolver la configuracion del usuario ---
  IfFileExists "${BKDIR}\config.cfg" 0 rs_cfg
    Delete "$INSTDIR\cstrike\config.cfg"
    Rename "${BKDIR}\config.cfg" "$INSTDIR\cstrike\config.cfg"
  rs_cfg:
  IfFileExists "${BKDIR}\avatar.tga" 0 rs_av
    Delete "$INSTDIR\platform\userdata\avatar.tga"
    Rename "${BKDIR}\avatar.tga" "$INSTDIR\platform\userdata\avatar.tga"
  rs_av:
  IfFileExists "${BKDIR}\avatar_64blank.tga" 0 rs_av2
    Delete "$INSTDIR\platform\userdata\avatar_64blank.tga"
    Rename "${BKDIR}\avatar_64blank.tga" "$INSTDIR\platform\userdata\avatar_64blank.tga"
  rs_av2:
  IfFileExists "${BKDIR}\logos\*.*" 0 rs_lg_done
    FindFirst $0 $1 "${BKDIR}\logos\*.bmp"
    rlogos_loop:
      StrCmp $1 "" rlogos_done
      Delete "$INSTDIR\cstrike\logos\$1"
      Rename "${BKDIR}\logos\$1" "$INSTDIR\cstrike\logos\$1"
      FindNext $0 $1
      Goto rlogos_loop
    rlogos_done:
    FindClose $0
  rs_lg_done:
  ; limpiar respaldo (solo si quedo vacio)
  RMDir "${BKDIR}\logos"
  RMDir "${BKDIR}"

  ; --- permisos de escritura para que el juego guarde configs ---
  DetailPrint "Ajustando permisos..."
  nsExec::ExecToStack 'icacls "$INSTDIR" /grant *S-1-5-32-545:(OI)(CI)M /T /C /Q'

  ; --- desinstalador + registro ---
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKLM "${REGKEY}" "InstallDir" "$INSTDIR"
  WriteRegStr HKLM "${REGKEY}" "Version" "${VERSION}"

  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayName" "${PRODUCT}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "${UNINSTKEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKLM "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNINSTKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\LancelotClient.ico"
  WriteRegStr HKLM "${UNINSTKEY}" "URLInfoAbout" "https://github.com/thedonato2025ff-dotcom/LancelotGame-client"
  WriteRegDWORD HKLM "${UNINSTKEY}" "EstimatedSize" $0
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoRepair" 1

  DetailPrint "Instalacion completada."
SectionEnd

Section "Acceso directo en el Escritorio" SecDesktop
  CreateShortcut "$DESKTOP\LanceLoTGames Client.lnk" "$INSTDIR\hl.exe" "-game cstrike -steam -noforcemparms -noupdate" "$INSTDIR\LancelotClient.ico"
SectionEnd

Section "Acceso directo en el Menu Inicio" SecStartMenu
  CreateDirectory "$SMPROGRAMS\LanceLoTGames"
  CreateShortcut "$SMPROGRAMS\LanceLoTGames\LanceLoTGames Client.lnk" "$INSTDIR\hl.exe" "-game cstrike -steam -noforcemparms -noupdate" "$INSTDIR\LancelotClient.ico"
  CreateShortcut "$SMPROGRAMS\LanceLoTGames\Actualizar Cliente.lnk" "$INSTDIR\Actualizar Lancelot.exe" "" "$INSTDIR\LancelotClient.ico"
  CreateShortcut "$SMPROGRAMS\LanceLoTGames\Limpiar Cache.lnk" "$INSTDIR\Limpiar_Cache_CS.bat" "" "$INSTDIR\LancelotClient.ico"
  CreateShortcut "$SMPROGRAMS\LanceLoTGames\Desinstalar.lnk" "$INSTDIR\Uninstall.exe" "" "$INSTDIR\LancelotClient.ico"
SectionEnd

; =====================================================================
;  Desinstalador
; =====================================================================
Section "Uninstall"
  ; guardas: no borrar si $INSTDIR es una raiz de unidad (ej. "C:\")
  StrLen $1 $INSTDIR
  IntCmp $1 3 uninstall_done uninstall_done uninstall_check
  uninstall_check:
    IfFileExists "$INSTDIR\Uninstall.exe" 0 uninstall_done
  uninstall_ok:

  ; conservar configuracion/avatar? (se respalda en %TEMP% y se devuelve)
  MessageBox MB_YESNO|MB_ICONQUESTION "Conservar tu configuracion, avatar y graffitis?" IDYES keep_user IDNO wipe_all

  keep_user:
    RMDir /r "$TEMP\LanceLoTGames_keep"
    CreateDirectory "$TEMP\LanceLoTGames_keep"
    IfFileExists "$INSTDIR\cstrike\config.cfg" 0 k1
      Rename "$INSTDIR\cstrike\config.cfg" "$TEMP\LanceLoTGames_keep\config.cfg"
    k1:
    IfFileExists "$INSTDIR\platform\userdata\avatar.tga" 0 k2
      Rename "$INSTDIR\platform\userdata\avatar.tga" "$TEMP\LanceLoTGames_keep\avatar.tga"
    k2:
    IfFileExists "$INSTDIR\platform\userdata\avatar_64blank.tga" 0 k3
      Rename "$INSTDIR\platform\userdata\avatar_64blank.tga" "$TEMP\LanceLoTGames_keep\avatar_64blank.tga"
    k3:
    CreateDirectory "$TEMP\LanceLoTGames_keep\logos"
    FindFirst $0 $1 "$INSTDIR\cstrike\logos\*.bmp"
    uloop:
      StrCmp $1 "" uloop_done
      Rename "$INSTDIR\cstrike\logos\$1" "$TEMP\LanceLoTGames_keep\logos\$1"
      FindNext $0 $1
      Goto uloop
    uloop_done:
    FindClose $0

    RMDir /r "$INSTDIR"

    ; devolver lo conservado
    CreateDirectory "$INSTDIR\cstrike"
    CreateDirectory "$INSTDIR\cstrike\logos"
    CreateDirectory "$INSTDIR\platform\userdata"
    IfFileExists "$TEMP\LanceLoTGames_keep\config.cfg" 0 k4
      Rename "$TEMP\LanceLoTGames_keep\config.cfg" "$INSTDIR\cstrike\config.cfg"
    k4:
    IfFileExists "$TEMP\LanceLoTGames_keep\avatar.tga" 0 k5
      Rename "$TEMP\LanceLoTGames_keep\avatar.tga" "$INSTDIR\platform\userdata\avatar.tga"
    k5:
    IfFileExists "$TEMP\LanceLoTGames_keep\avatar_64blank.tga" 0 k6
      Rename "$TEMP\LanceLoTGames_keep\avatar_64blank.tga" "$INSTDIR\platform\userdata\avatar_64blank.tga"
    k6:
    FindFirst $0 $1 "$TEMP\LanceLoTGames_keep\logos\*.bmp"
    dloop:
      StrCmp $1 "" dloop_done
      Rename "$TEMP\LanceLoTGames_keep\logos\$1" "$INSTDIR\cstrike\logos\$1"
      FindNext $0 $1
      Goto dloop
    dloop_done:
    FindClose $0
    RMDir /r "$TEMP\LanceLoTGames_keep"
    Goto uninstall_files

  wipe_all:
    RMDir /r "$INSTDIR"

  uninstall_files:
    Delete "$DESKTOP\LanceLoTGames Client.lnk"
    RMDir /r "$SMPROGRAMS\LanceLoTGames"
    DeleteRegKey HKLM "${UNINSTKEY}"
    DeleteRegKey HKLM "${REGKEY}"
  uninstall_done:
SectionEnd
