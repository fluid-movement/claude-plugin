---
name: obsidian
description: 'Use whenever the task involves Obsidian: reading, searching, creating, editing, moving or deleting notes in the vault, daily notes, tags, properties, tasks, backlinks, or when the user mentions "my vault", "Obsidian" or a note that lives there. Points agents to the `obsidian` command line interface instead of reading or writing vault files directly.'
---

# Obsidian CLI

Use the `obsidian` command for every interaction with Obsidian. It talks to the running app, so links, properties and the index stay consistent. Do not Read, Write or Edit vault files, or use shell redirects on them, unless the CLI cannot do the job.

The vault is `sync-vault`. The CLI and the vault exist only on the user's own machine: if `obsidian` is not installed (as in a cloud session), say so instead of looking for the notes elsewhere.

## Invoking it
- **Always pass `vault=sync-vault` as the first argument**, e.g. `obsidian vault=sync-vault read file="Note"`. Without it, commands only work when the shell's cwd is inside the vault, and otherwise fail with `Vault not found.` (`obsidian version` is the exception). In zsh, define `o(){ obsidian vault=sync-vault "$@"; }` for a sequence of calls; a variable holding `obsidian vault=...` will not word-split.
- Arguments are `key=value`; quote values with spaces: `file="My Note"`. Flags are bare words (`total`, `verbose`, `todo`). In `content=` use `\n` for newline and `\t` for tab.
- `file=<name>` resolves by name like a wikilink (no folder, no `.md`). `path=<folder/note.md>` is exact. Prefer `path=` when you know it or when names may repeat.
- Most commands fall back to the **active file in the app** when `file`/`path` is omitted. Always pass one, or you act on whatever the user has open.
- `obsidian vault=sync-vault help` lists every command, `help <command>` shows one. It is the source of truth over this file.

## Gotchas (all verified)
- **Failures exit 0.** Errors print `Error: ...` on stdout, so check the output text, not the exit code.
- **`create` never fails on an existing note.** It silently makes `Name 1.md`. Check with `file path=...` or `files folder=...` first. To replace a note on purpose, pass `overwrite`.
- **`move` does not create folders.** Moving into a missing folder fails with `ENOENT`. Create the destination first (e.g. `create path="new/folder/x.md"`), then move. `to=` with a full destination path (`folder/Name.md`) is verified; the help also allows a folder.
- `file=` with a partial name does not fuzzy match (`file=Skill` does not find "Skill Test"). Use `search` or `files folder=` to find the exact name.
- `delete` moves to the trash (recoverable); `permanent` skips it. Never use `permanent` without being asked.
- `daily:path` gives the daily note path (here `daily/YYYY-MM-DD.md`); `daily:read`, `daily:append`, `daily:prepend` work on it.

## Recipes
| Goal | Command |
|---|---|
| Find notes by text | `search query="..." [path=folder] [limit=n] format=json` (returns paths) |
| Find with matching lines | `search:context query="..."` (`path:line: text`) |
| Browse | `files folder=AI/claude`, `folders`, `recents` |
| Read | `read path="AI/claude/X.md"` |
| Structure first, for long notes | `outline path=...` then `read` |
| Add to a section | `append path=... heading="Notes" content="..."` (lands at the end of that section) |
| Add to end / start | `append` / `prepend path=... content="..."` |
| New note | `create path="folder/Name.md" content="# Name\n..."` (optionally `template=<name>`) |
| Rename (links update) | `rename path=... name="New Name"` |
| Move | `move path=... to=existing/folder/Name.md` |
| Frontmatter | `properties path=...`, `property:read`, `property:set name=status value=draft [type=list\|number\|checkbox\|date\|datetime]`, `property:remove` |
| Links | `backlinks path=...`, `links path=...`, `orphans`, `deadends` |
| Tags | `tags counts`, `tag name=ai verbose` |
| Tasks | `tasks todo [path=...] verbose`, `task ref=path:line done` |
| Daily note | `daily:append content="- [ ] thing"` |
| Undo a bad edit | `history path=...`, `history:read`, `history:restore version=n` |

## Rules
- Search or list first, then read; never guess note paths.
- Prefer `append`, `prepend` and `property:set` over rewriting a note, so the rest of the note stays untouched. There is no in-place replace: for a larger change, `read` the note, then `create ... overwrite` with the full new content, and tell the user.
- The CLI writes to the user's real, synced vault. Say which notes you created or changed. Ask before deleting, overwriting, or changing many notes.
- Avoid the commands that change the app itself unless asked: `plugin:*`, `plugins:restrict`, `snippet:*`, `sync on|off`, `restart`, `reload`, `command id=...`, `app:*`.
- Do not use `open`, `daily` (which opens it), `random` or `tab:open` to read content; they only change what the user sees. Use `read`, `daily:read` and `random:read`.
- New recipes go to the meal planning app through the `meals:recipe` skill, not into the vault, unless the user asks for a note.
- Leave no test notes behind. If you create scratch notes, delete them and remove the empty folder.
