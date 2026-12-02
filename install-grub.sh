#!/usr/bin/env bash
set -Eeuo pipefail

SELF="$(readlink -f -- "${BASH_SOURCE[0]}")"
ROOT="$(cd -- "$(dirname -- "$SELF")" && pwd)"
THEMES="$ROOT/themes"
GRUB_DEFAULT="/etc/default/grub"
THEME_ROOT="/boot/grub/themes"
DEST="$THEME_ROOT/aurora"
OLD_THEME="$THEME_ROOT/aurora.previous"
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
TRASH=""
CFG_BACKUP=""
CONFIG_TMP=""
DEST_INSTALLED=0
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
    if [[ -n "${UPDATE_GRUB[*]:-}" ]]; then
      "${UPDATE_GRUB[@]}" >/dev/null 2>&1
    fi
    printf '%s\n' "${C_RED}x${C_RESET} Installation was cancelled. Previous files were restored." >&2
  fi
  if [[ -n "$STAGE" && -d "$STAGE" ]]; then
    rm -rf -- "$STAGE"
  fi
  exit "$code"
}

trap cleanup EXIT

usage() {
  cat <<EOF
${C_BOLD}AURORA boot themes - GRUB installer${C_RESET}

  sudo ./install-grub.sh                 choose a design interactively
  sudo ./install-grub.sh aurora-lakeside install one design
  sudo ./install-grub.sh --list          list designs
  sudo ./install-grub.sh --uninstall     remove Aurora from GRUB

The installer validates every file before touching the system. It backs up
/etc/default/grub, keeps the previous Aurora theme, and restores everything
if update-grub fails. It never formats disks, never deletes unrelated files
and never edits other boot entries.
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
  while IFS= read -r font_name; do
    [[ -z "$font_name" ]] && continue
    font_has_name "$font_name" "$dir"/*.pf2 || die "Font not found: $font_name"
  done < <(sed -n 's/.*\(item_font\|terminal-font\|font\)[[:space:]]*[:=][[:space:]]*"\([^"]*\)".*/\2/p' "$theme" "$dir/theme-grub.txt")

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

  info "Preparing $slug..."
  STAGE="$(mktemp -d "$THEME_ROOT/.aurora-stage.XXXXXX")"
  cp -a -- "$src/background.png" "$src/icons" "$STAGE/"
  cp -a -- "$src"/item_*.png "$STAGE/"
  cp -a -- "$src"/select_*.png "$STAGE/"
  cp -a -- "$src"/terminal_box_*.png "$STAGE/"
  cp -a -- "$src"/*.pf2 "$STAGE/"
  cp -a -- "$src/theme-grub.txt" "$STAGE/theme.txt"
  printf '%s\n' "aurora-boot-themes" >"$STAGE/.aurora-marker"
  validate_theme_dir "$STAGE"

  backup_config
  info "Backup of /etc/default/grub: $CFG_BACKUP"

  ROLLBACK_NEEDED=1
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

  write_grub_config install
  run_update_grub

  ROLLBACK_NEEDED=0
  ok "Aurora ($slug) is now the GRUB theme."
  printf '   Reboot to see it.\n'
  printf '   Config backup: %s\n' "$CFG_BACKUP"
  if [[ -d "$OLD_THEME" ]]; then
    printf '   Previous Aurora theme kept at: %s\n' "$OLD_THEME"
  fi
}

uninstall_theme() {
  need_grub

  if [[ -L "$DEST" ]]; then
    die "Refusing to work on a symlink: $DEST"
  fi
  if [[ ! -d "$DEST" ]]; then
    warn "Aurora is not installed at $DEST."
    return 0
  fi
  if [[ ! -f "$DEST/.aurora-marker" ]] && ! grep -q 'AURORA' "$DEST/theme.txt" 2>/dev/null; then
    die "Refusing to remove a theme that was not installed by Aurora: $DEST"
  fi

  backup_config
  info "Backup of /etc/default/grub: $CFG_BACKUP"

  ROLLBACK_NEEDED=1
  TRASH="$THEME_ROOT/.aurora-remove.$$"
  mv -- "$DEST" "$TRASH"

  write_grub_config uninstall
  run_update_grub

  ROLLBACK_NEEDED=0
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
  for i in "${!slugs[@]}"; do
    printf '  %2d) %-24s %s\n' "$((i + 1))" "${slugs[$i]}" "$(design_name "$THEMES/${slugs[$i]}")"
  done
  read -r -p "Design number (empty cancels): " choice || exit 1
  [[ -n "$choice" ]] || die "Cancelled. Nothing was changed."
  [[ "$choice" =~ ^[0-9]+$ ]] || die "Invalid choice: $choice"
  (( choice >= 1 && choice <= ${#slugs[@]} )) || die "Invalid choice: $choice"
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
