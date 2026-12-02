#!/usr/bin/env bash
set -Eeuo pipefail

SELF="$(readlink -f -- "${BASH_SOURCE[0]}")"
ROOT="$(cd -- "$(dirname -- "$SELF")" && pwd)"
THEMES="$ROOT/themes"
GRUB_DEFAULT="/etc/default/grub"
THEME_ROOT="/boot/grub/themes"
DEST="$THEME_ROOT/aurora"
OLD_THEME="$THEME_ROOT/aurora.previous"
POOL="$THEME_ROOT/aurora-pool"
POOL_OLD="$THEME_ROOT/aurora-pool.previous"
RANDOM_CFG="/etc/grub.d/39_aurora_random"
RANDOM_HELPER="/usr/local/sbin/aurora-random-theme"
RANDOM_UNIT="/etc/systemd/system/aurora-random-theme.service"
GRUBENV="/boot/grub/grubenv"
BACKUP_DIR="/var/backups/aurora-boot-themes"

if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'
  C_CYAN=$'\033[36m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'
else
  C_RESET=""; C_BOLD=""; C_CYAN=""; C_GREEN=""; C_YELLOW=""; C_RED=""
fi

info() { printf '%s\n' "${C_CYAN}::${C_RESET} $*"; }
ok()   { printf '%s\n' "${C_GREEN}OK${C_RESET} $*"; }
warn() { printf '%s\n' "${C_YELLOW}!${C_RESET} $*" >&2; }
die()  { printf '%s\n' "${C_RED}x${C_RESET} $*" >&2; exit 1; }

STAGE=""
POOL_STAGE=""
TRASH=""
CFG_BACKUP=""
GRUBENV_BACKUP=""
CONFIG_TMP=""
DEST_INSTALLED=0
RANDOM_INSTALLED=0
RANDOM_REMOVED=0
RANDOM_BACKUP=""
POOL_OLD_MOVED=0
ROLLBACK_NEEDED=0

cleanup() {
  local code=$?
  set +e
  if (( ROLLBACK_NEEDED )); then
    if [[ -n "$STAGE" && -d "$STAGE" ]]; then
      rm -rf -- "$STAGE"
    fi
    if (( DEST_INSTALLED )) && [[ -d "$DEST" ]]; then
      rm -rf -- "$DEST"
    fi
    if [[ -n "$TRASH" && -d "$TRASH" ]]; then
      if [[ -d "$DEST" ]]; then
        rm -rf -- "$DEST"
      fi
      mv -- "$TRASH" "$DEST"
    fi
    if [[ -n "$OLD_THEME" && -d "$OLD_THEME" && ! -d "$DEST" ]]; then
      mv -- "$OLD_THEME" "$DEST"
    fi
    if [[ -n "$CONFIG_TMP" && -f "$CONFIG_TMP" ]]; then
      rm -f -- "$CONFIG_TMP"
    fi
    if [[ -n "$CFG_BACKUP" && -f "$CFG_BACKUP" ]]; then
      cp -a -- "$CFG_BACKUP" "$GRUB_DEFAULT"
    fi
    if (( RANDOM_INSTALLED )); then
      systemctl disable --now aurora-random-theme.service >/dev/null 2>&1 || true
      rm -f -- "$RANDOM_CFG" "$RANDOM_HELPER" "$RANDOM_UNIT"
      systemctl daemon-reload >/dev/null 2>&1 || true
      if [[ -d "$POOL" ]]; then
        rm -rf -- "$POOL"
      fi
      if [[ -n "$GRUBENV_BACKUP" && -f "$GRUBENV_BACKUP" && -f "$GRUBENV" ]]; then
        cp -a -- "$GRUBENV_BACKUP" "$GRUBENV"
      fi
    fi
    if (( POOL_OLD_MOVED )) && [[ -d "$POOL_OLD" ]]; then
      if [[ -d "$POOL" ]]; then
        rm -rf -- "$POOL"
      fi
      mv -- "$POOL_OLD" "$POOL"
    fi
    if [[ -n "$RANDOM_BACKUP" && -d "$RANDOM_BACKUP" ]]; then
      if [[ -d "$RANDOM_BACKUP/pool" ]]; then
        if [[ -d "$POOL" ]]; then
          rm -rf -- "$POOL"
        fi
        mv -- "$RANDOM_BACKUP/pool" "$POOL"
      fi
      if [[ -f "$RANDOM_BACKUP/aurora-random-theme.service" ]]; then
        cp -a -- "$RANDOM_BACKUP/aurora-random-theme.service" "$RANDOM_UNIT"
      fi
      if [[ -f "$RANDOM_BACKUP/39_aurora_random" ]]; then
        cp -a -- "$RANDOM_BACKUP/39_aurora_random" "$RANDOM_CFG"
      fi
      if [[ -f "$RANDOM_BACKUP/aurora-random-theme" ]]; then
        cp -a -- "$RANDOM_BACKUP/aurora-random-theme" "$RANDOM_HELPER"
      fi
      if [[ -f "$RANDOM_BACKUP/grubenv" && -f "$GRUBENV" ]]; then
        cp -a -- "$RANDOM_BACKUP/grubenv" "$GRUBENV"
      fi
      systemctl daemon-reload >/dev/null 2>&1 || true
      if [[ -f "$RANDOM_UNIT" ]]; then
        systemctl enable aurora-random-theme.service >/dev/null 2>&1 || true
      fi
      rm -rf -- "$RANDOM_BACKUP"
      RANDOM_BACKUP=""
    fi
    if [[ -n "$POOL_STAGE" && -d "$POOL_STAGE" ]]; then
      rm -rf -- "$POOL_STAGE"
    fi
    if [[ -n "${UPDATE_GRUB[*]:-}" ]]; then
      "${UPDATE_GRUB[@]}" >/dev/null 2>&1
    fi
    printf '%s\n' "${C_RED}x${C_RESET} Installation was cancelled. Previous files were restored." >&2
  fi
  if [[ -n "$STAGE" && -d "$STAGE" ]]; then
    rm -rf -- "$STAGE"
  fi
  if [[ -n "$POOL_STAGE" && -d "$POOL_STAGE" ]]; then
    rm -rf -- "$POOL_STAGE"
  fi
  if [[ -n "$RANDOM_BACKUP" && -d "$RANDOM_BACKUP" ]]; then
    rm -rf -- "$RANDOM_BACKUP"
  fi
  exit "$code"
}

trap cleanup EXIT

usage() {
  cat <<EOF
${C_BOLD}AURORA boot themes - GRUB installer${C_RESET}

  sudo ./install-grub.sh                 choose a design interactively
  sudo ./install-grub.sh random          a different design at every boot
  sudo ./install-grub.sh aurora-lakeside install one design
  sudo ./install-grub.sh --list          list designs
  sudo ./install-grub.sh --uninstall     remove Aurora from GRUB

The installer validates every file before touching the system. It backs up
/etc/default/grub, keeps the previous Aurora theme, and restores everything
if update-grub fails. It never formats disks, never deletes unrelated files
and never edits other boot entries.

Random mode installs every design and adds a small systemd unit that picks a
new design for each boot, with no animation inside the GRUB menu itself.
EOF
}

need_root() {
  if (( EUID != 0 )); then
    command -v sudo >/dev/null 2>&1 || die "Root is required and sudo is not installed."
    info "Root is required. Re-running with sudo..."
    exec sudo -- "$SELF" "$@"
  fi
}

need_grub() {
  if command -v update-grub >/dev/null 2>&1; then
    UPDATE_GRUB=(update-grub)
  elif command -v grub-mkconfig >/dev/null 2>&1; then
    UPDATE_GRUB=(grub-mkconfig -o /boot/grub/grub.cfg)
  else
    die "Neither update-grub nor grub-mkconfig was found. Is GRUB installed?"
  fi
  [[ -d "$THEME_ROOT" ]] || install -d -m755 -- "$THEME_ROOT" || die "Cannot create $THEME_ROOT"
  [[ -f "$GRUB_DEFAULT" ]] || die "$GRUB_DEFAULT not found. This is not a GRUB system."
}

design_name() {
  local dir="$1"
  sed -n 's/^  text = "\([^"]*\)  \/  BOOT MENU"$/\1/p' "$dir/theme-grub.txt" | head -n 1
}

list_designs() {
  local dir slug name
  for dir in "$THEMES"/aurora-*; do
    [[ -d "$dir" ]] || continue
    slug="$(basename -- "$dir")"
    name="$(design_name "$dir")"
    printf '  %-24s %s\n' "$slug" "${name:-$slug}"
  done
}

font_has_name() {
  local name="$1"
  shift
  python3 - "$name" "$@" <<'PY'
import struct
import sys

name = sys.argv[1].encode("latin-1")
for path in sys.argv[2:]:
    with open(path, "rb") as handle:
        data = handle.read()
    start = data.find(b"PFF2")
    if start < 0:
        continue
    offset = start + 4
    while offset + 8 <= len(data):
        tag = data[offset:offset + 4]
        if not tag.isalpha():
            break
        size = struct.unpack(">I", data[offset + 4:offset + 8])[0]
        body = data[offset + 8:offset + 8 + size]
        if tag == b"NAME":
            if body.split(b"\0")[0] == name:
                sys.exit(0)
            break
        offset += 8 + size
sys.exit(1)
PY
}

validate_theme_dir() {
  local dir="$1" theme="$1/theme.txt" size suffix bg open close font
  [[ -f "$theme" ]] || die "theme.txt missing in $dir"
  [[ -f "$dir/background.png" ]] || die "background.png missing in $dir"
  [[ -d "$dir/icons" ]] || die "icons folder missing in $dir"
  compgen -G "$dir/icons/*.png" >/dev/null || die "No icons found in $dir/icons"

  for size in bold-22 bold-44 regular-16 mono-18; do
    [[ -s "$dir/aurora-$size.pf2" ]] || die "Font aurora-$size.pf2 missing in $dir"
  done
  for font in "$dir"/*.pf2; do
    head -c 12 "$font" | grep -q 'PFF2' || die "Not a valid PF2 font: $font"
  done

  for suffix in n s e w nw ne sw se c; do
    [[ -f "$dir/select_$suffix.png" ]] || die "select_$suffix.png missing in $dir"
    [[ -f "$dir/terminal_box_$suffix.png" ]] || die "terminal_box_$suffix.png missing in $dir"
  done
  for suffix in nw ne sw se; do
    [[ -f "$dir/item_$suffix.png" ]] || die "item_$suffix.png missing in $dir"
  done

  if grep -Eq '[0-9]+\.[0-9]+%' "$theme"; then
    die "Fractional percentages in $theme cannot be parsed by GRUB. Use whole numbers."
  fi

  local font_name
  local -a theme_files=("$theme")
  [[ -f "$dir/theme-grub.txt" ]] && theme_files+=("$dir/theme-grub.txt")
  while IFS= read -r font_name; do
    [[ -z "$font_name" ]] && continue
    font_has_name "$font_name" "$dir"/*.pf2 || die "Font not found: $font_name"
  done < <(sed -n 's/.*\(item_font\|terminal-font\|font\)[[:space:]]*[:=][[:space:]]*"\([^"]*\)".*/\2/p' "${theme_files[@]}")

  bg="$(sed -n 's/^desktop-image:[[:space:]]*"\([^"]*\)".*/\1/p' "$theme" | head -n 1)"
  [[ -n "$bg" && -f "$dir/$bg" ]] || die "desktop-image file missing in $dir"

  open="$(tr -cd '{' <"$theme" | wc -c)"
  close="$(tr -cd '}' <"$theme" | wc -c)"
  [[ "$open" == "$close" ]] || die "Unbalanced braces in $theme"
}

grub_value() {
  local key="$1" file="$2"
  grep -E "^[[:space:]]*${key}=" "$file" 2>/dev/null | tail -n 1 \
    | cut -d= -f2- | tr -d "\"'[:space:]" || true
}

set_grub_key() {
  local key="$1" value="$2" file="$3"
  if grep -qE "^[[:space:]]*#?[[:space:]]*${key}=" "$file"; then
    sed -i -E "s|^[[:space:]]*#?[[:space:]]*${key}=.*|${key}=${value}|" "$file"
  else
    printf '\n%s=%s\n' "$key" "$value" >>"$file"
  fi
}

check_console_terminal() {
  local key value
  for key in GRUB_TERMINAL GRUB_TERMINAL_OUTPUT; do
    value="$(grub_value "$key" "$GRUB_DEFAULT")"
    if [[ "$value" == *console* || "$value" == *serial* ]]; then
      die "GRUB is set to a text console ($key=$value), so a graphical theme cannot load.
Remove that line from $GRUB_DEFAULT, run sudo update-grub, then run this installer again.
Nothing was changed."
    fi
  done
}

check_space() {
  local available
  available="$(df -Pk "$THEME_ROOT" | awk 'NR==2 {print $4}')"
  if [[ -n "$available" ]] && (( available < 20480 )); then
    die "Not enough free space on the boot filesystem (need about 20 MB)."
  fi
}

check_space_random() {
  local available needed
  available="$(df -Pk "$THEME_ROOT" | awk 'NR==2 {print $4}')"
  needed="$(( $(du -sk "$THEMES" | awk '{print $1}') + 30720 ))"
  if [[ -n "$available" ]] && (( available < needed )); then
    die "Not enough free space on the boot filesystem (need about $(( (needed + 1023) / 1024 )) MB)."
  fi
}

need_random_tools() {
  local tool
  for tool in grub-editenv grub-mkrelpath systemctl shuf; do
    command -v "$tool" >/dev/null 2>&1 || die "$tool is required for random mode but was not found."
  done
  [[ -f "$GRUBENV" ]] || die "$GRUBENV not found. Random mode needs the GRUB environment block."
}

stage_design() {
  local src="$1" stage="$2"
  mkdir -p -- "$stage"
  cp -a -- "$src/background.png" "$src/icons" "$stage/"
  cp -a -- "$src"/item_*.png "$stage/"
  cp -a -- "$src"/select_*.png "$stage/"
  cp -a -- "$src"/terminal_box_*.png "$stage/"
  cp -a -- "$src"/*.pf2 "$stage/"
  cp -a -- "$src/theme-grub.txt" "$stage/theme.txt"
  printf '%s\n' "aurora-boot-themes" >"$stage/.aurora-marker"
  validate_theme_dir "$stage"
}

install_base_theme() {
  local src="$1"
  if [[ -L "$DEST" ]]; then
    die "Refusing to work on a symlink: $DEST"
  fi
  if [[ -d "$DEST" ]]; then
    if [[ -f "$DEST/.aurora-marker" ]] || grep -q 'AURORA' "$DEST/theme.txt" 2>/dev/null; then
      :
    else
      die "Refusing to replace a theme that was not installed by Aurora: $DEST
Move it away first. Nothing was changed."
    fi
  fi

  STAGE="$(mktemp -d "$THEME_ROOT/.aurora-stage.XXXXXX")"
  stage_design "$src" "$STAGE"

  if [[ -d "$DEST" ]]; then
    if [[ -L "$OLD_THEME" ]]; then
      die "Refusing to work on a symlink: $OLD_THEME"
    fi
    if [[ -e "$OLD_THEME" ]]; then
      rm -rf -- "$OLD_THEME"
    fi
    mv -- "$DEST" "$OLD_THEME"
  fi
  mv -- "$STAGE" "$DEST"
  STAGE=""
  DEST_INSTALLED=1
}

random_backup_init() {
  if [[ -z "$RANDOM_BACKUP" ]]; then
    RANDOM_BACKUP="$(mktemp -d "$THEME_ROOT/.aurora-random.XXXXXX")"
    chmod 700 -- "$RANDOM_BACKUP"
  fi
}

discard_random_backup() {
  if [[ -n "$RANDOM_BACKUP" && -d "$RANDOM_BACKUP" ]]; then
    rm -rf -- "$RANDOM_BACKUP"
  fi
  RANDOM_BACKUP=""
}

deactivate_random_mode() {
  local changed=0
  if [[ -f "$RANDOM_UNIT" ]]; then
    random_backup_init
    systemctl disable --now aurora-random-theme.service >/dev/null 2>&1 || true
    cp -a -- "$RANDOM_UNIT" "$RANDOM_BACKUP/"
    rm -f -- "$RANDOM_UNIT"
    changed=1
  fi
  if [[ -f "$RANDOM_CFG" ]]; then
    random_backup_init
    cp -a -- "$RANDOM_CFG" "$RANDOM_BACKUP/"
    rm -f -- "$RANDOM_CFG"
    changed=1
  fi
  if [[ -f "$RANDOM_HELPER" ]]; then
    random_backup_init
    cp -a -- "$RANDOM_HELPER" "$RANDOM_BACKUP/"
    rm -f -- "$RANDOM_HELPER"
    changed=1
  fi
  if [[ -d "$POOL" ]]; then
    random_backup_init
    mv -- "$POOL" "$RANDOM_BACKUP/pool"
    changed=1
  fi
  if [[ -f "$GRUBENV" ]] && grub-editenv "$GRUBENV" list 2>/dev/null | grep -q '^aurora_'; then
    random_backup_init
    cp -a -- "$GRUBENV" "$RANDOM_BACKUP/grubenv"
    grub-editenv "$GRUBENV" unset aurora_theme aurora_random >/dev/null 2>&1 || true
    changed=1
  fi
  if (( changed )); then
    systemctl daemon-reload >/dev/null 2>&1 || true
    RANDOM_REMOVED=1
    info "Random rotation was turned off."
  fi
}

backup_config() {
  local stamp
  stamp="$(date +%Y%m%d-%H%M%S)-$$"
  install -d -m700 -- "$BACKUP_DIR"
  CFG_BACKUP="$BACKUP_DIR/grub-default.$stamp"
  cp -a -- "$GRUB_DEFAULT" "$CFG_BACKUP"
}

write_grub_config() {
  local mode="$1" tmp timeout current_theme
  tmp="$(mktemp "$(dirname -- "$GRUB_DEFAULT")/.grub.aurora.XXXXXX")"
  CONFIG_TMP="$tmp"
  cp -a -- "$GRUB_DEFAULT" "$tmp"

  if [[ "$mode" == install ]]; then
    set_grub_key GRUB_THEME "\"$DEST/theme.txt\"" "$tmp"
    set_grub_key GRUB_TIMEOUT_STYLE menu "$tmp"
    timeout="$(grub_value GRUB_TIMEOUT "$tmp")"
    if [[ -z "$timeout" || "$timeout" == "0" ]]; then
      set_grub_key GRUB_TIMEOUT 10 "$tmp"
      info "Set GRUB_TIMEOUT=10 so the themed menu is visible."
    fi
    if [[ -z "$(grub_value GRUB_GFXMODE "$tmp")" ]]; then
      set_grub_key GRUB_GFXMODE "1920x1080,auto" "$tmp"
      info "Set GRUB_GFXMODE=1920x1080,auto."
    fi
  else
    current_theme="$(grub_value GRUB_THEME "$tmp")"
    if [[ "$current_theme" == "$DEST/theme.txt" ]]; then
      sed -i -E '/^[[:space:]]*GRUB_THEME=/d' "$tmp"
    elif [[ -n "$current_theme" ]]; then
      warn "GRUB_THEME points to $current_theme; it was left unchanged."
    fi
  fi

  chmod --reference="$GRUB_DEFAULT" "$tmp"
  chown --reference="$GRUB_DEFAULT" "$tmp"
  mv -f -- "$tmp" "$GRUB_DEFAULT"
  CONFIG_TMP=""
}

run_update_grub() {
  info "Running ${UPDATE_GRUB[*]}..."
  "${UPDATE_GRUB[@]}"
  if command -v grub-script-check >/dev/null 2>&1 && [[ -f /boot/grub/grub.cfg ]]; then
    grub-script-check /boot/grub/grub.cfg >/dev/null
  fi
}

install_design() {
  local slug="$1" src
  [[ "$slug" =~ ^[a-z0-9-]+$ ]] || die "Invalid design name: $slug"
  src="$THEMES/$slug"
  [[ -d "$src" ]] || die "Design not found: $slug. Run --list to see available designs."
  [[ -f "$src/theme-grub.txt" ]] || die "theme-grub.txt missing in $src"

  need_grub
  check_console_terminal
  validate_theme_dir "$src"
  check_space

  info "Preparing $slug..."
  backup_config
  info "Backup of /etc/default/grub: $CFG_BACKUP"

  ROLLBACK_NEEDED=1
  install_base_theme "$src"
  deactivate_random_mode
  write_grub_config install
  run_update_grub

  ROLLBACK_NEEDED=0
  discard_random_backup
  ok "Aurora ($slug) is now the GRUB theme."
  printf '   Reboot to see it.\n'
  printf '   Config backup: %s\n' "$CFG_BACKUP"
  if [[ -d "$OLD_THEME" ]]; then
    printf '   Previous Aurora theme kept at: %s\n' "$OLD_THEME"
  fi
}

install_random() {
  local src slug base count=0
  need_grub
  need_random_tools
  check_console_terminal
  check_space_random

  for src in "$THEMES"/aurora-*; do
    [[ -d "$src" ]] || continue
    [[ -f "$src/theme-grub.txt" ]] || die "theme-grub.txt missing in $src"
  done

  info "Validating every design..."
  POOL_STAGE="$(mktemp -d "$THEME_ROOT/.aurora-pool.XXXXXX")"
  for src in "$THEMES"/aurora-*; do
    [[ -d "$src" ]] || continue
    slug="$(basename -- "$src")"
    stage_design "$src" "$POOL_STAGE/$slug"
    count=$((count + 1))
  done
  (( count > 0 )) || die "No designs found in $THEMES"

  base="$(find "$POOL_STAGE" -mindepth 1 -maxdepth 1 -type d | sort | shuf -n 1)"
  [[ -n "$base" ]] || die "Could not prepare the design pool."
  base="$THEMES/$(basename -- "$base")"
  [[ -d "$base" ]] || die "Could not prepare the base design."
  info "Installing $count designs for random rotation..."

  backup_config
  info "Backup of /etc/default/grub: $CFG_BACKUP"
  GRUBENV_BACKUP="$BACKUP_DIR/grubenv.$(date +%Y%m%d-%H%M%S)-$$"
  cp -a -- "$GRUBENV" "$GRUBENV_BACKUP"

  ROLLBACK_NEEDED=1
  install_base_theme "$base"

  if [[ -d "$POOL" ]]; then
    rm -rf -- "$POOL_OLD"
    mv -- "$POOL" "$POOL_OLD"
    POOL_OLD_MOVED=1
  fi
  mv -- "$POOL_STAGE" "$POOL"
  POOL_STAGE=""
  RANDOM_INSTALLED=1

  cat >"$RANDOM_CFG" <<'EOF'
#!/bin/sh
cat <<'GRUB'
if [ "$aurora_random" = 1 ]; then
  if [ -n "$aurora_theme" ]; then
    set theme=($root)$aurora_theme
    export theme
  fi
fi
GRUB
EOF
  chmod 755 -- "$RANDOM_CFG"

  cat >"$RANDOM_HELPER" <<'EOF'
#!/bin/bash
set -euo pipefail
pool="${AURORA_POOL:-/boot/grub/themes/aurora-pool}"
block="${AURORA_GRUBENV:-/boot/grub/grubenv}"
[[ -d "$pool" ]] || exit 0
current=""
if [[ -f "$block" ]]; then
  current="$(grub-editenv "$block" list 2>/dev/null | sed -n 's/^aurora_theme=//p' || true)"
fi
current="${current%/theme.txt}"
current="${current##*/}"
slugs="$(find "$pool" -mindepth 1 -maxdepth 1 -type d -name 'aurora-*' -printf '%f\n' | sort)"
[[ -n "$slugs" ]] || exit 0
choices="$(printf '%s\n' "$slugs" | grep -v -F -x -- "$current" || true)"
[[ -n "$choices" ]] || choices="$slugs"
slug="$(printf '%s\n' "$choices" | shuf -n 1)"
[[ -n "$slug" ]] || exit 0
theme="$pool/$slug/theme.txt"
[[ -f "$theme" ]] || exit 0
path="$(grub-mkrelpath "$theme")"
grub-editenv "$block" set aurora_theme="$path" aurora_random=1 || exit 0
EOF
  chmod 755 -- "$RANDOM_HELPER"

  cat >"$RANDOM_UNIT" <<'EOF'
[Unit]
Description=Pick a random Aurora boot theme for the next boot
After=local-fs.target
RequiresMountsFor=/boot/grub

[Service]
Type=oneshot
ExecStart=-/usr/local/sbin/aurora-random-theme

[Install]
WantedBy=multi-user.target
EOF
  chmod 644 -- "$RANDOM_UNIT"

  systemctl daemon-reload
  systemctl enable --now aurora-random-theme.service
  write_grub_config install
  run_update_grub

  ROLLBACK_NEEDED=0
  rm -rf -- "$POOL_OLD"
  POOL_OLD_MOVED=0
  ok "Aurora random mode is active with $count designs."
  printf '   A new design is picked for every boot.\n'
  printf '   Config backup: %s\n' "$CFG_BACKUP"
}

uninstall_theme() {
  need_grub

  if [[ -L "$DEST" ]]; then
    die "Refusing to work on a symlink: $DEST"
  fi
  if [[ ! -d "$DEST" ]]; then
    warn "Aurora is not installed at $DEST."
    ROLLBACK_NEEDED=1
    deactivate_random_mode
    if (( RANDOM_REMOVED )); then
      run_update_grub
    fi
    ROLLBACK_NEEDED=0
    discard_random_backup
    return 0
  fi
  if [[ ! -f "$DEST/.aurora-marker" ]] && ! grep -q 'AURORA' "$DEST/theme.txt" 2>/dev/null; then
    die "Refusing to remove a theme that was not installed by Aurora: $DEST"
  fi

  backup_config
  info "Backup of /etc/default/grub: $CFG_BACKUP"

  ROLLBACK_NEEDED=1
  deactivate_random_mode
  TRASH="$THEME_ROOT/.aurora-remove.$$"
  mv -- "$DEST" "$TRASH"

  write_grub_config uninstall
  run_update_grub

  ROLLBACK_NEEDED=0
  discard_random_backup
  rm -rf -- "$TRASH"
  TRASH=""
  if [[ -d "$OLD_THEME" ]]; then
    if [[ -f "$OLD_THEME/.aurora-marker" ]] || grep -q 'AURORA' "$OLD_THEME/theme.txt" 2>/dev/null; then
      rm -rf -- "$OLD_THEME"
    fi
  fi
  ok "Aurora was removed from GRUB. Timeout and resolution settings were kept."
}

interactive_install() {
  local -a slugs=()
  local dir i choice slug
  for dir in "$THEMES"/aurora-*; do
    [[ -d "$dir" ]] || continue
    slugs+=("$(basename -- "$dir")")
  done
  if (( ${#slugs[@]} == 0 )); then
    die "No designs found in $THEMES"
  fi

  printf '%s\n' "${C_BOLD}AURORA boot themes${C_RESET} - choose a design"
  printf '  %2d) %-24s %s\n' 0 "random" "a different design at every boot"
  for i in "${!slugs[@]}"; do
    printf '  %2d) %-24s %s\n' "$((i + 1))" "${slugs[$i]}" "$(design_name "$THEMES/${slugs[$i]}")"
  done
  read -r -p "Design number (empty cancels): " choice || exit 1
  [[ -n "$choice" ]] || die "Cancelled. Nothing was changed."
  [[ "$choice" =~ ^[0-9]+$ ]] || die "Invalid choice: $choice"
  (( choice >= 0 && choice <= ${#slugs[@]} )) || die "Invalid choice: $choice"
  if (( choice == 0 )); then
    install_random
    return 0
  fi
  slug="${slugs[$((choice - 1))]}"
  install_design "$slug"
}

main() {
  case "${1:-}" in
    --help|-h|help)
      usage
      ;;
    --list|-l|list)
      list_designs
      ;;
    --uninstall|-u|uninstall)
      shift
      need_root --uninstall
      uninstall_theme
      ;;
    random|--random)
      need_root random
      install_random
      ;;
    "")
      need_root
      interactive_install
      ;;
    *)
      need_root "$1"
      install_design "$1"
      ;;
  esac
}

main "$@"
