@echo off
chcp 65001 >nul
systeminfo > "C:\DATO\info.txt"

REM ===========================================================
REM             VirtualBox Manage Menu - Teaching Tool
REM ===========================================================
REM Este programa ha sido creado con fines educativos como una 
REM herramienta de práctica para la gestión de máquinas virtuales 
REM utilizando VirtualBox. Está diseñado para ayudar a los estudiantes 
REM y profesionales a familiarizarse con los comandos de VirtualBox y 
REM para su implementación en procesos de automatización.
REM MTI JERM

REM Buscar la ruta de instalación de VirtualBox y agregarla al PATH
for /f "tokens=2,* delims= " %%i in ('reg query "HKLM\SOFTWARE\Oracle\VirtualBox" /v InstallDir 2^>nul') do set "VBOX_INSTALL_PATH=%%j"
if "%VBOX_INSTALL_PATH%"=="" (
    echo VirtualBox no está instalado o no se pudo encontrar la ruta de instalación.
    pause
    exit /b 1
)
set "PATH=%PATH%;%VBOX_INSTALL_PATH%"

:menu
cls
echo ==============================================
echo            VirtualBox Manage Menu
echo ==============================================
echo 1. Crear una nueva máquina virtual
echo 2. Configurar una máquina virtual
echo 3. Crear y adjuntar un disco duro virtual
echo 4. Adjuntar una imagen ISO
echo 5. Iniciar una máquina virtual
echo 6. Apagar una máquina virtual
echo 7. Crear un snapshot
echo 8. Listar snapshots
echo 9. Restaurar un snapshot
echo 10. Eliminar un snapshot
echo 11. Clonar una máquina virtual
echo 12. Listar maquinas virtuales
echo 13. Listar discos duros
echo 14. Tomar captura
echo 15. Mostrar ip de la vm
echo 16. Eliminar máquina virtual
echo 17. Eliminar instantanea de una mv
echo 18. Lista de instantaneas de una mv
echo 19. Habilitar portapapeles
echo 20. Cambiar VRam
echo 21. Redimensionar Disco
echo 22. Mostrar Info MV
echo 23. Compartir Carpeta
echo 24. Hablitar USB
echo 25. Renombrar MV

echo 0. Salir
echo ==============================================
set /p choice=Seleccione una opción: 

if %choice%==1 goto crear_vm
if %choice%==2 goto configurar_vm
if %choice%==3 goto crear_disco
if %choice%==4 goto adjuntar_iso
if %choice%==5 goto iniciar_vm
if %choice%==6 goto apagar_vm
if %choice%==7 goto crear_snapshot
if %choice%==8 goto listar_snapshots
if %choice%==9 goto restaurar_snapshot
if %choice%==10 goto eliminar_snapshot
if %choice%==11 goto clonar_vm
if %choice%==12 goto listar_vm
if %choice%==13 goto listar_hd
if %choice%==14 goto tomar_cap 
if %choice%==15 goto mostrar_ip
if %choice%==16 goto eliminar_maquinav
if %choice%==17 goto eliminar_instantanea
if %choice%==18 goto lista_snapshots
if %choice%==19 goto habilitar_portapapeles
if %choice%==20 goto redimensionar_disco
if %choice%==21 goto cambiar_vram
if %choice%==22 goto mostrar
if %choice%==23 goto compartir_carpeta
if %choice%==24 goto habilitar_usb
if %choice%==25 goto renombrar_vm
if %choice%==0 goto salir

REM Función para verificar si la VM existe
:vm_exists
VBoxManage showvminfo "%1" >nul 2>&1
if %errorlevel% neq 0 (
    echo La máquina virtual "%1" no existe.
    pause
    goto menu
)
goto :eof

REM Función para verificar y crear el controlador de almacenamiento si no existe
:ensure_storagectl
VBoxManage showvminfo "%1" | findstr /i /c:"SATA Controller" >nul
if %errorlevel% neq 0 (
    echo Creando controlador de almacenamiento...
    VBoxManage storagectl "%1" --name "SATA Controller" --add sata --controller IntelAhci
)
goto :eof

REM Función para verificar si el disco duro ya existe
:hdd_exists
VBoxManage list hdds | findstr /i "%1" >nul
if %errorlevel% equ 0 (
    echo El disco duro virtual "%1" ya existe.
    pause
    goto menu
)
goto :eof


:renombrar_vm
cls
echo ==============================================
echo           Renombrar Maquina Virtual 
echo ==============================================
set /p "vm_antiguo=Introduce el nombre Actual de la VM : "
set /p "vm_nuevo=Introduce el nuevo nombre de la VM : "
echo.
echo. Cambiando nombre
VBoxManage modifyvm "%vm_antiguo%" --name "%vm_nuevo%"
pause
goto menu

:habilitar_usb
cls
echo ---------------
echo Habilitar Dispositivos externos
echo -----------------
set /p vmname= Nombre de a vm:
call :vm_exists "%vmname%"
echo Habilitando controlador usb..
VBoxManage modifyvm %vmname% --usbxhci on 
echo Proceso completo
pause 
goto menu


:mostrar
cls
echo ==============================================
echo          Mostrar Info máquina virtual
echo ==============================================
set /p vmname=Nombre de la nueva VM: 
VBoxManage showvminfo "%vmname%"
pause
goto menu

:compartir_carpeta
cls
echo ==============================================
echo           Compartir Carpeta
echo ==============================================
set /p vmname=Nombre de la VM a utilizar: 
set /p foldername=Nombre de la carpeta a compartir:
set /p folderpath=Ruta de la carpeta a compartir:
VBoxManage sharedfolder add %vmname% --name %foldername% --hostpath %folderpath% --automount
pause 
goto menu










:crear_vm
cls
echo ==============================================
echo          Crear una nueva máquina virtual
echo ==============================================
set /p vmname=Nombre de la nueva VM: 
VBoxManage createvm --name "%vmname%" --register
pause
goto menu

:configurar_vm
cls
echo ==============================================
echo          Configurar una máquina virtual
echo ==============================================
set /p vmname=Nombre de la VM a configurar: 
call :vm_exists "%vmname%"
set /p memory=Cantidad de memoria (MB): 
set /p cpus=Número de CPUs: 
VBoxManage modifyvm "%vmname%" --memory %memory% --cpus %cpus%
pause
goto menu

:crear_disco
cls
echo ==============================================
echo    Crear y adjuntar un disco duro virtual
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
call :ensure_storagectl "%vmname%"
set /p disko=DIRECTORIO de disco duro (incluya la ruta completa y el nombre del archivo, ej. C:\ruta\a\disco.vdi): 
set /p size=Tamaño del disco (en MB): 
call :hdd_exists "%disko%"
VBoxManage createhd --filename "%disko%" --size %size%
VBoxManage storageattach "%vmname%" --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium "%disko%"
pause
goto menu

:adjuntar_iso
cls
echo ==============================================
echo            Adjuntar una imagen ISO
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
call :ensure_storagectl "%vmname%"
set /p iso=DIRECTORIO de la imagen ISO (incluya la ruta completa y el nombre del archivo, ej. C:\ruta\a\imagen.iso): 
VBoxManage storageattach "%vmname%" --storagectl "SATA Controller" --port 1 --device 0 --type dvddrive --medium "%iso%"
pause
goto menu

:iniciar_vm
cls
echo ==============================================
echo           Iniciar una máquina virtual
echo ==============================================
set /p vmname=Nombre de la VM a iniciar: 
call :vm_exists "%vmname%"
VBoxManage startvm "%vmname%" --type headless
pause
goto menu

:apagar_vm
cls
echo ==============================================
echo           Apagar una máquina virtual
echo ==============================================
set /p vmname=Nombre de la VM a apagar: 
call :vm_exists "%vmname%"
VBoxManage controlvm "%vmname%" poweroff
pause
goto menu

:crear_snapshot
cls
echo ==============================================
echo             Crear un snapshot
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
set /p snapshotname=Nombre del snapshot: 
set /p description=Descripción del snapshot: 
VBoxManage snapshot "%vmname%" take "%snapshotname%" --description "%description%"
pause
goto menu

:listar_snapshots
cls
echo ==============================================
echo           Listar snapshots
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
VBoxManage snapshot "%vmname%" list
pause
goto menu

:restaurar_snapshot
cls
echo ==============================================
echo          Restaurar un snapshot
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
set /p snapshotname=Nombre del snapshot a restaurar: 
VBoxManage snapshot "%vmname%" restore "%snapshotname%"
pause
goto menu

:eliminar_snapshot
cls
echo ==============================================
echo          Eliminar un snapshot
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
set /p snapshotname=Nombre del snapshot a eliminar: 
VBoxManage snapshot "%vmname%" delete "%snapshotname%"
pause
goto menu

:clonar_vm
cls
echo ==============================================
echo           Clonar una máquina virtual
echo ==============================================
set /p vmname=Nombre de la VM a clonar: 
call :vm_exists "%vmname%"
set /p clonename=Nombre de la nueva VM clonada: 
VBoxManage clonevm "%vmname%" --name "%clonename%" --register
pause
goto menu

:listar_vm
cls
echo ==============================================
echo           Listar maquinas virtuales
echo ==============================================
echo Generando archivo en la ruta del BAT...
echo.

VBoxManage list vms > "listas_disponibles.txt" 2>nul

if %errorlevel% equ 0 (
    echo Archivo creado correctamente: listas_disponibles.txt
) else (
    echo Error al obtener la lista de maquinas virtuales.
)

pause
goto menu


:listar_hd
cls
echo ==============================================
echo           Listar discos duros
echo ==============================================
echo Generando archivo en la ruta del BAT...
echo.

VBoxManage list hdds > "discos_registrados.txt" 2>nul

if %errorlevel% equ 0 (
    echo Archivo creado correctamente: discos_registrados.txt
) else (
    echo Error al obtener la lista de discos duros.
)

pause
goto menu


:tomar_cap
cls
echo ==============================================
echo        Tomar captura de pantalla
echo ==============================================

set /p vmname=Nombre de la VM: 

if "%vmname%"=="" (
    echo Debes ingresar un nombre de VM.
    pause
    goto tomar_cap
)

call :vm_exists "%vmname%"

set /p imgpath=Ruta completa y nombre de la imagen (Ej: C:\captura.png): 

if "%imgpath%"=="" (
    echo Debes ingresar una ruta valida.
    pause
    goto tomar_cap
)

echo Tomando captura...
VBoxManage controlvm "%vmname%" screenshotpng "%imgpath%" >nul 2>nul

if %errorlevel% equ 0 (
    echo Captura guardada exitosamente en:
    echo %imgpath%
) else (
    echo Hubo un error al tomar la captura.
    echo Verifica:
    echo - Que la VM este encendida
    echo - Que el nombre sea correcto
    echo - Que la ruta exista
)

pause
goto menu


:mostrar_ip
cls
echo ==============================================
echo             Obtener IP de la VM
echo ==============================================

set /p vmname=Nombre de la VM: 

if "%vmname%"=="" (
    echo Debes ingresar un nombre de VM.
    pause
    goto mostrar_ip
)

call :vm_exists "%vmname%"

echo Buscando direccion IP...
echo.

VBoxManage guestproperty get "%vmname%" "/VirtualBox/GuestInfo/Net/0/V4/IP" > temp_ip.txt 2>nul

if %errorlevel% neq 0 (
    echo No se pudo obtener la IP.
    echo Asegurate de que:
    echo - La VM este encendida
    echo - Tenga red activa
    echo - Tenga Guest Additions instaladas

    if exist temp_ip.txt del temp_ip.txt
    pause
    goto menu
)

set "VM_IP="

for /f "tokens=2 delims=:" %%a in ('findstr "Value:" temp_ip.txt') do (
    set "VM_IP=%%a"
)

if defined VM_IP (
    echo La IP de la maquina es:%VM_IP%

    echo %VM_IP% > "ip_maquina.txt"

    echo.
    echo La IP fue guardada en:
    echo ip_maquina.txt
) else (
    echo La maquina no tiene IP asignada actualmente.
)

if exist temp_ip.txt del temp_ip.txt

pause
goto menu

:salir
exit



:eliminar_maquinav
cls
echo ==============================================
echo          Eliminar un máquina virtual
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
VBoxManage unregistervm "%vmname%" --delete
pause
goto menu


:eliminar_instantanea
cls
echo ==============================================
echo          Eliminar instantanea de una mv
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
VBoxManage snapshot "%vmname%" delete "%snapshotname%"
goto menu

:lista_snapshots
cls
echo ==============================================
echo           Listar instantaneas de un mv
echo ==============================================
set /p vmname=Nombre de la VM: 
call :vm_exists "%vmname%"
VBoxManage snapshot "%vmname%" list
pause
goto menu

:habilitar_portapapeles
cls
echo ==============================================
echo   Habilitar Portapapeles Bidireccional
echo ==============================================
set /p vmname=Nombre de la VM a modificar: 
call :vm_exists "%vmname%"
echo.
echo Modificando la maquina virtual...
VBoxManage modifyvm "%vmname%" --clipboard-mode bidirectional
echo.
echo !El portapapeles bidireccional ha sido activado!
pause
goto menu

:redimensionar_disco
cls
echo ===================================================
echo   Redimensionar un Disco Duro Virtual (.vdi)
echo ===================================================
set /p disko=DIRECTORIO del disco duro (ruta completa y archivo .vdi, ej. C:\ruta\disco.vdi): 

:: Validacion correcta: Verificamos que el archivo SI exista
if not exist "%disko%" (
    echo.
    echo [ERROR] No se encuentra el archivo .vdi en la ruta especificada.
    pause
    goto menu
)

set /p nuevo_tamano=Nuevo tamaño del disco (en MB, ej. 40960 para 40GB): 

echo.
echo Redimensionando el disco...
VBoxManage modifymedium disk "%disko%" --resize %nuevo_tamano%

if %errorlevel% equ 0 (
    echo.
    echo [OK] El disco se ha redimensionado correctamente a %nuevo_tamano% MB.
    echo Recuerda que aun debes expandir la particion desde el administrador de discos del sistema operativo invitado.
) else (
    echo.
    echo [ERROR] Hubo un problema al intentar redimensionar el disco. Verifica que el disco no tenga Snapshots o que el tamano nuevo sea mayor al actual.
)

pause
goto menu

:cambiar_vram
cls
echo ==============================================
echo      Modificar Memoria de Video (VRAM)
echo ==============================================
set /p vmname=Nombre de la VM a modificar: 
call :vm_exists "%vmname%"
echo.
set /p vram=Cantidad de memoria de video en MB (maximo sugerido 128 o 256): 
echo.
echo Modificando la maquina virtual...
VBoxManage modifyvm "%vmname%" --vram %vram%
echo.
echo [OK] La memoria de video se ha actualizado a %vram% MB.
pause
goto menu