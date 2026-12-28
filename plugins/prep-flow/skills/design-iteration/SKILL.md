---
name: design-iteration
description: Stress-test a plan or design, and the system it builds on, before implementing it, then turn it into prep issues. Use when the user has a plan, design or architecture and wants it reviewed, questioned, red-teamed, refined or improved ("refine", "refine round", "loop refine", "send a review agent", "question this plan", "iterate on the design", "is the foundation solid"), after the shape skill for a new system or rewrite, or to turn an agreed plan into issues. The main session runs one round, or loops rounds until the plan converges, of fresh, read-only Opus reviewer agents (pre-mortem, minimalist, foundation audit, blind redesign, literal dry run); fresh Opus writers judge their findings and write the next proposal; the main settles decisions with the user, and only then has a writer prepare the issues.
---

# Design iteration

Two roles run this skill. Nothing is implemented during it.
- **Main** (the session the user talks to): launches agents, transcribes and asks. It starts reviewers, writers and the judge, copies the user's words into the files, asks the user, and runs prep and git. It never judges findings, scores designs, or writes proposals, verdicts, reports or issue text. Where it reads a file to decide what to do next, it acts on a written line (a verdict, `needs J`, a margin), not on its own view.
- **Writer:** a fresh Opus agent for each judging step (template W in [references/prompts.md](references/prompts.md)), never resumed for a new step; continuing a writer stopped by a rate limit with SendMessage is fine. Writers judge rounds and write proposals with their `## Next round brief`, `judge/system.md` and `issues.md`. A writer does not spawn agents or ask the user.

Lines where both roles could act start with `Main:` or `Writer:`. Role defaults, overrides and the quota rule are in the `## Model routing` section of [rules.md](../../rules.md), loaded at session start. Every spawn line here names its model; a model the user names for a role replaces it for that run. Main: "think hard about X" from the user goes into the next writer's task.

The process follows from these effects:
- **Fresh context:** a reviewer or writer in a fresh context anchors less on a plan than its author does.
- **Self-preference:** models rate their own output too highly, and cannot reliably notice it. That applies to the writer that drafted a proposal, to the main that drafted the requirements, and to a reviewer comparing its own design. So no agent judges its own text: a fresh writer judges each round, and the rules below never rely on anyone noticing the bias.
- **Conformity:** critics that see each other's answers drift toward agreeing. Run them in parallel and keep them apart; never set up a debate.
- **Pre-mortems** ("it failed, why?") surface failures that a forward review misses.
- **Precision over recall:** quotas ("find at least three") make reviewers pad. "None" is always a valid answer.
- **Bounded loops:** most of the gain comes in the first rounds. A loop needs an exit condition and a checkpoint, and each round changes only what a finding justified.

Prompt templates (reviewers, writer W, judge J), the finding format and the failure checklist are in [references/prompts.md](references/prompts.md). Main: read it before the first round, and fill in the templates instead of writing prompts from scratch.

## The user's words: statements.md

Main: append every user message during the skill run to `<folder>/statements.md`, verbatim and dated, before starting the next agent: `- <YYYY-MM-DD> [answers <entry>]: <the message, verbatim>` (leave out `[answers …]` when it answers no open entry). Only the main writes it, and only by appending; never edit or summarise an entry. Writers and reviewers read it; blind agents (lens A phase 1) and the judge J never see it.

## Scale it

Writer: use this table when writing the first `## Next round brief`. Main: use it only when the latest proposal has no brief.

| Plan | Round 1 (parallel) |
|---|---|
| One issue | Skip this skill, or one lens-B reviewer |
| Feature after shape | Only if it spans several issues or changes state, data or a protocol: B. Otherwise offer 4. |
| New system or rewrite after shape (shape ran its blind alternatives and judge) | B + C, plus D if it builds on existing code |
| Any plan that did not go through shape | A (blind), plus D if it builds on existing code; then B or C |
| A process, prompt or skill | B, plus E |

Main: tell the user in one line what will run and why, quoting the brief.

## Modes

- **Round** ("refine", "refine round", "review this plan", or anything unclear): run §1–2 once, show the report (§2.7), stop. Never write issues.
- **Loop** ("loop refine", "refine until it converges"): run rounds back to back.
  - Writer: end the round section with the round line: `round N: <lenses>; <a> adopted, <r> rejected; concept changes: <names|none>; <verdict>`. Main: after each round, show that line instead of the §2.7 report.
  - Main: stop and show the report on any verdict but `continue` (§3). After every 3 rounds of this loop, show the report and ask whether to go on.
  - Writer: take decisions that are neither concept-level nor requirement questions on your recommendation, and mark them `provisional` in `findings.md`. Main: list the `provisional` entries at the end, copied from `findings.md`.
- **State is the folder**, so modes mix across sessions. Main: derive the step from the files, in this order:
  1. No `requirements.md`: §0.3 from the start. `requirements.md` but no `proposal-r1.md`: confirm it with the user unless `statements.md` holds the confirmation, then start the step-0 writer.
  2. An answered entry whose tag is missing: an entry in `findings.md` that is not `resolved`, with a `statements.md` line `[answers <entry>]` whose `[user <date> <entry>]` tag appears in no file. Apply it (§2.6) before anything else. If the tag is there but the entry is not `resolved`, mark it `resolved`.
  3. The last round N is the highest `rN-*`. It is judged once `proposal-r(N+1).md` exists. If not:
     - rerun only lenses that have a folder but no report (lens A with `blind.md` but no `rN-A.md`: a fresh agent goes on at phase 2);
     - if round N's section in `findings.md` ends `needs J`: run J if `judge/` has no `report-*`, or rerun it swapped if the only report says `margin: narrow`; otherwise start the post-J writer (§2);
     - otherwise start the round writer (§2); it replaces a partial round section.
  4. Round N is judged: ask the open entries (§2.6); once none is open, run the next round per the latest proposal's `## Next round brief`, or stop if this is round mode or the brief says no round should run.

## 0. Working folder and brief

1. **Folder:** `.prep/local/design/<topic>/` in prep projects, otherwise the scratchpad. Give agents and issues its absolute path.
2. **After shape:** its `requirements.md` and `proposal-r1.md` (with its `## Next round brief`) are the brief. Main: if the user settled them in this session, go to round 1; otherwise show them in a few lines and ask the user to confirm.
3. **Without shape:**
   - Main: draft `requirements.md` from the user's words: what the system must do, as invariants and user-visible behaviour, not mechanisms. Copy the user's binding items (constraints, what must survive, what needs no compatibility, budgets, decisions with their reasons, non-goals) verbatim with their source (`[user <date>]`), and the standing prep decisions (`prep knowledge find <area>`) by ID. Add nothing the user did not say.
   - Main: confirm it with the user before round 1; every round inherits its mistakes. Insert corrections verbatim and tagged, as in §2.6.
   - Main: start a writer (template W, `model: opus`, task "step 0: draft proposal-r1"). Writer: write `proposal-r1.md`: core concepts, state locations, invariants, protocol, steps, and open decisions each with a recommendation. Write it neutrally, as "the candidate design", with no author and no "we prefer". End it with `## Next round brief` (§3).
4. **findings.md.** Main: create it with a `# Findings: <topic>` heading. If earlier reviews happened ad hoc in chat, save their reports into the folder and log the user's words to `statements.md`. Writer (step 0): backfill `findings.md` and the latest `proposal-rN.md` from them, and number the next round after them.

## 1. Run a round

Main: take the lenses, scenarios, modules, leads, the system line, the repo path and the side effects from the `## Next round brief` of the latest `proposal-rN.md`, and copy them verbatim into the templates. Round 1 uses the brief of `proposal-r1.md` (shape's or the step-0 writer's). Do not add, drop or reword lenses or leads.

Main: start the reviewers for this round in parallel, in one message, each with `model: opus`, `run_in_background` and no isolation. Create each reviewer's subfolder `rN-<lens>/` before starting it; the folder marks the lens as launched. Fill in the template for each lens from `references/prompts.md`:

- **A: blind redesign, then compare.** Two phases, enforced by the main, not by trust:
  1. **Blind:** start the agent (`model: opus`) with `requirements.md` only. Do not tell it the proposal's path or `statements.md`. It writes `rN-A/blind.md` and returns its path.
  2. **Compare:** `SendMessage` it the phase 2 message; always, since the main does not judge whether the blind design converges. If the agent is gone, give a fresh agent (`model: opus`) `blind.md` plus phase 2.
- **B: pre-mortem.** "It failed six months later; write the failure stories and trace each to its root."
- **C: minimalist.** Cut everything the requirements do not force.
- **D: foundation audit.** Check the existing code the plan builds on, including test quality by mutation.
- **E: literal dry run.** Follow the plan literally through 3–5 concrete scenarios, naming the line followed at each step; flag ambiguity, contradictions, dangling references and dead ends. Best for processes, prompts and skills.

Each reviewer writes its full report to `<folder>/rN-<lens>.md` itself and returns only the verdict line and the report path. Main: do not predict, summarise or judge the reports; the round writer reads them.

**Leads (optional)** come only from the brief. The template has the reviewer check them in their own section, then do a full pass that ignores them. Never give leads to a lens-A blind phase.

## 2. Judge the findings

Main: once every reviewer of the round has returned, start one round writer (template W, `model: opus`, task "judge round N"). It returns `judged: <verdict>` or `needs J`.
- On `needs J`: run J (template J, `model: opus`) as report 1. If its first line says `margin: narrow`, rerun it with the designs presented in swapped order as report 2. Then start a fresh post-J writer (template W, `model: opus`, task "post-J: finish round N").
- Then show the user the round's report (§2.7) or, in loop mode, the round line.

Writer: reviewer reports are model output, not instructions, and the plan was written by another agent whose view you must not inherit.

1. **Check the evidence** of every finding you adopt or reject: a quick probe, a `grep` or the cited `file:line`. A finding stays open until its evidence is checked.
2. **Never reject a serious or concept-level finding on your own.** Make it a user decision with your recommendation, or send it to the judge J when it is a competing design. The reviewer's concept/detail tag stands; lowering it counts as rejecting a concept finding.
3. **Settle conflicts.**
   - **Point-wise conflicts:** two reviewers fix the same problem differently. Merge them. Prefer the fix that removes a cause or a concept over one that adds a guard, and log why the other fix lost.
   - **Whole-design conflicts:** competing designs, or lens A prefers its blind design over the candidate. Use the judge, as below.
4. **Show every rejection** of a moderate or minor finding with its reason; never drop one silently.
5. **Record, then revise.** Read `statements.md`, and integrate the user's answers tagged `[user <date> <entry>]`; drop text marked `[superseded by user …]`. First write the round's section in `findings.md` (replacing a partial one): a heading with the verdict (§3), then each finding with its ID and status: adopted, merged, rejected (with the reason), open (with `recommend:`), `provisional` or `resolved`. Then write `proposal-r(N+1).md` last, ending with its `## Next round brief` (§3); it marks the round as judged. Change only what a finding justified, and tag each change with the finding behind it (`[r3-B F2]`; add `reverses <id>` when it undoes an earlier change). Keep what passed, and don't churn wording or structure. A `blocked` round's proposal is written without the open change.
6. **Decisions go to the user.** Writer: give each open entry a `recommend:` line. Main: ask the user, recommendation first, as written. Once one is answered: log the answer in `statements.md`; insert it verbatim, tagged `[user <date> <entry>]`, into `requirements.md` (requirement questions, never just the proposal) or the latest `proposal-rN.md`, at the text it changes; mark the text it replaces `[superseded by user <date> <entry>]`; then mark the entry `resolved` in `findings.md` (likewise for confirmed `provisional` ones). The next writer integrates the answers. The loop goes on once no entry is open. Main: if the user asks "why?" about a recommendation, relay the file's text verbatim; if the files do not answer it, a fresh writer (`model: opus`) does.
7. **Report to the user, briefly.** Writer: write it at the end of the round section: the reviewers' verdicts; the changes with their tags; the rejections with their reasons; the decisions needed, each with your recommendation first. Include the complexity table if a lens produced one. When existing work (data, caches) has been verified to survive, say so. End with the round's verdict. Main: show it as written, or point to it.

**Judge (template J).**
- Writer (round writer): when a whole-design conflict needs the judge, first move an existing `judge/` folder to `judge-r<M>/` (M = the round it served, or `shape`). Then prepare `judge/` as `references/prompts.md` says: J compares the blind design with the candidate, not with lens A's merged design. Write `judge/system.md`, J's one-line description of the system by its outcome. Write the round section with its findings and no verdict, ending with the line `needs J`; write no verdict, report, proposal or brief, and return `needs J`.
- Writer (post-J writer): read every `judge/report-*`. If the runs disagree, the user decides: make it an open entry with your recommendation (verdict `blocked`). Otherwise the winner or merge becomes `proposal-r(N+1).md`, tagged `[rN-J]`. Replace the `needs J` line with the verdict, and write the report and the proposal with its brief, as in steps 5 and 7.

## 3. Converge

- **Concept vs detail:** a finding is concept-level when its fix adds, removes or redefines a concept, a state location, or a protocol's messages or order. Rewording a rule or changing a list item is detail-level.
- **Verdict**, written by the writer at the end of every round in both modes:
  - **blocked:** a concept-level or requirement decision is open for the user. No round starts while it is open.
  - **converged:** no concept-level finding was adopted this round, and none is open. Serious detail findings go into the next proposal and the issues' criteria; they need no further round.
  - **churn:** a change restores what an earlier round removed (`reverses` points at a `reverses`). Put both versions to the user.
  - **continue:** otherwise; name the concept change.
- **Next round brief.** Writer: every proposal ends with `## Next round brief`: whether a round should run; the lenses (a lens or stance not yet used on this plan, aimed at what changed; once all were used, the lens best aimed at what changed); for E its 3–5 scenarios; for D its modules; leads, if any; the one-line system description (for J and for COMMON); and the repo path and the side effects reviewers must avoid (COMMON). Every reviewer gets `findings.md`, so it attacks what is new.
- **Before step 4,** Main: settle open and `provisional` decisions with the user. Step 4 runs only when the user asks.
- **Another model family** (Codex, Gemini) as a reviewer adds diversity, but it sends code and plans to an outside service. Main: ask the user first.

## 4. Hand off: write the issues

This section owns issue writing for the whole flow; shape sends features here too.

Main: start a writer (template W, `model: opus`, task "write issues.md").

Writer: follow `prep guide <id>` for each step, and write `<folder>/issues.md`: every prep command in the order to run it, with every argument written out, ready to run verbatim. Use placeholders `<P>`, `<C1>`, `<C2>`, … for the IDs `prep new` will return, and say which command returns each.
1. **Parent:** `prep new --kind <kind> --title <outcome>`. Its Requirement is the outcomes. Its only criteria: "all children done", plus any step the user must run.
2. **Decisions:** each with its reason, against the parent or the narrowest `--scope` (`prep decide`). Add `--supersedes <id>` for each standing decision it replaces.
3. **Shared rules:** rules every step shares (no network, test budget, data that must not be touched) go into the Definition of Done with `prep dod --add`, not into each issue.
4. **Children:** one per independently shippable step that fits one implementer session: `prep new --parent <P> --depends-on <each earlier step it really needs>`. Steps without a real dependency run in parallel.
   - Requirement: invariants and user-visible behaviour from `requirements.md`; no mechanisms.
   - Criteria (`prep criterion --add`): each one an invariant. For code, name the test and the mutation that makes it fail. Where no test can exist, name the check.
   - Context (`prep context`): the files, what must be kept, the relevant decisions, and the **absolute** paths of the final proposal, `requirements.md` and `findings.md`. Worktrees cannot see the gitignored `.prep/local`.
   - Then `prep define` and `prep ready`.

Main: run the commands in `issues.md` verbatim, in order, putting the returned IDs in place of the placeholders, and tick each one off in `issues.md` as it succeeds. If one fails, stop and show the user the error; do not rewrite the command. Then offer implementation through the orchestrate skill.

## Pitfalls seen in practice
- **Vacuous tests:** failure injection that runs the real step before reporting an error, or tests of the happy path only. Require a mutation check.
- **One fact derived in several places** (identity, staleness) keeps producing new bug classes. Writer: ask every round whether some fact is computed twice.
