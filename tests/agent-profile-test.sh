#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
test_home="$temp/home with spaces"
bin="$test_home/.local/bin"
skill="$test_home/.agents/skills/register-agent-profile"
mkdir -p "$bin" "$skill" "$temp/upstream"
touch "$skill/SKILL.md"
ln -s "$repo/scripts/agent-profile" "$bin/agent-profile"

# Report exactly what the installed launcher passed to the underlying CLI.
cat > "$temp/upstream/claude" <<'SH'
#!/bin/sh
test -z "${CLAUDE_CODE_OAUTH_TOKEN_FILE_DESCRIPTOR-}${CLAUDE_CODE_USE_MANTLE-}${ANTHROPIC_BASE_URL-}" || exit 85
printf '%s\n' "${CLAUDE_CONFIG_DIR:-default}" "${ANTHROPIC_API_KEY:-unset}" "$#"
printf '<%s>\n' "$@"
exit 42
SH
cat > "$temp/upstream/codex" <<'SH'
#!/bin/sh
test -z "${OPENAI_FEDERATION_RULE_ID-}${OPENAI_BASE_URL-}" || exit 85
printf '%s\n' "${CODEX_HOME:-default}" "${OPENAI_API_KEY:-unset}"
SH
chmod +x "$temp/upstream/"*

run() {
  env HOME="$test_home" PATH="$bin:$temp/upstream:/usr/bin:/bin" "$@"
}
reject() {
  if run agent-profile add "$@"; then
    echo "unexpected registration: $*" >&2
    exit 1
  fi
}

run agent-profile add claude studio
run agent-profile add claude client-2
run agent-profile add codex studio
run agent-profile add claude studio
for name in studio client-2; do
  dir="$test_home/.claude-work-$name"
  test "$(stat -f '%Lp' "$dir")" = 700
  test -f "$dir/skills/register-agent-profile/SKILL.md"
  status=0
  actual=$(run env CLAUDE_CONFIG_DIR=parent ANTHROPIC_API_KEY=dummy \
    CLAUDE_CODE_USE_MANTLE=1 CLAUDE_CODE_OAUTH_TOKEN_FILE_DESCRIPTOR=99 ANTHROPIC_BASE_URL=dummy \
    "claude-$name" 'two words' '' '*.nix') || status=$?
  test "$status" = 42
  test "$actual" = "$(printf '%s\n' "$dir" unset 3 '<two words>' '<>' '<*.nix>')"
done
test "$(run env CODEX_HOME=parent OPENAI_API_KEY=dummy OPENAI_FEDERATION_RULE_ID=dummy \
  OPENAI_BASE_URL=dummy codex-studio)" = \
  "$(printf '%s\n' "$test_home/.codex-work-studio" unset)"
test "$(run codex)" = "$(printf '%s\n' default unset)"
test ! -e "$test_home/.claude"
test ! -e "$test_home/.codex"

reject claude '../escape'
reject claude default
reject unknown name
printf 'original' > "$bin/claude-taken"
reject claude taken
test "$(cat "$bin/claude-taken")" = original
test ! -e "$test_home/.claude-work-taken"
mkdir "$test_home/other-profile"
ln -s "$test_home/other-profile" "$test_home/.claude-work-linked"
reject claude linked
test ! -e "$bin/claude-linked"
legacy="$test_home/.claude-work-legacy"
mkdir -m 755 "$legacy"
printf 'saved' > "$legacy/history"
reject claude legacy
test ! -e "$bin/claude-legacy"
chmod 700 "$legacy"
run agent-profile add claude legacy
test "$(cat "$legacy/history")" = saved
echo "agent-profile tests passed"
