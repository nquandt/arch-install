#!/usr/bin/env bash
# Login and lock screen from qylock (https://github.com/Darkkal44/qylock): one theme for both.
# Usage: bash sddm/setup.sh     needs sudo; safe to re-run, e.g. after changing the theme
#
#   ~/.config/qylock/theme           name of the theme to use (default: winter)
#   ~/.config/qylock/themes/<name>/  your own themes; these win over qylock's
set -euo pipefail

# Pinned: this code handles your password, so read the changes before moving to a newer commit
COMMIT=4bf1400a0383695fb6d3e12b28c35f996a3db9a4
REPO="${QYLOCK_REPO:-https://github.com/Darkkal44/qylock.git}"
QYLOCK="${QYLOCK_DIR:-$HOME/.local/share/qylock}"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/qylock"
NAME=qylock

ok()  { echo "  [ok]     $1"; }
die() { echo "  [fail]   $1" >&2; exit 1; }

mkdir -p "$CONFIG"
[[ -s $CONFIG/theme ]] || echo winter > "$CONFIG/theme"
theme="$(<"$CONFIG/theme")"
[[ $theme =~ ^[A-Za-z0-9_-]+(/[A-Za-z0-9_-]+)?$ ]] || die "bad theme name in $CONFIG/theme: $theme"

# The whole repo is over 1 GB of videos: fetch only the lock screen and the chosen theme
if [[ ! -d $QYLOCK/.git ]]; then
  git init -q "$QYLOCK"
  git -C "$QYLOCK" remote add origin "$REPO"
fi
paths=(quickshell-lockscreen)
own="$CONFIG/themes/$theme"
[[ -f $own/Main.qml ]] || paths+=("themes/$theme")
git -C "$QYLOCK" sparse-checkout set "${paths[@]}"
git -C "$QYLOCK" cat-file -e "$COMMIT^{commit}" 2>/dev/null ||
  git -C "$QYLOCK" fetch -q --depth 1 --filter=blob:none origin "$COMMIT"
git -C "$QYLOCK" checkout -q --force "$COMMIT"

if [[ -f $own/Main.qml ]]; then src="$own"; else src="$QYLOCK/themes/$theme"; fi
[[ -f $src/Main.qml ]] || die "no such theme: $theme"

# Lock screen
links="$QYLOCK/quickshell-lockscreen/themes_link"
rm -rf "$links"
mkdir -p "$(dirname "$links/$theme")"
ln -s "$(readlink -f "$src")" "$links/$theme"
ok "lock screen: $theme"
[[ ${1:-} != --lock-only ]] || exit 0

# Login screen: put the theme in place first, then select it
themes=/usr/share/sddm/themes
sudo rm -rf "$themes/$NAME.new"
sudo cp -rL "$src" "$themes/$NAME.new"
sudo chown -R root:root "$themes/$NAME.new"
sudo chmod -R u=rwX,go=rX "$themes/$NAME.new"
sudo rm -rf "${themes:?}/$NAME"
sudo mv "$themes/$NAME.new" "$themes/$NAME"
conf="$(mktemp)"
trap 'rm -f "$conf"' EXIT
printf '[General]\nInputMethod=\n\n[Theme]\nCurrent=%s\n' "$NAME" > "$conf"
if ! cmp -s "$conf" /etc/sddm.conf; then
  if [[ -f /etc/sddm.conf ]]; then sudo cp /etc/sddm.conf /etc/sddm.conf.bak; fi
  sudo install -m644 "$conf" /etc/sddm.conf
fi
ok "login screen: $theme (preview: sddm-greeter-qt6 --test-mode --theme $themes/$NAME)"
