#!/usr/bin/env bash
# install.sh — symlink gstack-handoff onto PATH and print the CLAUDE.md routing
# rule to paste in. Idempotent; safe to re-run.
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_SRC="$REPO_DIR/bin/gstack-handoff"
DOC_SRC="$REPO_DIR/gstack-handoff.md"

# Pick a bin dir that's on PATH; prefer ~/bin, fall back to ~/.local/bin.
BIN_DEST_DIR=""
case ":$PATH:" in
  *":$HOME/bin:"*) BIN_DEST_DIR="$HOME/bin" ;;
  *":$HOME/.local/bin:"*) BIN_DEST_DIR="$HOME/.local/bin" ;;
esac
if [ -z "$BIN_DEST_DIR" ]; then
  BIN_DEST_DIR="$HOME/.local/bin"
  echo "note: neither ~/bin nor ~/.local/bin is on PATH; installing to"
  echo "      $BIN_DEST_DIR — add it to PATH or call gstack-handoff by full path."
fi

mkdir -p "$BIN_DEST_DIR"
ln -sf "$BIN_SRC" "$BIN_DEST_DIR/gstack-handoff"
chmod +x "$BIN_SRC"
echo "linked: $BIN_DEST_DIR/gstack-handoff -> $BIN_SRC"

cat <<EOF

Done. Final step — add this routing rule to your ~/.claude/CLAUDE.md (global)
or a project CLAUDE.md so "continuing from gstack" triggers the handoff:

------------------------------------------------------------------------
## Continuing from GStack into writing-plans

When the user invokes superpowers \`writing-plans\` and indicates they are
continuing from GStack ("continuing from gstack", "use the gstack design/spec",
"pick up from my plan-eng-review", etc.), BEFORE asking any clarifying questions:

1. Read $DOC_SRC and follow it.
2. It tells you to run \`gstack-handoff\`, branch on the status
   (clear / ambiguous / none), read the right GStack artifacts, and then run
   \`writing-plans\` normally with those as the approved spec.

The pull is read-only. If the user says they didn't mean GStack, continue with
the normal superpowers flow.
------------------------------------------------------------------------
EOF
