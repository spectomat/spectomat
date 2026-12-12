#!/bin/bash
# Spectomat verification — every check a change must pass, run in parallel.
#
#   scripts/verify_all.sh
#
#   manifests   claude plugin validate --strict, plugin and marketplace
#   policy      plugin/ keeps to the directory policy for unverified publishers
#   links       relative markdown links across every *.md
#   whitespace  git diff --check against HEAD
#
# Prints one line per check, then the output of each failed one.
# Exits non-zero when any check fails.

set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
PLUGIN=plugin

check_manifests() {
  local p1 p2 r1 r2
  claude plugin validate "$PLUGIN/.claude-plugin/plugin.json" --strict & p1=$!
  claude plugin validate .claude-plugin/marketplace.json --strict & p2=$!
  wait "$p1"; r1=$?
  wait "$p2"; r2=$?
  [[ $r1 -eq 0 && $r2 -eq 0 ]]
}

# The plugin directory accepts, from an unverified publisher, only Markdown,
# text, JSON, YAML and images: no hooks, scripts, inline shell, or pre-approved
# tool beyond Read, Grep, Glob and LS. Each rule below is one of its findings.
check_policy() {
  local f rc=0
  while IFS= read -r f; do
    case "$f" in
      *.md|*.txt|*.json|*.yml|*.yaml|*.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico|"$PLUGIN/LICENSE") ;;
      *) printf '%s: file type not allowed\n' "$f"; rc=1 ;;
    esac
    [[ "$(head -c 2 "$f")" != '#!' ]] || { printf '%s: starts with #!\n' "$f"; rc=1; }
  done < <(find "$PLUGIN" -type f ! -name .DS_Store)
  find "$PLUGIN" \( -iname claude.md -o -iname claude.local.md -o -iname agents.md -o -name hooks.json -o -name .mcp.json \) \
    | sed 's/$/: file not allowed/' | grep . && rc=1
  grep -rnE '^```!|!`' "$PLUGIN" --include='*.md' | sed 's/$/  ← inline shell/' | grep . && rc=1
  grep -rnE '^allowed-tools:' "$PLUGIN" --include='*.md' \
    | grep -vE 'allowed-tools: \[((Read|Grep|Glob|LS)(, )?)*\]$' | sed 's/$/  ← only Read, Grep, Glob, LS/' | grep . && rc=1
  grep -rnE '^(permissionMode|hooks|mcpServers):' "$PLUGIN/agents" | sed 's/$/  ← ignored on plugin agents/' | grep . && rc=1
  grep -rnE '\{\{[A-Z_]+\}\}' "$PLUGIN/skills" | sed 's/$/  ← placeholder in a skill reads as a variable/' | grep . && rc=1
  check_words || rc=1
  return $rc
}

# The directory's word check refuses these in any plugin file but a licence;
# a link field of plugin.json may hold a web address.
# Each line: the pattern, then what it stands for.
WORDS=(
  '^ *```(bash|sh|shell|zsh|console)\b|shell block'
  '\$(\{|\(|\?|[A-Z_]{2,})|variable'
  '\b(npm|npx|pnpm|yarn|bun|bunx|pip|pipx|brew|apt-get)\b|package manager'
  '\binstall(s|ed|ing)?\b|install step'
  '\b(chmod|curl|wget|sudo)\b|shell command'
  'settings(\.local)?\.json|\.mcp\.json|credentials\.json|settings or credentials file'
  'CLAUDE(\.local)?\.md|AGENTS\.md|agent file'
  'SessionStart|PreToolUse|PostToolUse|UserPromptSubmit|hook name'
  '--allowedTools|--plugin-dir|--dangerously|claude -p|Claude Code option'
  'https?://|www\.|mailto:|\b[a-z0-9-]+\.(com|org|io|dev|net|ai)\b|web address'
  '&#[0-9]+;|&[a-z]+;|character code'
  '\b(window|document|globalThis|location)\.[a-z]|code that looks like an address'
  '\]\([^)]* [^)]*\)|\]\[[^]]*\]|^ *\[[^]]+\]: |link that is not a plain [text](target)'
)
check_words() {
  local w rc=0
  for w in "${WORDS[@]}"; do
    grep -rniE -e "${w%|*}" "$PLUGIN" --include='*.md' --include='*.json' --include='*.txt' \
      --exclude='LICENSE*' | grep -vE 'plugin\.json:[0-9]+: *"(homepage|repository|url)":' \
      | sed "s/\$/  ← ${w##*|}/" | grep . && rc=1
  done
  return $rc
}

# A link is `](target)`; a target with a scheme or a bare #anchor is not ours.
check_links() {
  local f dir target path rc=0
  while IFS= read -r f; do
    dir=$(dirname "$f")
    while IFS= read -r target; do
      path=${target%%#*}; path=${path%% *}
      [[ -n "$path" ]] || continue
      [[ "$path" == /* ]] && path=".$path" || path="$dir/$path"
      [[ -e "$path" ]] || { printf '%s: broken link: %s\n' "$f" "$target"; rc=1; }
    done < <(grep -o '\]([^)]*)' "$f" | sed 's/^](//; s/)$//' | grep -Ev '^([a-zA-Z][a-zA-Z0-9+.-]*:|#)')
  done < <(git ls-files --cached --others --exclude-standard '*.md')
  return $rc
}

check_whitespace() { git diff --check HEAD; }

#        name        label                                         verdict when green
CHECKS=(
  'manifests|claude plugin validate --strict, both manifests|both passed'
  'policy|plugin/ keeps to the directory policy|compliant'
  'links|relative markdown links across all docs|none broken'
  'whitespace|git diff --check|clean'
)

PIDS=()
for c in "${CHECKS[@]}"; do
  name=${c%%|*}
  "check_$name" > "$OUT/$name" 2>&1 &
  PIDS+=($!)
done

FAILED=()
i=0
for c in "${CHECKS[@]}"; do
  IFS='|' read -r name label green <<< "$c"
  wait "${PIDS[$i]}"; rc=$?; i=$((i + 1))
  if [[ $rc -eq 0 ]]; then
    printf '✅ %s — %s\n' "$label" "$green"
  else
    printf '❌ %s — failed\n' "$label"
    FAILED+=("$name")
  fi
done

for name in ${FAILED[@]+"${FAILED[@]}"}; do
  printf '\n── %s ──\n' "$name"
  cat "$OUT/$name"
done

[[ ${#FAILED[@]} -eq 0 ]]
