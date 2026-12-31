#!/bin/bash
# Instala o actualiza la sala de Fútbol 3D. Se ejecuta en el servidor, como root, desde la carpeta descomprimida.
set -euo pipefail
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo "Ejecútalo como root: sudo bash instalar.sh"; exit 1; }
[ "$(uname -m)" = x86_64 ] || { echo "Este servidor es $(uname -m); el programa es para x86 de 64 bits."; exit 1; }
command -v systemctl >/dev/null || { echo "Hace falta un Linux con systemd (Ubuntu o Debian)."; exit 1; }

id sala >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin sala
install -d -m 755 /opt/sala
running=no; systemctl is-active --quiet sala && running=si
# Se copia al lado y se cambia de golpe: la sala abierta sigue con el programa anterior hasta que se reinicie.
install -m 755 sala-futbol3d /opt/sala/nueva && mv -f /opt/sala/nueva /opt/sala/sala-futbol3d
[ -f /opt/sala/sala.env ] || install -m 600 sala.env.ejemplo /opt/sala/sala.env
install -m 644 sala.service /etc/systemd/system/sala.service
install -m 755 sala /usr/local/bin/sala
systemctl daemon-reload

port=$(sed -n 's/^PUERTO=\([0-9]\+\).*/\1/p' /opt/sala/sala.env); port=${port:-47000}
if command -v ufw >/dev/null && ufw status | grep -q "^Status: active"; then
    ufw allow "$port/udp" >/dev/null && echo "Puerto $port UDP abierto en ufw."
fi
echo "Instalada en /opt/sala. Si tu proveedor tiene cortafuegos propio, abre ahí el puerto $port UDP."
[ $running = si ] && echo "La sala abierta sigue con la versión anterior: usa «sala abrir» para pasar a la nueva."
echo "Siguiente paso: «sala ajustes» y después «sala abrir»."
