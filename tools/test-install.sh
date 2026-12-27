#!/usr/bin/env bash
# Runs install.sh and uninstall.sh against a throwaway HOME and checks what they leave behind: the
# four link states, the backup of a real file, the original put back when ln fails, the signing key
# carried to ~/.gitconfig.local, a second run that changes nothing and an uninstall that restores
# everything. The real HOME is never touched. tools/check.sh and the CI run it.
#
# The Claude Code layer comes from CLAUDE_LAYER_DIR, or the dotfiles-windows clone next to the
# repo, as in install.sh.
#
# Each check is a shell expression in single quotes that eval runs later, after the run it follows,
# so it reads CODE and the files of that moment: SC2016 and SC2034 do not apply.
# shellcheck disable=SC2016,SC2034

# No -e: a failing run or check is counted and reported, not a reason to stop.
set -uo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
LAYER="${CLAUDE_LAYER_DIR:-$HOME/dotfiles-windows/50-claude}"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
T=$WORK/home
OUT=$WORK/out.txt
FAILS=0
CODE=0

if [ ! -f "$LAYER/links.json" ] || ! command -v node >/dev/null; then
  echo "SKIP the Claude Code layer or node is missing ($LAYER)"
  exit 0
fi

check() {
  if eval "$2"; then
    echo "PASS $1"
  else
    echo "FAIL $1"
    FAILS=$((FAILS + 1))
  fi
}
# No session bus and no user systemd: the desktop settings must warn, never reach the real session.
run() {
  env -u DBUS_SESSION_BUS_ADDRESS -u XDG_STATE_HOME XDG_RUNTIME_DIR=/nonexistent HOME="$T" CLAUDE_LAYER_DIR="$LAYER" \
    PATH="${EXTRA_PATH:-}$PATH" "$@" >"$OUT" 2>&1
  CODE=$?
}
count_links() { find "$T" -type l | wc -l; }

mkdir -p "$T/.config"
expected=$(DOTFILES_DIR=$REPO HOME=$T CLAUDE_LAYER_DIR=$LAYER bash -c \
  '. "$DOTFILES_DIR/lib/links.sh"; add_claude_layer_links; echo ${#LINKS[@]}')

# One of each state before installing: a real file, a link to an old repo path (stale), a link to
# a look-alike folder next to the repo (foreign), and a real ~/.gitconfig with a signing key.
echo "mine" >"$T/.zshrc"
printf '[user]\n\tsigningkey = ABCDEF0123456789\n' >"$T/.gitconfig"
ln -s "$REPO/old/kitty" "$T/.config/kitty"
mkdir -p "$T/.claude"
ln -s "${REPO}-lookalike/CLAUDE.md" "$T/.claude/CLAUDE.md"
# The state a 2.0.0 install kept in ~/.config/bin, which install.sh moves.
mkdir -p "$T/.config/bin"
echo "10.10.11.42 Lame" >"$T/.config/bin/target"
echo "on" >"$T/.config/bin/anon_state"

run "$REPO/install.sh" --check
check "check before installing exits 1 and names each state" \
  '[ $CODE -eq 1 ] && grep -q "STALE" "$OUT" && grep -q "FOREIGN" "$OUT" && grep -q "MISSING" "$OUT"'

run "$REPO/install.sh" --dry-run
check "dry run exits 0" '[ $CODE -eq 0 ]'
check "dry run changes nothing" \
  '[ "$(count_links)" -eq 2 ] && [ "$(cat "$T/.zshrc")" = mine ] && [ ! -e "$T/.claude/settings.json" ] && [ ! -d "$T/.gnupg" ]'
check "dry run names the backup and the relink" \
  'grep -q "Would back up ~/.zshrc" "$OUT" && grep -q "old path: ~/.config/kitty" "$OUT"'

run "$REPO/install.sh"
check "install exits 0" '[ $CODE -eq 0 ]'
check "a real file is backed up" '[ "$(cat "$T/.zshrc.pre-dotfiles.bak")" = mine ]'
check "a stale link is redone without a backup" \
  '[ "$(readlink "$T/.config/kitty")" = "$REPO/20-terminal/kitty/.config/kitty" ] && [ ! -e "$T/.config/kitty.pre-dotfiles.bak" ] && [ ! -L "$T/.config/kitty.pre-dotfiles.bak" ]'
check "a look-alike link is foreign and backed up" \
  '[ -L "$T/.claude/CLAUDE.md.pre-dotfiles.bak" ] && [ "$(readlink "$T/.claude/CLAUDE.md")" = "$LAYER/CLAUDE.md" ]'
check "the Claude Code layer is linked from links.json" '[ "$(readlink "$T/.claude/tools")" = "$LAYER/tools" ]'
check "settings.json is created with the layer hooks" \
  'grep -q "reply-in-spanish.mjs" "$T/.claude/settings.json" && grep -q "$T/.claude" "$T/.claude/settings.json"'
check "the signing key moves to .gitconfig.local" \
  '[ "$(HOME=$T git config --get user.signingkey)" = ABCDEF0123456789 ] && [ -f "$T/.gitconfig.pre-dotfiles.bak" ]'
check "the linked gitconfig carries no identity" '[ -z "$(HOME=$T git config --get user.name)" ]'
check "the GnuPG home is created with mode 700" '[ "$(stat -c %a "$T/.gnupg")" = 700 ]'
check "the old target moves to ~/.local/state and ~/.config/bin goes away" \
  '[ "$(cat "$T/.local/state/dotfiles/target")" = "10.10.11.42 Lame" ] && [ ! -e "$T/.config/bin" ]'

run "$REPO/install.sh" --check
check "check without a git identity exits 1 and names it" \
  '[ $CODE -eq 1 ] && grep -q "MISSING *git identity" "$OUT"'

# What bootstrap.sh writes when the machine has no identity.
git config --file "$T/.gitconfig.local" user.name "Test User"
git config --file "$T/.gitconfig.local" user.email "test@example.invalid"

run "$REPO/install.sh" --check
check "check after installing exits 0 with all $expected links" \
  '[ $CODE -eq 0 ] && grep -q "All installed: $expected links" "$OUT"'

run "$REPO/install.sh"
check "a second run changes no link" \
  'grep -qE "$expected links (were )?already fine" "$OUT" && ! grep -qE "Linked:|Backup:|old path" "$OUT"'

# ln fails right after the backup: the original has to come back.
rm "$T/.config/dunst" && echo "my dunst" >"$T/.config/dunst"
mkdir -p "$WORK/bin" && printf '#!/bin/sh\nexit 1\n' >"$WORK/bin/ln" && chmod +x "$WORK/bin/ln"
EXTRA_PATH="$WORK/bin:" run "$REPO/install.sh"
check "a failed ln exits non-zero" '[ $CODE -ne 0 ] && grep -q "Could not create the link" "$OUT"'
check "a failed ln puts the original back" \
  '[ "$(cat "$T/.config/dunst")" = "my dunst" ] && [ ! -e "$T/.config/dunst.pre-dotfiles.bak" ]'
rm "$T/.config/dunst"
run "$REPO/install.sh"

# A hook the layer no longer has: its link stays behind and settings.json still calls it. A broken
# link of the user's, to a file outside both repos, is not ours to remove.
SETTINGS="$T/.claude/settings.json"
ln -s "$LAYER/hooks/gone.mjs" "$T/.claude/hooks/gone.mjs"
ln -s "$WORK/not-ours.mjs" "$T/.claude/hooks/not-ours.mjs"
node -e '
  const fs = require("node:fs");
  const [file, hook] = process.argv.slice(1);
  const settings = JSON.parse(fs.readFileSync(file, "utf8"));
  settings.hooks.Stop = [...(settings.hooks.Stop ?? []), { hooks: [{ type: "command", command: `node "${hook}"` }] }];
  fs.writeFileSync(file, JSON.stringify(settings));
' "$SETTINGS" "$T/.claude/hooks/gone.mjs"

run "$REPO/install.sh" --check
check "check names a link whose file is gone and exits 1" \
  '[ $CODE -eq 1 ] && grep -q "DEAD *~/.claude/hooks/gone.mjs" "$OUT" && ! grep -q "not-ours" "$OUT"'

run "$REPO/install.sh" --dry-run
check "dry run names the dead link and keeps it" \
  'grep -q "Pending: Removed a link.*gone.mjs" "$OUT" && [ -L "$T/.claude/hooks/gone.mjs" ]'

run "$REPO/install.sh"
check "install removes the dead link and its hook" \
  '[ ! -L "$T/.claude/hooks/gone.mjs" ] && ! grep -q "gone.mjs" "$SETTINGS"'
check "install keeps a broken link that is not ours" '[ -L "$T/.claude/hooks/not-ours.mjs" ]'

run "$REPO/install.sh" --check
check "check is clean again after removing the dead link" '[ $CODE -eq 0 ]'

ln -s "$LAYER/hooks/gone.mjs" "$T/.claude/hooks/gone.mjs"
cp "$SETTINGS" "$WORK/settings-before.json"
run "$REPO/uninstall.sh" --dry-run
check "uninstall dry run changes nothing" \
  '[ -L "$T/.zshrc" ] && [ -e "$T/.zshrc.pre-dotfiles.bak" ] && cmp -s "$SETTINGS" "$WORK/settings-before.json"'

run "$REPO/uninstall.sh"
check "uninstall takes the layer hooks out of settings.json" \
  '[ $CODE -eq 0 ] && [ -f "$SETTINGS" ] && ! grep -q "$T/.claude/hooks/" "$SETTINGS"'
check "uninstall restores the original file" '[ ! -L "$T/.zshrc" ] && [ "$(cat "$T/.zshrc")" = mine ]'
check "uninstall removes the layer links" '[ ! -L "$T/.claude/tools" ]'
check "uninstall leaves no repo link behind" \
  '[ -z "$(find "$T" -type l \( -lname "$REPO/*" -o -lname "$LAYER/*" \))" ]'

echo "$FAILS failed"
[ "$FAILS" -eq 0 ]
