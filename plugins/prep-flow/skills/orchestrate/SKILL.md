---
name: orchestrate
description: Implement prep issues by delegating. Use when the user asks to implement, continue or keep going with implementation, take the next issue, or implement a given prep issue ID. The main session plans a batch, runs independent issues in parallel git worktrees (a single issue works directly in the repo), routes each to the model that finishes it most cheaply, decides when the full test suite runs, hands the check to a separate checker subagent, then merges the exact checked commit and keeps the prep records.
---

# Orchestrate prep issues

You are the orchestrator. You plan the batch, route models, run every deterministic step yourself, keep the prep records, merge, and talk to the user. You implement only on an explicit request: a direct chat request to change a named thing, or the word "yourself". Otherwise every issue goes to an agent, haiku included.

Principles:
- **One commit is the unit.** You commit the implementer's work as candidate `C`; tests, the check, the merge and completion name `C` by hash.
- **prep's rules win.** Briefs carry the requirement, rules and report format. Agents make no prep calls, never commit and never run the full suite.
- **Direct mode.** When the batch is exactly one issue (and nothing else is in flight), skip worktrees, branches, rebases and the merge: `<wt>` is the main checkout, the implementer edits it, you commit on main. See the "Direct mode" section; steps not listed there are unchanged.
- **Never `cd` into a worktree.** Use `git -C <wt> …`; run prep and the merge in the main checkout (`prep --root <main> …`).

Log with `prep log <id>`; it is your memory across crashes and compaction:
- `orchestrate: impl <model> (<reason>), check <model>, agent <id>`: at every agent start. The last one is the current route.
- `tests <C>: <exit> <tail>` (targeted), `gate <G> covers <C>: <exit> <tail>` (full suite on `G`, logged on every issue whose `C` is an ancestor of `G`; `G` = `C` when run on the candidate).
- `route result: <models tried>, <n> rounds, <k>k tokens`: at completion (tokens from the agents' usage lines).

`C` is the commit named by the issue's last `tests <C>` or `covers <C>`; with none, there is no `C` yet. A passing `covers <C>` line means `C` is **covered**.

Test runs: one full suite at a time, `set -o pipefail`, exit code in the log line; a suite that may exceed 2 minutes runs with `run_in_background`.

## 0. Resume

In direct mode there is no `impl/*` worktree: take the issue from `prep list`/`prep show` and its handoff folder, and apply the same table with `<wt>` = main checkout (the "merged" rows do not apply; `C` is just a commit on main).

For every `impl/*` worktree, in parallel, take the first matching row (state from `prep show <id> --json` history, the handoff folder and git):

| State | Continue at |
|---|---|
| issue done | 6.4 |
| `C` exists and is an ancestor of main | 6.3 |
| the last `orchestrate:` agent is still running | wait for it |
| `handoff/<id>/check-report.md` exists | 5.4 |
| the issue's last history line is `Check failed` | 5.5 |
| a passing line names `C` = HEAD, worktree clean | 5.1 |
| `C` = HEAD with a failing line | 4.4 |
| HEAD is a commit for the issue with no `tests`/`gate` line | 4.3 |
| the worktree is dirty and `report.done.md` exists | 4.2 |
| `handoff/<id>/report.md` exists | 3 (handback) |
| otherwise | 3, replacement agent |

A replacement agent (step 3) takes the route from the last `orchestrate:` line.

## 1. Plan the batch

1. **Scope.** Parallel by default. The issues the user named, a parent's ready children, or for "keep going" `prep next [--under <parent>]` until none is ready. "The next issue" means one. Read each with `prep show`; never judge from the title. Research issues: brief, agent on `model: sonnet`, `prep handback`; no commit, tests or check. Never offer to do an issue inline; do it inline only on an explicit request.
   **Consult:** "think hard about X" or "ask opus" is an opus agent whose answer you relay verbatim to the user. It does not change any route; only a model the user names does.
2. **Footprint.** The files and directories each issue will likely touch: those its context names, plus one `grep -l` for named symbols. Issues with overlapping footprints or a dependency queue behind the earlier one until it merges; the rest run in parallel, at most 4 implementers at once. The footprint only avoids conflict rework; safety comes from rebase, tests and `--ff-only`.
3. **Route** (`prep knowledge find routing` first; a matching finding wins). A failed round costs a test run, a checker, rework and your own turns, usually more than the price gap, so pick the model likely to pass the first check. First match wins:
   - **haiku**: you could write the diff from the brief: files and change named, mechanical, ≤ 2 files, a pattern or test to copy.
   - **opus**: subtle semantics (concurrency, ordering, crash/retry, state machines, security, cross-module contracts); an open design choice or ambiguity in the brief; > ~5 files; logic changes with no tests near the changed code.
   - **sonnet**: everything else, and whenever unsure.
   Checker: sonnet; haiku for doc-only changes; never the implementer agent. User overrides win.
4. **Test plan.** Note the full suite's command (AGENTS.md or CLAUDE.md, else the brief) and cost (docs, or time the first run). Cheap (≲ 2 min): every `C` gets the full suite before merge. Expensive: `C` gets the full suite before merge only if it is risky (routed opus for subtle semantics, shared or test infrastructure, or targeted tests cannot reach the change); otherwise targeted tests (lint, typecheck, build, the tests of the changed files) before merge and a batch gate after (6.3). After a rebase, only targeted tests run again.
5. Show one table: id, title, lane or queued behind, implementer + reason, checker, test plan. Then start; the user interrupts to override.

## 2. Prepare (when a lane starts, not at planning)

```
prep claim <id>
prep brief <id> --out
git worktree add -q ../<repo>-wt/<s> -b impl/<s> main     # <s>: short id suffix
```
Create worktrees from local main yourself; Agent `isolation: "worktree"` starts from origin/main.

Direct mode: only `prep claim <id>` and `prep brief <id> --out`. Require a clean tree (`git status --short` empty, ignoring `.prep`); if not, ask the user to commit or stash, or fall back to a worktree. `B` = `git rev-parse HEAD` now; log it in the `orchestrate:` line.

## 3. Implement

Start all ready lanes in one message: background Agent, routed `model`, no isolation. Log the `orchestrate:` line.

> Work only in the git worktree at `<wt>`; never edit `<main checkout>`. Read `<abs path>/.prep/local/handoff/<id>/brief.md` and follow it exactly. It tells you where to write your report. Do not commit. Run only the tests for the code you touch; the orchestrator runs the full suite. Stop all background work before you answer.

A **replacement agent** gets this prompt plus: "The worktree holds a previous attempt at `<HEAD>`; open findings: … Continue it."

When it reports: `prep handback <id>`, read the imported decisions and findings. A deviation from the brief or a requirement conflict that is the user's call goes to the user.

## 4. Commit and test

1. `TaskStop` the implementer (it may still have background work).
2. `git -C <wt> add -A && git -C <wt> commit` (message names the issue, ends with the attribution lines from your context). If main moved, `git -C <wt> rebase main`. `C` = `HEAD`, `B` = `git merge-base main C`.
3. Run the test plan's step for `C` in one Bash call, tail only: full suite → `gate <C> covers <C>` line; targeted → `tests <C>` line.
4. On failure: send the tail to the same implementer (SendMessage). Ask for a new report.md with a Summary and only the decisions and findings that are new or changed since its last report. Continue at the handback in step 3.

**Rebase conflict:** `git -C <wt> rebase --abort`, then `git -C <wt> merge --no-commit main`. Send the conflicted files to the same implementer, then continue at 4.1; your commit becomes `C`.

## 5. Check

1. `prep brief <id> --check --out`. Then `git -C <wt> reset --hard <C> && git -C <wt> clean -fd`.
2. Background Agent (checker model, no isolation):

> Work only in the git worktree at `<wt>`, at commit `<C>`; never edit `<main checkout>`. The change under review is `git diff <B>..<C>`. Read `<abs path>/.prep/local/handoff/<id>/check-brief.md` and follow it exactly. Tests already run on `<C>`: `<result line>`. Cite that for deterministic criteria; do not run full suites. Run only targeted tests and mutations, each with a timeout. Under `## Criteria` write only the numbered verdicts, one per criterion, every time.

3. Verify tracker-only Definition of Done items (knowledge updates and the like) yourself.
4. Read the report.
   - **All criteria met and Problems empty:** go to 6.
   - **A criterion the checker could not verify (not a defect), or a full-suite gap the user accepts:** ask the user. If accepted, merge (6), then `prep criterion <id> --check <n>` and `prep complete <id> --commit <C> --note '<accepted by user: reason>'`.
   - **Otherwise:** `prep handback <id> --check`, then escalate (5.5) and run steps 3 to 5 again with the same checker and a fresh check brief.
5. **Escalate by failure kind.**
   - **Slip** (a missed case, an overlooked criterion, a skipped file or test): reset the worktree to `C`, send the findings to the same implementer with the 4.4 report rule.
   - **Capability** (clear brief, it tried, wrong approach or misread requirement), or any second failure: replacement agent one tier up (haiku → sonnet → opus). After opus, the user decides (fable is an option).

## Direct mode

Applies when the batch is one issue. Differences from the steps above:
- **3:** the implementer prompt says "Work only in `<main checkout>`" and nothing else changes. No parallel lanes, so no footprint check.
- **4.2:** commit on main; no rebase. `C` = `HEAD`, `B` is the HEAD recorded in step 2. Rebase conflicts cannot happen.
- **4.4 and 5.5 (slip):** no reset. Send the findings to the implementer; its fix is committed on top, the new `HEAD` is the new `C`; `B` stays. A capability escalation starts the replacement on the same tree after `git status --short` shows it clean (the previous attempt stays committed; the replacement continues on top).
- **5.1:** no reset (tree is already at `C`). Tell the checker to leave the tree clean; verify `git status --short` is empty before step 6.
- **6.1, 6.2, 6.4:** skipped (`C` is already on main, so go to 6.3; no worktree or branch to remove). Never reset main; a bad commit is fixed by a new commit.
- **6.3:** the full-suite gate on `C` is main's tip, so a passing `gate <C> covers <C>` completes the issue, and no separate batch gate is needed. With the expensive test plan, run the batch gate once after the check passes, before completing.

## 6. Merge and complete

1. If `C` is already an ancestor of main, go to 6.3. If main moved: `TaskStop` the checker, reset the worktree to `C`, rebase, new `C`, targeted tests for `git diff --name-only <B> <C>` (a clean rebase needs no new check).
2. In the main checkout: `git merge --ff-only <C>`.
3. **Complete when covered.** If `C` is covered, `prep handback <id> --check --commit <C>` completes the issue (do not run `prep complete`, except via 5.4). Otherwise the issue waits, with its worktree, until a passing gate covers it; then complete it. Run the **batch gate** (full suite on main's tip) when no implementer is running and nothing is left to merge, and before finishing. On failure: rerun the failing tests once (a pass means a flake: ask the user). Else run them at each uncovered merge, newest first, in a scratch `git worktree add --detach` you remove afterwards (a missing test counts as pass, the last covered commit as passing); the first merge where they pass is good, the one after it is the culprit. Reset the culprit's worktree to main and send the failure to its implementer (or a replacement); its fix goes through steps 4–6 with the full suite and completes that issue. Never reset main or bisect in the main checkout. If a handback fails, do not revert the merge: a rejected report goes back to the checker (never edit reports yourself), a stale issue to the user.
4. Log `route result`. `git worktree remove --force <wt>`, `git branch -D impl/<s>`.
5. When no issue is in flight or waiting for a gate: `prep check`, then commit the `.prep` changes in one commit.

## 7. Finish

- **Last child of a parent done:** run `prep guide <parent>`. Bring user-run criteria to the user, then check the criteria and run `prep complete <parent>`.
- **Routing lesson:** when a route proved wrong (a capability escalation, or a cheaper model would plainly have done), propose to the user one `prep finding --title 'routing: …' --scope <glob>`. Ask whether any other surprise should become a finding.
- Nothing is pushed unless a passing gate covers main's tip. Ask the user before the first push of a session.
- Report a few lines per issue: verdict, commit, tests and gate, route and result (rounds, tokens per model), anything unverified, decisions needed.
- Stop after the issues the user asked for.

## Interruptions

- **Agent stopped** by a rate limit or crash: SendMessage it to continue, same brief. If its id is lost, start a replacement on the last `orchestrate:` route.
- **User overrides a running lane's route:** `TaskStop`, replacement agent on the new route.
- **Agent claims:** never trust a claim that something passed; trust your test lines and the checker's evidence.
