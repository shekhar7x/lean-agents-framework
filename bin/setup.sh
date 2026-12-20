#!/bin/bash
# setup.sh — install / uninstall for laf.
#   setup.sh                    install laf, lafc, lafk, lafm, the skill, a starter config
#   setup.sh uninstall          remove the commands and the skill; keep your config and agent list
#   setup.sh uninstall --purge  also delete your config and agent list (asks first)
# Also works as: curl -fsSL https://raw.githubusercontent.com/shekhar7x/lean-agents-framework/main/bin/setup.sh | bash
#   (more args: ... | bash -s -- uninstall). Safe to re-run: it updates laf and keeps your config.
# Never stops a running agent.
src="$0"
while [ -L "$src" ]; do
  t=$(readlink "$src"); case "$t" in /*) src="$t" ;; *) src="$(dirname "$src")/$t" ;; esac
done
here="$(cd "$(dirname "$src")" && pwd)"
TARBALL="${LAF_TARBALL:-https://github.com/shekhar7x/lean-agents-framework/archive/refs/heads/main.tar.gz}"

bootstrap() {   # run via `curl ... | bash`: fetch the repo, then run its setup.sh
  command -v curl >/dev/null && command -v tar >/dev/null || { echo "setup: curl and tar are required" >&2; exit 1; }
  local tmp; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  echo "downloading laf..."
  curl -fsSL "$TARBALL" | tar -xz -C "$tmp" --strip-components=1 || { echo "setup: download failed" >&2; exit 1; }
  bash "$tmp/bin/setup.sh" "$@"; exit $?
}
[ -f "$here/laf" ] && [ -f "$here/../skills/laf/SKILL.md" ] || bootstrap "$@"
BIN="$HOME/.local/bin"; SKILL="$HOME/.claude/skills/laf"
CFG="${LAF_CONFIG:-$HOME/.config/laf/config}"
REG="${LAF_STATE:-$HOME/.local/state/laf}/agents.tsv"

running() { # names from the agent list that are running now
  [ -f "$REG" ] || return 0
  while IFS=$'\t' read -r n _; do
    [ -n "$n" ] && tmux has-session -t "$n" 2>/dev/null && echo "$n"
  done < "$REG"
}

case "${1:-install}" in
  install)
    command -v tmux >/dev/null || { echo "missing: tmux" >&2; exit 1; }
    found=""; for c in claude kilo mcode; do command -v "$c" >/dev/null && found="$found $c"; done
    [ -n "$found" ] || { echo "install claude (or kilo) first" >&2; exit 1; }
    mkdir -p "$BIN" "$(dirname "$CFG")" "$SKILL"
    install -m 755 "$here/laf" "$BIN/laf"
    ln -sf "$BIN/laf" "$BIN/lafc"
    ln -sf "$BIN/laf" "$BIN/lafk"   # lafk says "kilo is not installed" if it isn't
    ln -sf "$BIN/laf" "$BIN/lafm"; cmds="laf lafc lafk lafm"
    if [ -f "$here/../skills/laf/SKILL.md" ]; then cp "$here/../skills/laf/SKILL.md" "$SKILL/SKILL.md"
    else echo "warning: skills/laf/SKILL.md not found; skill not installed" >&2; fi
    if [ ! -f "$CFG" ]; then cat > "$CFG" <<'CFGEOF'
# laf config: plain shell, read each time an agent starts. Uncomment what you need.
# LAF_ENGINE=claude                      # default engine: claude | kilo | mcode
# LAF_WORKSPACE=$HOME/Work/playground    # folder where NEW agents start (laf NAME --here uses the current folder instead)
# LAF_CLAUDE_MODEL=
# LAF_CHROME=0                           # claude: turn the Chrome extension off
# LAF_REMOTE=0                           # claude: turn Remote Control off
# Optional kilo:
# LAF_KILO_MODEL=provider/model
# export PROVIDER_API_KEY=...
# Optional mcode (MiniMax Code):
# LAF_MCODE_MODEL=provider/model
CFGEOF
    fi
    echo "installed: $cmds in $BIN (found:$found)"
    echo "config: $CFG"
    case ":$PATH:" in *":$BIN:"*) ;; *) echo "add $BIN to your PATH" ;; esac
    echo "try: laf hello"
    echo "Browser use: install the Claude extension in each Chrome profile you want agents to use." ;;
  uninstall)
    r=$(running); [ -n "$r" ] && echo "note: still running (not stopped): $(echo $r)"
    rm -f "$BIN/laf" "$BIN/lafc" "$BIN/lafk" "$BIN/lafm"; rm -rf "$SKILL"
    if [ "$2" = "--purge" ]; then
      echo "removed commands and skill"
      printf 'also delete %s and the agent list? [y/N] ' "$CFG"
      if [ -t 0 ]; then read -r a; else read -r a </dev/tty 2>/dev/null || a=""; fi
      case "$a" in y|Y) rm -f "$CFG" "$REG"; echo "purged" ;; *) echo "kept config and agent list" ;; esac
    else
      echo "removed commands and skill; kept $CFG and the agent list"
    fi ;;
  *) echo "usage: setup.sh [install | uninstall [--purge]]" >&2; exit 2 ;;
esac
