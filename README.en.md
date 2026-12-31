# 3D Football host

[Español](README.md) · **English** · [Português (Brasil)](README.pt-BR.md)

Keeps a **3D Football** room for [PdP HaxApp](https://github.com/Luis8a3010/PdP-HaxApp) open around the clock on a Linux server, with no need to leave a PC running.

- A single file of about 8 MB, with no dependencies.
- The server only runs the match; each player renders it on their own PC, with the standard engine or with Unreal.
- Players join with [PdP HaxApp 1.5.3](https://github.com/Luis8a3010/PdP-HaxApp/releases/latest). It is not possible from the HaxBall website.

The commands and messages of the program are in Spanish; this guide explains each one.

**Contents:** [Requirements](#requirements) · [1. Get the VPS](#1-get-the-vps) · [2. Open the port](#2-open-the-port) · [3. Install](#3-install) · [4. Configure the room](#4-configure-the-room) · [5. Open the room](#5-open-the-room) · [Daily use](#daily-use) · [Updating](#updating) · [Troubleshooting](#troubleshooting) · [Uninstalling](#uninstalling)

## Requirements

| | |
|---|---|
| **Server** | VPS with 1 core and 512 MB of memory. The cheapest plan is enough |
| **Processor** | 64-bit x86 (Intel or AMD). ARM plans do not work |
| **System** | Ubuntu 22.04 or 24.04, or Debian 12 |
| **Network** | Public IP and one open UDP port: 47000 |
| **Location** | As close as possible to the players: everyone's ping depends on it |

## 1. Get the VPS

When creating the server, choose **Ubuntu 24.04**, **x86** architecture and the nearest region. The provider gives you an **IP** and a `root` password (or asks for an SSH key). In the steps below, replace `IP` with yours.

## 2. Open the port

Many providers have their own firewall in the web panel, in addition to the one on the server. If yours does, add an inbound rule:

| Protocol | Port | Source |
|---|---|---|
| UDP | 47000 | Any (`0.0.0.0/0`) |

It is usually called *Firewall*, *Security Group* or *Security List*. Do not close port 22 TCP: it is the one you use to log in.

## 3. Install

On your PC, open PowerShell and log in to the server:

```powershell
ssh root@IP
```

The first time it asks whether you trust the server: type `yes`. Nothing is shown while you type the password; this is normal. If your provider gives you another user, such as `ubuntu`, use `ubuntu@IP`.

Once inside, copy and paste:

```bash
curl -fLO https://github.com/Luis8a3010/PdP-HaxApp-Host/releases/latest/download/host-futbol3d-linux-x64.tar.gz
tar xzf host-futbol3d-linux-x64.tar.gz
cd host-futbol3d
sudo bash instalar.sh
```

The installer copies the program to `/opt/sala`, creates an unprivileged user to run it, registers the service and opens the port in `ufw` if it is active.

## 4. Configure the room

```bash
sala ajustes
```

| Setting | Purpose |
|---|---|
| `NOMBRE` | Room name |
| `CLAVE` | Password to join. If empty, anyone with the link can join |
| `ADMIN` | Administrator key. Setting a long one is recommended |
| `PLAZAS` | Maximum number of people |
| `ARBITRO` | Referee: `paciente` (lenient), `normal` or `estricto` (strict) |
| `ENTRADA` | `si` to have the teams walk onto the pitch before each match, `no` to skip it |
| `PUERTO` | UDP port. If you change it, open the new one as well |

Values with spaces go in quotes. Use only letters and numbers in passwords. Leave `TOKEN` as it is: the next step fills it in. Save with **Ctrl + O**, **Enter**, and exit with **Ctrl + X**.

## 5. Open the room

```bash
sala abrir
```

1. It asks for a token. Get it at <https://www.haxball.com/headlesstoken> by solving the captcha. It expires within minutes, so use it straight away.
2. Paste it (right click in PowerShell) and press **Enter**.
3. The room link appears. Share it.

Players join from the application, in **Play → By link**. The room stays open after you close PowerShell.

### Becoming administrator

With `ADMIN` set, type `!admin` followed by your key in the room chat. Nobody else sees that message. Without `ADMIN`, the first person to join is the administrator.

The administrator assigns teams, starts matches and chooses goalkeepers from the application. «Servidor» appears as a spectator and does not take up a place.

## Daily use

| Command | What it does |
|---|---|
| `sala abrir` | Opens the room with a new token |
| `sala enlace` | Shows the link again |
| `sala cerrar` | Closes the room |
| `sala estado` | Shows whether it is open |
| `sala registro` | Shows who joins, goals and notices. Exit with **Ctrl + C** |
| `sala ajustes` | Changes the settings |

HaxBall requires a new token every time a room is opened. If the VPS restarts, run `sala abrir` again; the link changes.

## Updating

The room and the application must be compatible versions. When a new one is released, repeat [step 3](#3-install) and run `sala abrir`. Your settings are kept.

## Troubleshooting

| Problem | Solution |
|---|---|
| It asks for a captcha or closes on opening | The token has expired or was already used. Get another one |
| The host cannot be reached when joining | The UDP port is closed. Check [step 2](#2-open-the-port) |
| Still nobody can join on Oracle Cloud | Its Ubuntu images block ports internally. Run `sudo iptables -I INPUT -p udp --dport 47000 -j ACCEPT` |
| The room uses another version | Update the application or the room so that both match |
| `Exec format error` | The server is ARM. An x86 one is needed |
| High ping for everyone | The server is far away. Choose a closer region |
| Anything else | `sala registro` shows the reason |

## Uninstalling

```bash
sala cerrar
sudo rm -rf /opt/sala /usr/local/bin/sala /etc/systemd/system/sala.service
sudo userdel sala
sudo systemctl daemon-reload
```

This also deletes the settings.

## Security

- `sala.env` holds the token and the keys, and only `root` can read it. Do not share it or upload it anywhere.
- The program runs as its own user, without administrator rights and unable to modify the server.
- Players can see the IP of the VPS, as in any HaxBall room.
- Keep the server up to date: `sudo apt update && sudo apt upgrade`.

---

3D Football is closed source: this repository contains the installer and the documentation, not the source code. Problems can be reported in [Issues](../../issues), without including the token or the keys. Unofficial project, not affiliated with HaxBall or its author. Third-party licences are in `LICENSES.txt`, inside the download.
