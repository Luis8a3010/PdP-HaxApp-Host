# Host de Fútbol 3D

**Español** · [English](README.en.md) · [Português (Brasil)](README.pt-BR.md)

Programa para tener una sala de **Fútbol 3D** de [PdP HaxApp](https://github.com/Luis8a3010/PdP-HaxApp) abierta las 24 horas en un servidor Linux, sin dejar un PC encendido.

- Un solo archivo de unos 8 MB, sin dependencias.
- El servidor solo lleva la partida; cada jugador la dibuja en su PC, con el motor normal o con Unreal.
- Se entra con [PdP HaxApp 1.5.3](https://github.com/Luis8a3010/PdP-HaxApp/releases/latest). Desde la web de HaxBall no se puede.

**Contenido:** [Qué hace falta](#qué-hace-falta) · [1. Contratar la VPS](#1-contratar-la-vps) · [2. Abrir el puerto](#2-abrir-el-puerto) · [3. Instalarlo](#3-instalarlo) · [4. Configurar la sala](#4-configurar-la-sala) · [5. Abrirla](#5-abrirla) · [Uso diario](#uso-diario) · [Actualizar](#actualizar) · [Problemas](#problemas) · [Desinstalar](#desinstalar)

## Qué hace falta

| | |
|---|---|
| **Servidor** | VPS con 1 núcleo y 512 MB de memoria. Basta el plan más barato |
| **Procesador** | x86 de 64 bits (Intel o AMD). Los planes ARM no sirven |
| **Sistema** | Ubuntu 22.04 o 24.04, o Debian 12 |
| **Red** | IP pública y un puerto UDP abierto: el 47000 |
| **Ubicación** | La más cercana a quienes van a jugar: de ella depende el ping de todos |

## 1. Contratar la VPS

Al crear el servidor, elige **Ubuntu 24.04**, arquitectura **x86** y la región más cercana. El proveedor te da una **IP** y una contraseña de `root` (o te pide una clave SSH). En los pasos siguientes, cambia `IP` por la tuya.

## 2. Abrir el puerto

Muchos proveedores tienen un cortafuegos propio en su panel web, además del que lleva el servidor. Si el tuyo lo tiene, añade una regla de entrada:

| Protocolo | Puerto | Origen |
|---|---|---|
| UDP | 47000 | Cualquiera (`0.0.0.0/0`) |

Suele llamarse *Firewall*, *Security Group* o *Security List*. No cierres el puerto 22 TCP: es el que usas para entrar.

## 3. Instalarlo

En tu PC, abre PowerShell y entra en el servidor:

```powershell
ssh root@IP
```

La primera vez pregunta si confías en él: escribe `yes`. Al escribir la contraseña no se ve nada en pantalla; es normal. Si tu proveedor da otro usuario, por ejemplo `ubuntu`, usa `ubuntu@IP`.

Ya dentro, copia y pega:

```bash
curl -fLO https://github.com/Luis8a3010/PdP-HaxApp-Host/releases/latest/download/host-futbol3d-linux-x64.tar.gz
tar xzf host-futbol3d-linux-x64.tar.gz
cd host-futbol3d
sudo bash instalar.sh
```

El instalador copia el programa a `/opt/sala`, crea un usuario sin privilegios para ejecutarlo, registra el servicio y abre el puerto en `ufw` si está activo.

## 4. Configurar la sala

```bash
sala ajustes
```

| Ajuste | Para qué sirve |
|---|---|
| `NOMBRE` | Nombre de la sala |
| `CLAVE` | Contraseña para entrar. Vacía, entra quien tenga el enlace |
| `ADMIN` | Clave de administrador. Conviene ponerla, y que sea larga |
| `PLAZAS` | Cuántas personas caben |
| `ARBITRO` | `paciente`, `normal` o `estricto` |
| `ENTRADA` | `si` para que los equipos salgan al campo antes de cada partido |
| `PUERTO` | Puerto UDP. Si lo cambias, abre también el nuevo |

Si un valor lleva espacios, va entre comillas. En las claves, usa solo letras y números. `TOKEN` se deja como está: lo rellena el paso siguiente. Se guarda con **Ctrl + O**, **Enter**, y se sale con **Ctrl + X**.

## 5. Abrirla

```bash
sala abrir
```

1. Pide un token. Sácalo en <https://www.haxball.com/headlesstoken>, resolviendo el captcha. Caduca en unos minutos, así que úsalo enseguida.
2. Pégalo (clic derecho en PowerShell) y pulsa **Enter**.
3. Aparece el enlace de la sala. Compártelo.

Cada jugador entra desde la aplicación, en **Jugar → Con enlace**. La sala sigue abierta aunque cierres PowerShell.

### Ser administrador

Con `ADMIN` puesta, escribe en el chat de la sala `!admin` y tu clave. Nadie más ve ese mensaje. Sin `ADMIN`, manda la primera persona que entra.

El administrador reparte los equipos, empieza los partidos y elige a los porteros desde la aplicación. «Servidor» aparece como espectador y no ocupa ninguna plaza.

## Uso diario

| Orden | Qué hace |
|---|---|
| `sala abrir` | Abre la sala con un token nuevo |
| `sala enlace` | Repite el enlace |
| `sala cerrar` | Cierra la sala |
| `sala estado` | Dice si está abierta |
| `sala registro` | Muestra quién entra, los goles y los avisos. Se sale con **Ctrl + C** |
| `sala ajustes` | Cambia la configuración |

HaxBall exige un token nuevo cada vez que se abre una sala. Por eso, si la VPS se reinicia, hay que volver a usar `sala abrir`, y el enlace cambia.

## Actualizar

La sala y la aplicación tienen que ser de versiones compatibles. Cuando salga una nueva, repite el [paso 3](#3-instalarlo) y usa `sala abrir`. Los ajustes se conservan.

## Problemas

| Qué pasa | Qué hacer |
|---|---|
| Pide un captcha o se cierra al abrir | El token ha caducado o ya se usó. Saca otro |
| No se llega al anfitrión al entrar | El puerto UDP está cerrado. Revisa el [paso 2](#2-abrir-el-puerto) |
| En Oracle Cloud sigue sin entrar nadie | Sus imágenes de Ubuntu bloquean los puertos por dentro. Ejecuta `sudo iptables -I INPUT -p udp --dport 47000 -j ACCEPT` |
| Avisa de que la sala usa otra versión | Actualiza la aplicación o la sala, para que las dos sean la misma |
| `Exec format error` | El servidor es ARM. Hace falta uno x86 |
| Mucho ping para todos | El servidor está lejos. Elige una región más cercana |
| Cualquier otra cosa | `sala registro` muestra el motivo |

## Desinstalar

```bash
sala cerrar
sudo rm -rf /opt/sala /usr/local/bin/sala /etc/systemd/system/sala.service
sudo userdel sala
sudo systemctl daemon-reload
```

Borra también los ajustes.

## Seguridad

- `sala.env` guarda el token y las claves, y solo `root` puede leerlo. No lo compartas ni lo subas a ningún sitio.
- El programa funciona con un usuario propio, sin permisos de administrador y sin poder modificar el servidor.
- Quien juega puede ver la IP de la VPS, como en cualquier sala de HaxBall.
- Mantén el servidor al día: `sudo apt update && sudo apt upgrade`.

---

El Fútbol 3D es de código cerrado: este repositorio contiene el instalador y la documentación, no el código fuente. Los problemas se pueden comunicar en [Issues](../../issues), sin incluir el token ni las claves. Proyecto no oficial, sin relación con HaxBall ni con su autor. Las licencias de terceros van en `LICENSES.txt`, dentro de la descarga.
