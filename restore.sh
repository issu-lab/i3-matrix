#!/usr/bin/env bash
set -Eeuo pipefail

backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/i3-theme-backups"
backup_dir=${1:-$(find "$backup_root" -mindepth 1 -maxdepth 1 -type d -name '????????-??????' -print 2>/dev/null | sort | tail -1)}

if [[ -z "${backup_dir:-}" || ! -d "$backup_dir" ]]; then
  printf 'Nessun backup disponibile in %s\n' "$backup_root" >&2
  exit 1
fi

printf 'Ripristino dei file presenti nel backup: %s\n' "$backup_dir"
cp -a -- "$backup_dir/." "$HOME/"
printf 'Ripristino completato. I nuovi file senza precedente vengono lasciati intatti.\n'
