# claude-plugin

A Claude Code plugin marketplace (`fluid-movement`), so the same skills and rules work on a local machine and in cloud sessions. It replaces the `claude-config` repo.

| Path | What it is |
| --- | --- |
| `plugins/prep-flow/` | Skills for work tracked with [prep](https://github.com/fluid-movement/prep): `shape` (find the right problem and approach), `design-iteration` (stress-test a plan, then write the issues), `orchestrate` (implement issues through subagents). A SessionStart hook loads `rules.md`, the standing rules on delegation and model routing. |
| `plugins/awake/` | Hooks that keep a Mac awake while Claude works, through `scripts/awake`. Does nothing on other systems. |
| `plugins/toolbox/` | General skills: `obsidian` (the vault, through its CLI), and copies of `find-skills` ([vercel-labs/skills](https://github.com/vercel-labs/skills)) and `terminal-browser` ([zenbu-labs/terminal-browser](https://github.com/zenbu-labs/terminal-browser)), both MIT. The copies do not update with their source; copy the new `SKILL.md` over when it changes. |
| `plugins/meals/` | The `recipe` skill: gives every recipe as an import file for the [meal planning app](https://github.com/fluid-movement/meals), which defines the format. |
| `machine/` | What a plugin cannot carry: a `settings.json` to start from, the status line (needs `jq`) and the one-time migration script. |

The `prep-flow` skills need the `prep` CLI and plugin for tracked work.

## Local machine

```sh
claude plugin marketplace add fluid-movement/claude-plugin
claude plugin install prep-flow@fluid-movement
claude plugin install toolbox@fluid-movement
claude plugin install meals@fluid-movement
claude plugin install awake@fluid-movement      # Mac only
```

- **New machine:** `just setup` in the dotfiles repo does all of this. By hand: copy `machine/settings.json` to `~/.claude/settings.json` first. It turns on auto-update and points the status line at the marketplace clone. It uses prep from GitHub; change that entry to work from a local clone of prep.
- **From claude-config:** run `machine/migrate.sh` from a clone of this repo. It installs the plugins, edits `settings.json` and moves the old files (including `.git` and `.prep`) into `~/.claude/backups/`.
- **`awake` in your own terminal:** `ln -sfn ~/.claude/plugins/marketplaces/fluid-movement/plugins/awake/scripts/awake ~/.local/bin/awake` (the migration does this). Then `awake` shows what is held, and `awake release --all` lets go of it.

## Cloud sessions

Cloud sessions do not read `~/.claude`. At [claude.ai/customize/plugins](https://claude.ai/customize/plugins), choose **Add > Add marketplace**, enter `fluid-movement/claude-plugin`, install `prep-flow`, `toolbox` and `meals`, and turn on **Sync automatically**. New sessions in every environment then get them. They also sync to local Claude Code, where the locally installed copy wins.

## Changing things

- No plugin has a `version`, so every commit on `main` is an update. Only push to `main` what should reach all sessions.
- Keep scripts in `scripts/`, not in a plugin-level `bin/`: claude.ai refuses plugins that have one.
- This repo is public. Keep machine paths, secrets and private notes out.
- Check with `claude plugin validate plugins/<name>`, and try a change with `claude --plugin-dir plugins/prep-flow`.
