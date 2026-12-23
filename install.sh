#!/bin/sh
# Instala o actualiza buds para el usuario actual:
#   curl -fsSL https://raw.githubusercontent.com/laopro/buds-switch/main/install.sh | sh
set -e
PORT=47800
for c in python3 bluetoothctl ip; do
  command -v "$c" >/dev/null || { echo "Falta: $c"; exit 1; }
done

dir=$(dirname "$0")
if [ ! -f "$dir/buds" ] || [ ! -f "$dir/install.sh" ]; then   # ejecutado con curl | sh
  dir=$(mktemp -d)
  trap 'rm -rf "$dir"' EXIT
  curl -fsSL https://codeload.github.com/laopro/buds-switch/tar.gz/refs/heads/main -o "$dir/src.tgz"
  tar xzf "$dir/src.tgz" -C "$dir" --strip-components=1
fi

install -Dm755 "$dir/buds" "$HOME/.local/bin/buds"
mkdir -p "$HOME/.config/systemd/user" "$HOME/.local/share/applications"
cat > "$HOME/.config/systemd/user/buds-switch.service" <<UNIT
[Unit]
Description=Pasar audífonos Bluetooth entre PCs

[Service]
ExecStart=%h/.local/bin/buds daemon
Restart=on-failure
RestartSec=3

[Install]
WantedBy=default.target
UNIT
cat > "$HOME/.local/share/applications/buds-switch.desktop" <<APP
[Desktop Entry]
Type=Application
Name=Traer audífonos aquí
Exec=$HOME/.local/bin/buds
Icon=audio-headphones
Categories=AudioVideo;Audio;
APP

# Abrir el puerto en ufw, solo para la red local y solo si falta
if grep -qs '^ENABLED=yes' /etc/ufw/ufw.conf && ! grep -qs "dport $PORT " /etc/ufw/user.rules; then
  net=$(ip -4 route show scope link | awk '$1 ~ /\// && / src / && !/docker|br-|virbr|tailscale/ {print $1; exit}')
  if [ -n "$net" ]; then
    echo "Abro el puerto $PORT en ufw para $net (pide tu contraseña):"
    sudo ufw allow from "$net" to any port $PORT proto udp || echo "No pude abrirlo; quizá funcione igual."
  fi
fi

# En labwc, atajo Super+B si esa tecla está libre
rc="${XDG_CONFIG_HOME:-$HOME/.config}/labwc/rc.xml"
if [ -f "$rc" ] && grep -q '^ *</keyboard>' "$rc" && ! grep -qiE 'key="(W|Super)-b"|/bin/buds"' "$rc"; then
  cp "$rc" "$rc.bak-buds"
  sed -i --follow-symlinks "0,/^ *<\/keyboard>/s||    <keybind key=\"W-b\"><action name=\"Execute\" command=\"$HOME/.local/bin/buds\"/></keybind>\n&|" "$rc"
  if python3 -c 'import sys, xml.dom.minidom as m; m.parse(sys.argv[1])' "$rc" 2>/dev/null; then
    pkill -HUP -x labwc || true
    echo "Atajo: Super+B trae los audífonos aquí."
  else
    cat "$rc.bak-buds" > "$rc"
  fi
fi

systemctl --user daemon-reload
systemctl --user enable buds-switch.service
systemctl --user restart buds-switch.service
sleep 1
echo "Listo."
"$HOME/.local/bin/buds" status
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "Nota: ejecútalo como ~/.local/bin/buds";; esac
