#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
PROFILE=""

for arg in "$@"; do
    case "$arg" in
        desktop|laptop) PROFILE="$arg" ;;
        --dry-run|-n) DRY_RUN=1 ;;
        --help|-h)
            cat <<'EOF'
Usage: ./install.sh [desktop|laptop] [--dry-run]

Profiles:
  desktop   Dual-monitor setup (DP-1 + HDMI-A-1, local 1-3 workspaces per monitor)
  laptop    Single-monitor setup (auto-detected display, native workspaces, touchpad & Fn keys)

If no profile is given, the script auto-detects based on the number of connected monitors.
Use --dry-run to preview actions without changing any files.
EOF
            exit 0
            ;;
        *)
            echo "Unknown argument: $arg (use --help)" >&2
            exit 1
            ;;
    esac
done

detect_profile() {
    local count=0
    if command -v swaymsg >/dev/null 2>&1 && [[ -n "${SWAYSOCK:-}" ]]; then
        count="$(swaymsg -rt get_outputs 2>/dev/null | grep -c '"active": true' || true)"
    elif [[ -d /sys/class/drm ]]; then
        count="$(grep -l '^connected$' /sys/class/drm/card*-*/status 2>/dev/null | wc -l | tr -d ' ')"
    fi
    if [[ "$count" -ge 2 ]]; then
        echo "desktop"
    else
        echo "laptop"
    fi
}

if [[ -z "$PROFILE" ]]; then
    PROFILE="$(detect_profile)"
    echo "Auto-detected profile: $PROFILE"
fi

link_item() {
    local src="$1"
    local dst="$2"
    if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        echo "OK   $dst"
        return
    fi
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "DRY  link $dst -> $src"
        return
    fi
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" || -L "$dst" ]]; then
        local rel="${dst#"$HOME"/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        mv "$dst" "$BACKUP_DIR/$rel"
        echo "BACK $dst -> $BACKUP_DIR/$rel"
    fi
    ln -s "$src" "$dst"
    echo "LINK $dst -> $src"
}

apply_tree() {
    local root="$1"
    [[ -d "$root" ]] || return 0
    while IFS= read -r -d '' file; do
        local rel="${file#"$root"/}"
        link_item "$file" "$HOME/$rel"
    done < <(find "$root" -type f -print0 | sort -z)
}

echo "=== Applying zeke's dotfiles (profile: $PROFILE) ==="
apply_tree "$REPO_DIR/common"
apply_tree "$REPO_DIR/profiles/$PROFILE"

# Wallpapers
WALLPAPER_DST="$HOME/Pictures/Wallpapers/zeke"
if [[ -d "$REPO_DIR/wallpapers" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "DRY  link $WALLPAPER_DST -> $REPO_DIR/wallpapers"
    else
        mkdir -p "$(dirname "$WALLPAPER_DST")"
        if [[ -e "$WALLPAPER_DST" && ! -L "$WALLPAPER_DST" ]]; then
            mkdir -p "$BACKUP_DIR/Pictures/Wallpapers"
            mv "$WALLPAPER_DST" "$BACKUP_DIR/Pictures/Wallpapers/zeke"
        fi
        ln -sfn "$REPO_DIR/wallpapers" "$WALLPAPER_DST"
        echo "LINK $WALLPAPER_DST -> $REPO_DIR/wallpapers"
    fi
fi

# Ensure scripts are executable
if [[ "$DRY_RUN" -eq 0 && -d "$REPO_DIR/profiles/$PROFILE/.config/sway" ]]; then
    for s in local-workspace workspace-colors; do
        [[ -f "$REPO_DIR/profiles/$PROFILE/.config/sway/$s" ]] && chmod +x "$REPO_DIR/profiles/$PROFILE/.config/sway/$s"
    done
fi

# Reload active session if running
if [[ "$DRY_RUN" -eq 0 ]]; then
    if command -v swaymsg >/dev/null 2>&1 && [[ -n "${SWAYSOCK:-}" ]]; then
        swaymsg reload >/dev/null 2>&1 || true
    fi
    if command -v noctalia >/dev/null 2>&1; then
        noctalia msg config-reload >/dev/null 2>&1 || true
    fi
    echo ""
    echo "Done! Profile '$PROFILE' applied."
    [[ -d "$BACKUP_DIR" ]] && echo "Backups saved in: $BACKUP_DIR"
else
    echo ""
    echo "Dry run complete — no files were modified."
fi
