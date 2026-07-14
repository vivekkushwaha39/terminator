#!/usr/bin/env bash
#
# uninstall-dev.sh - Remove the "terminator-dev" parallel install created by
# install-dev.sh. Does NOT touch your stock Terminator or the fork's config dir
# (~/.config/terminator-dev); pass --purge to remove that too.
#
# Usage:
#   sudo ./dev/uninstall-dev.sh            # system-wide removal
#        ./dev/uninstall-dev.sh --user     # per-user removal
#        [sudo] ./dev/uninstall-dev.sh [--user] --purge   # also delete config
#
set -euo pipefail

APP_ID="terminator-dev"

USER_INSTALL=0
PURGE=0
for a in "$@"; do
    case "$a" in
        --user) USER_INSTALL=1 ;;
        --purge) PURGE=1 ;;
        -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
        *) echo "unknown option: $a" >&2; exit 1 ;;
    esac
done

if [ "$USER_INSTALL" -eq 1 ]; then
    BIN_DIR="$HOME/.local/bin"
    DESKTOP_DIR="$HOME/.local/share/applications"
    ICON_ROOT="$HOME/.local/share/icons/hicolor"
else
    if [ "$(id -u)" -ne 0 ]; then
        echo "error: system removal needs root. Re-run with sudo, or use --user." >&2
        exit 1
    fi
    BIN_DIR="/usr/local/bin"
    DESKTOP_DIR="/usr/share/applications"
    ICON_ROOT="/usr/share/icons/hicolor"
fi

WRAPPER="$BIN_DIR/$APP_ID"

# Deregister the alternative first (system install only).
if [ "$USER_INSTALL" -eq 0 ] && command -v update-alternatives >/dev/null 2>&1; then
    update-alternatives --remove x-terminal-emulator "$WRAPPER" 2>/dev/null || true
    echo "removed alternative: $WRAPPER"
fi

rm -f "$WRAPPER" && echo "removed wrapper    : $WRAPPER" || true
rm -f "$DESKTOP_DIR/$APP_ID.desktop" && echo "removed desktop    : $DESKTOP_DIR/$APP_ID.desktop" || true
find "$ICON_ROOT" -type f -name "$APP_ID.*" -delete 2>/dev/null || true
echo "removed icons      : $ICON_ROOT/*/apps/$APP_ID.*"

command -v update-desktop-database >/dev/null 2>&1 && \
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && \
    gtk-update-icon-cache -q -t -f "$ICON_ROOT" 2>/dev/null || true

if [ "$PURGE" -eq 1 ]; then
    CFG="${XDG_CONFIG_HOME:-$HOME/.config}/$APP_ID"
    rm -rf "$CFG" && echo "purged config      : $CFG" || true
fi

echo "Done."
