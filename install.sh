#!/usr/bin/env bash
set -Eeuo pipefail

if (( EUID == 0 )); then
  printf 'Eseguire questo script come utente desktop, non come root.\n' >&2
  exit 1
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
wallpaper_source="$script_dir/local/wallpapers"
timestamp=$(date '+%Y%m%d-%H%M%S')
backup_dir="${XDG_STATE_HOME:-$HOME/.local/state}/i3-theme-backups/$timestamp"

printf 'Installazione dipendenze Debian...\n'
sudo apt-get update
sudo apt-get install -y \
  i3-wm i3blocks rofi feh picom scrot ranger lxappearance \
  fonts-terminus fonts-font-awesome thunar sakura firefox-esr \
  x11-xserver-utils xdg-utils libnotify-bin pulseaudio-utils \
  curl unzip python3 vim

printf 'Installazione obbligatoria di Matrix-Icons dalla fonte ufficiale...\n'
"$script_dir/bin/install-matrix-icons"

backup_target() {
  local target=$1 relative
  if [[ -e "$target" || -L "$target" ]]; then
    relative=${target#"$HOME"/}
    mkdir -p "$backup_dir/$(dirname -- "$relative")"
    cp -a -- "$target" "$backup_dir/$relative"
  fi
}

targets=(
  "$HOME/.config/i3/config"
  "$HOME/.config/i3/i3blocks.conf"
  "$HOME/.config/rofi/config.rasi"
  "$HOME/.config/picom/picom.conf"
  "$HOME/.config/gtk-3.0/settings.ini"
  "$HOME/.config/gtk-3.0/gtk.css"
  "$HOME/.config/xfce4/terminal/terminalrc"
  "$HOME/.local/bin/i3-wallpaper"
  "$HOME/.local/bin/i3-wallpaper-next"
  "$HOME/.local/bin/i3-matrix-wallpaper"
  "$HOME/.local/bin/i3-matrix-wallpaper-next"
  "$HOME/.local/bin/i3-compositor-toggle"
  "$HOME/.local/bin/i3-theme"
  "$HOME/.local/share/i3-themes"
  "$HOME/.local/share/wallpapers/i3-lodi"
)

for target in "${targets[@]}"; do
  backup_target "$target"
done

install -d -m 0755 \
  "$HOME/.config/i3" \
  "$HOME/.config/rofi" \
  "$HOME/.config/picom" \
  "$HOME/.config/gtk-3.0" \
  "$HOME/.config/xfce4/terminal" \
  "$HOME/.local/bin" \
  "$HOME/.local/share/wallpapers/i3-matrix" \
  "$HOME/Pictures/Screenshots"

install -m 0644 "$script_dir/themes/matrix/i3/config" "$HOME/.config/i3/config"
install -m 0644 "$script_dir/themes/matrix/i3/i3blocks.conf" "$HOME/.config/i3/i3blocks.conf"
install -m 0644 "$script_dir/themes/matrix/rofi/config.rasi" "$HOME/.config/rofi/config.rasi"
install -m 0644 "$script_dir/themes/matrix/picom/picom.conf" "$HOME/.config/picom/picom.conf"
install -m 0644 "$script_dir/themes/matrix/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
install -m 0644 "$script_dir/themes/matrix/gtk-3.0/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
install -m 0644 "$script_dir/config/xfce4/terminal/terminalrc" "$HOME/.config/xfce4/terminal/terminalrc"
install -m 0755 "$script_dir/bin/"* "$HOME/.local/bin/"

# Rimuove soltanto i componenti attivi del vecchio profilo i3. La copia
# precedente è già stata conservata nella directory di backup indicata sopra.
rm -f \
  "$HOME/.local/bin/i3-wallpaper" \
  "$HOME/.local/bin/i3-wallpaper-next" \
  "$HOME/.local/bin/i3-theme"
rm -rf \
  "$HOME/.local/share/i3-themes" \
  "$HOME/.local/share/wallpapers/i3-lodi" \
  "${XDG_STATE_HOME:-$HOME/.local/state}/i3-theme"

if [[ -f "$wallpaper_source/11993.jpg" && \
      -f "$wallpaper_source/15284.jpg" && \
      -f "$wallpaper_source/3200.jpg" ]]; then
  install -m 0644 "$wallpaper_source/11993.jpg" \
    "$HOME/.local/share/wallpapers/i3-matrix/01-matrix-wave.jpg"
  install -m 0644 "$wallpaper_source/15284.jpg" \
    "$HOME/.local/share/wallpapers/i3-matrix/02-matrix-pixels.jpg"
  install -m 0644 "$wallpaper_source/3200.jpg" \
    "$HOME/.local/share/wallpapers/i3-matrix/03-matrix-glass.jpg"

  if [[ ! -L "$HOME/.local/share/wallpapers/i3-matrix/current" ]]; then
    ln -s "$HOME/.local/share/wallpapers/i3-matrix/01-matrix-wave.jpg" \
      "$HOME/.local/share/wallpapers/i3-matrix/current"
  fi
else
  printf 'Wallpaper locali non presenti: verrà usato lo sfondo nero.\n'
fi

if [[ -n "${DISPLAY:-}" ]] && command -v i3-msg >/dev/null && i3-msg -t get_version >/dev/null 2>&1; then
  pkill -x picom 2>/dev/null || true
  i3-msg restart >/dev/null
  "$HOME/.local/bin/i3-matrix-wallpaper"
fi

printf '\nTema i3 Matrix installato come unico profilo.\n'
if [[ -d "$backup_dir" ]]; then
  printf 'Backup precedente: %s\n' "$backup_dir"
else
  printf 'Nessun file precedente da salvare.\n'
fi
printf 'Disconnettersi e rientrare in Guacamole se i3 non era già attivo.\n'
