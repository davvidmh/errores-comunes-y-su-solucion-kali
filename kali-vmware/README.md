# Errores comunes y su solución en Kali

Apuntes rápidos de errores que me fueron saliendo en mi máquina virtual de Kali Linux (VMware Workstation) y cómo los arreglé para no volver a perder tiempo.

## 1. El cursor desaparece al entrar a la VM

Metía el mouse en Kali y el puntero se volvía invisible. En `dmesg` me salía `vmwgfx: [drm] Unknown Cursor Type!`.

Lo arreglé forzando el cursor por software en Xorg. Creé `/etc/X11/xorg.conf.d/20-modesetting-swcursor.conf`:

```text
Section "Device"
    Identifier "VMware SVGA"
    Driver "modesetting"
    Option "SWcursor" "true"
EndSection
```

Después reinicié la sesión gráfica y volvió a verse:

```bash
sudo systemctl restart lightdm
```

## 2. Error en la carpeta compartida del escritorio (`Transport endpoint is not connected`)

Después de hacer una instantánea y reiniciar la sesión gráfica, XFCE me tiró un error al cargar el escritorio diciendo que `/home/kali/Desktop/Compartido` no estaba conectado (`Transport endpoint is not connected`).

Resultó que en el archivo `.vmx` de la VM tenía `isolation.tools.hgfs.disable = "TRUE"`, así que VMware había desconectado las carpetas compartidas.

Lo volví a activar desde Windows:

```powershell
vmrun -T ws enableSharedFolders "ruta\a\mi\kali.vmx"
```

Y dentro de Kali monté de nuevo la carpeta y recargué el escritorio:

```bash
sudo systemctl start home-kali-Desktop-Compartido.mount
xfdesktop --reload
```

## 3. ProxyChains no conecta de fábrica en Kali

Al correr `proxychains4` por primera vez me fallaba porque trae `socks4 127.0.0.1 9050` por defecto, pero `tor` no viene instalado ni encendido.

Instalé Tor, cambié `/etc/proxychains4.conf` a `dynamic_chain` con `socks5 127.0.0.1 9050` y lo arranco solo cuando lo necesito:

```bash
sudo apt install -y tor
sudo systemctl disable tor
sudo systemctl start tor
```

## 4. El teclado cambia a `latam` y dejan de funcionar `Ctrl + \`, `[` y `]`

En QTerminal me dejó de funcionar `Ctrl + \` para dividir la terminal. Aunque tenía `us,latam` en `/etc/default/keyboard` y XFCE, la sesión se había quedado en el grupo 1 (`latam`), donde la tecla `\` manda `}` y rompe los atajos.

Para regresarlo al momento a teclado ANSI estadounidense (`us`):

```bash
setxkbmap -model pc104 -layout us
```

Si no quieres que vuelva a cambiarse solo, deja solo `us` en **Configuración → Teclado → Distribución** en XFCE.


