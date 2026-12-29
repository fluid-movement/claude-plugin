#!/bin/bash
# One-time move from a ~/.claude that is a claude-config checkout to the plugins.
# Everything it replaces goes to a backup folder; nothing is deleted. Needs jq.
set -euo pipefail
c="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
bin="${SETUP_BIN_DIR:-$HOME/.local/bin}"
mp="$c/plugins/marketplaces/fluid-movement"
backup="$c/backups/claude-config-$(date +%Y%m%d-%H%M%S)"

claude plugin marketplace add fluid-movement/claude-plugin
claude plugin install prep-flow@fluid-movement
claude plugin install awake@fluid-movement
claude plugin install toolbox@fluid-movement
claude plugin install meals@fluid-movement
[ -x "$mp/machine/statusline.sh" ] || { echo "marketplace clone not found at $mp" >&2; exit 1; }

mkdir -p "$backup/skills" "$bin"
cp "$c/settings.json" "$backup/"
# Drop only the awake hooks (the plugin has them); keep everything else in settings.
jq '(.hooks // {}) as $h
  | .hooks = ($h | map_values(map(select(any(.hooks[]; (.command // "") | test("hooks/awake")) | not))) | with_entries(select(.value | length > 0)))
  | if .hooks == {} then del(.hooks) else . end
  | .statusLine = {type: "command", command: "~/.claude/plugins/marketplaces/fluid-movement/machine/statusline.sh"}
  | .extraKnownMarketplaces["fluid-movement"].autoUpdate = true' "$backup/settings.json" > "$c/settings.json.new"
mv "$c/settings.json.new" "$c/settings.json"

for f in skills/orchestrate skills/design-iteration skills/shape skills/obsidian skills/find-skills skills/terminal-browser hooks/awake bin/awake \
         CLAUDE.md statusline.sh justfile README.md .gitignore .gitattributes .prep .git; do
  if [ -e "$c/$f" ] || [ -L "$c/$f" ]; then
    mkdir -p "$backup/$(dirname "$f")"
    mv "$c/$f" "$backup/$f"
  fi
done
ln -sfn "$mp/plugins/awake/scripts/awake" "$bin/awake"
echo "done; old files are in $backup. Restart Claude Code."
