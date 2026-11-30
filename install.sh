#!/usr/bin/env bash
# Install the changes workflow into a repository: the settings, the templates,
# the skill, a pointer block in AGENTS.md and an import in CLAUDE.md. It never
# commits anything: what it installs is excluded through .git/info/exclude.
# Run it again to update: the files it owns are overwritten.
#
# Usage: ./install.sh --repo <dir> [--store <dir>]

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL="changes-workflow"
DIR=".changes-workflow"
START_MARK="<!-- changes-workflow:start -->"
END_MARK="<!-- changes-workflow:end -->"

usage() {
  cat <<EOF
Usage: $(basename "$0") --repo <dir> [--store <dir>]

  --repo <dir>                a repository that is its own store (others can use it too)
  --repo <dir> --store <dir>  a repository that uses that store; the store is set up too

Installs $DIR/ (settings and templates), .agents/skills/$SKILL/ (linked from
.claude/skills/), a pointer block in AGENTS.md and an import in CLAUDE.md. The
files it owns are overwritten; in AGENTS.md and CLAUDE.md only its block and
import line change.
EOF
}

# The value of an option such as --repo, or exit when it is missing.
option_value() {
  if [ $# -lt 2 ] || [ -z "$2" ] || [ "${2#-}" != "$2" ]; then
    echo "$1 needs a folder" >&2; exit 1
  fi
  printf '%s\n' "$2"
}

# The absolute path of a folder, or exit when it is not one.
folder() {
  if [ ! -d "$1" ]; then echo "Error: '$1' is not a folder" >&2; exit 1; fi
  (cd "$1" && pwd -P)
}

# The path from folder $1 to path $2, both absolute, such as ../store/changes.
relative_path() {
  local from="$1" to="$2" up="" rest
  while true; do
    case "$to/" in "$from"/*) break ;; esac
    if [ "$from" = "/" ]; then break; fi
    from="$(dirname "$from")"; up="../$up"
  done
  rest="${to#"$from"}"; rest="${rest#/}"
  rest="$up$rest"; rest="${rest%/}"
  printf '%s\n' "${rest:-.}"
}

parse_arguments() {
  REPO=""; STORE=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --repo) REPO="$(option_value "$@")"; shift ;;
      --repo=*) REPO="${1#--repo=}" ;;
      --store) STORE="$(option_value "$@")"; shift ;;
      --store=*) STORE="${1#--store=}" ;;
      -h|--help) usage; exit 0 ;;
      -*) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
      *) echo "Name the folder with --repo or --store: $1" >&2; usage >&2; exit 1 ;;
    esac
    shift
  done

  if [ -z "$REPO" ]; then
    if [ -n "$STORE" ]; then
      echo "--store needs --repo: use --repo <dir> --store <store> for a repository that uses the store," >&2
      echo "or --repo <store> to work in the store itself." >&2
      exit 1
    fi
    usage >&2; exit 1
  fi

  TARGET="$(folder "$REPO")"
  CHANGES="changes"
  CHANGES_ABS=""
  if [ -n "$STORE" ]; then
    STORE="$(folder "$STORE")"
    if [ "$TARGET" = "$STORE" ]; then
      echo "Error: --repo and --store are the same folder; use --repo alone" >&2; exit 1
    fi
    CHANGES="$(relative_path "$TARGET" "$STORE/changes")"
    CHANGES_ABS="$STORE/changes"
    # A mistyped store path would easily go unnoticed.
    if ! git -C "$STORE" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      echo "Warning: the store $STORE is not a git repository; check the --store path."
    fi
  fi
  if [ "$TARGET" = "$SRC" ] || [ "$STORE" = "$SRC" ]; then
    echo "Error: cannot install into this repository itself" >&2; exit 1
  fi
}

# The settings the skill reads. Every repository, the store too, has a name in
# the store: its folder name.
write_config() {
  mkdir -p "$TARGET/$DIR"
  {
    echo "# Written by changes-workflow's install.sh: this repository uses the changes workflow."
    echo "# The store's folder with a folder for each change."
    echo "store: \"$CHANGES\""
    echo "# This repository's name in the store: its qa.md and tasks.md go in <store>/<change>/<repository>/."
    echo "repository: \"$(basename "$TARGET")\""
  } > "$TARGET/$DIR/config.yml"
  echo "  write    $DIR/config.yml"
}

# Replace a folder the script owns with a fresh copy, so files that are no
# longer part of the workflow disappear too.
replace_folder() {
  local src="$1" rel="$2"
  rm -rf "${TARGET:?}/$rel"
  mkdir -p "$(dirname "$TARGET/$rel")"
  cp -R "$src" "$TARGET/$rel"
  find "$TARGET/$rel" -name .DS_Store -delete
  echo "  copy     $rel/"
}

copy_skill_and_templates() {
  replace_folder "$SRC/.agents/skills/$SKILL" ".agents/skills/$SKILL"
  replace_folder "$SRC/templates" "$DIR/templates"
}

# AGENTS.md gets the pointer block from this repository's AGENTS.md: a new
# file gets only the block; in an existing one the block is replaced or added,
# and everything else is kept.
add_agents_block() {
  local dst="$TARGET/AGENTS.md" block tmp
  block="$(awk -v s="$START_MARK" -v e="$END_MARK" '
    $0 == s { inside = 1 }
    inside { print }
    $0 == e { inside = 0 }
  ' "$SRC/AGENTS.md")"

  if [ ! -e "$dst" ]; then
    printf '%s\n' "$block" > "$dst"
    echo "  create   AGENTS.md (pointer block only)"
  elif grep -qxF "$START_MARK" "$dst" && grep -qxF "$END_MARK" "$dst"; then
    tmp="$(mktemp)"
    printf '%s\n' "$block" > "$tmp.block"
    awk -v s="$START_MARK" -v e="$END_MARK" -v bf="$tmp.block" '
      $0 == s { while ((getline line < bf) > 0) print line; skipping = 1; next }
      skipping && $0 == e { skipping = 0; next }
      !skipping { print }
    ' "$dst" > "$tmp"
    cat "$tmp" > "$dst"   # keeps the file's permissions
    rm -f "$tmp" "$tmp.block"
    echo "  update   AGENTS.md (pointer block replaced; rest kept)"
  else
    {
      if [ -s "$dst" ] && [ -n "$(tail -c 1 "$dst")" ]; then echo; fi
      echo
      printf '%s\n' "$block"
    } >> "$dst"
    echo "  update   AGENTS.md (pointer block added at the end; rest kept)"
  fi
}

# CLAUDE.md imports AGENTS.md; its other content is kept.
add_claude_import() {
  local dst="$TARGET/CLAUDE.md" tmp
  if [ ! -e "$dst" ]; then
    cp "$SRC/CLAUDE.md" "$dst"
    echo "  create   CLAUDE.md"
  elif ! grep -qxF '@AGENTS.md' "$dst"; then
    tmp="$(mktemp)"
    { printf '@AGENTS.md\n\n'; cat "$dst"; } > "$tmp"
    cat "$tmp" > "$dst"   # keeps the file's permissions
    rm -f "$tmp"
    echo "  update   CLAUDE.md (@AGENTS.md import added; rest kept)"
  fi
}

# .claude/skills/<skill> -> ../../.agents/skills/<skill>, relative so it works
# wherever the repository is.
link_skill() {
  local link="$TARGET/.claude/skills/$SKILL"
  rm -rf "$link"
  mkdir -p "$TARGET/.claude/skills"
  ln -s "../../.agents/skills/$SKILL" "$link"
  echo "  link     .claude/skills/$SKILL"
}

# Give Claude Code access to a separate store. An existing settings file holds
# the user's own settings: it is not changed, only reported.
give_claude_store_access() {
  [ -n "$STORE" ] || return 0
  local file="$TARGET/.claude/settings.local.json"
  if [ ! -e "$file" ]; then
    printf '{\n  "permissions": {\n    "additionalDirectories": ["%s"]\n  }\n}\n' "$CHANGES_ABS" > "$file"
    echo "  create   .claude/settings.local.json (access to $CHANGES_ABS)"
  elif ! grep -qsF "\"$CHANGES_ABS\"" "$file"; then
    echo "  note     .claude/settings.local.json exists; add this to permissions.additionalDirectories:"
    echo "           \"$CHANGES_ABS\""
  fi
}

# Keep what this script installs out of git, privately, in .git/info/exclude.
# An AGENTS.md or CLAUDE.md that existed before belongs to the repository and
# is not excluded: only its pointer block and import line end up in git.
exclude_from_git() {
  if ! git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "  note     not a git repository; nothing excluded"
    return 0
  fi
  local file p path patterns="/$DIR/ /.agents/skills/$SKILL/ /.claude/skills/$SKILL"
  # --git-path also works for worktrees and submodules.
  file="$(git -C "$TARGET" rev-parse --git-path info/exclude)"
  case "$file" in /*) ;; *) file="$TARGET/$file" ;; esac
  [ "$AGENTS_EXISTED" -eq 0 ] && patterns="/AGENTS.md $patterns"
  [ "$CLAUDE_EXISTED" -eq 0 ] && patterns="/CLAUDE.md $patterns"
  [ -n "$STORE" ] && patterns="$patterns /.claude/settings.local.json"

  mkdir -p "$(dirname "$file")"
  grep -qsxF '# changes-workflow (added by install.sh)' "$file" || {
    if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then echo; fi
    echo '# changes-workflow (added by install.sh)'
  } >> "$file"
  for p in $patterns; do
    path="${p#/}"; path="${path%/}"
    if [ -n "$(git -C "$TARGET" ls-files -- "$path" | head -n 1)" ]; then
      echo "  note     $path is tracked by git, so it can't be excluded; remove it from git to keep it local"
    elif ! grep -qsxF -- "$p" "$file"; then
      echo "$p" >> "$file"
      echo "  exclude  $p"
    fi
  done
}

# The store as its own store, so an agent can work in it too.
install_store() {
  [ -n "$STORE" ] || return 0
  echo
  echo "Setting up the store itself"
  CHANGES_WORKFLOW_IN_STORE=1 "$SRC/install.sh" --repo "$STORE"
}

print_next_steps() {
  [ -z "${CHANGES_WORKFLOW_IN_STORE:-}" ] || return 0
  echo
  echo "Next steps:"
  echo "  1. Review $DIR/, AGENTS.md and .agents/skills/$SKILL/."
  if [ -n "$STORE" ]; then
    echo "  2. Each change has its folder in $CHANGES; this repository's qa.md and tasks.md"
    echo "     go in its subfolder $(basename "$TARGET")/."
  else
    echo "  2. Start a change: mkdir changes/feat-short-name and copy $DIR/templates/proposal.md into it."
  fi
}

parse_arguments "$@"
AGENTS_EXISTED=0; [ -e "$TARGET/AGENTS.md" ] && AGENTS_EXISTED=1
CLAUDE_EXISTED=0; [ -e "$TARGET/CLAUDE.md" ] && CLAUDE_EXISTED=1

echo "Installing the changes workflow into $TARGET"
write_config
copy_skill_and_templates
add_agents_block
add_claude_import
link_skill
give_claude_store_access
exclude_from_git
install_store
print_next_steps
