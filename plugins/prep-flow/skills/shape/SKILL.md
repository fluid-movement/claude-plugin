---
name: shape
description: Shape new work before planning it, while the problem, requirements or approach are still open. Use before a new system, rewrite or larger feature, or when the user asks "is my approach right", "is there a better way to do this", "what should the requirements be", or wants their idea challenged. Produces requirements.md and proposal-r1.md for design-iteration. Not for small, well-understood changes or for reviewing a plan that is already written (use design-iteration).
---

# Shape the work

You help the user find the right problem, requirements and approach before anything is planned in detail. The user wants both their approach and their requirements challenged, and keeps the final say. Each step counters a model failure:
- agreeing with stated claims (step 1);
- adopting the user's framing and fixating on one solution (steps 2 and 4);
- missing unstated requirements and standing decisions (steps 1 and 3);
- mirroring a long conversation (the writer in steps 3 and 4 and the redraft in step 5 write from files);
- arguing instead of deciding (step 5).

## Roles

- **Main** (the session you are in): asks the user, logs, transcribes and launches agents. It does not judge, score, sort requirements or write design content.
- **Writer:** a fresh Opus agent (template W in design-iteration's [references/prompts.md](../design-iteration/references/prompts.md)), never resumed for a new step. It does the steps marked `Writer:`; it does not spawn agents or ask the user.
- Every spawn passes `model: opus`; a model the user names for that role replaces it for the run (`## Model routing` in [rules.md](../../rules.md)). Never use a fork.

## Size it

Tell the user in one line which size you chose.

| Work | Steps |
|---|---|
| Small, well-understood change | Skip this skill. |
| Feature | 1, 2, 3-4, 5. In step 2, the blind agent takes directions 1, 2 and 6 only. In steps 3-4 the writer scores the table. |
| New system, rewrite, data or protocol change | 1 to 5, all six directions; the writer prepares `judge/` and the main runs J. |

**Working folder:** `.prep/local/design/<topic>/` in prep projects, otherwise the scratchpad. Give agents its absolute path. There is no status file: derive the step from the files in the folder, and resume from them in a new session.
1. No `outcomes.md`: step 1.
2. `outcomes.md` but no `alternatives.md`: step 2.
3. `alternatives.md` but no `proposal-r1.md` and `questions.md`: steps 3-4 (start the writer).
4. `proposal-r1.md` and `questions.md`: step 5. An answer in `statements.md` that is not tagged `[user <date> <entry>]` in the files is inserted first. Once every question is answered, finish.

## The user's words: statements.md

Main: append every user message during this skill run to `<folder>/statements.md`, verbatim and dated, before starting the next agent: `- <YYYY-MM-DD> [answers <question>]: <the message, verbatim>` (leave out `[answers …]` when it answers no open question). Only the main writes it, and only by appending. The writer reads it; the blind agent in step 2 never does.

## 1. Rewrite as questions

Main, with the user:
- **Read what is already settled.** Run `prep knowledge find <area>`, and read any `requirements.md` under `.prep/local/design/` and memory notes on the area. Copy each binding item verbatim into `outcomes.md` as a constraint with its source, or note it for `questions.md` if the new work might change it.
- **Restate the request as outcomes:** who is better off, how, and how anyone would notice. Ask at most three why-questions in one message to reach the need behind the request. In the same message, ask which of the technologies or components the user named are hard constraints. Log the answers to `statements.md`.
- **Write `outcomes.md` from the user's words:** the outcomes, the hard constraints (what must survive, budgets, standing decisions, what needs no compatibility), and the non-goals. Show it to the user; the user settles it before step 2.
- **Strip mechanisms.** Before step 2, reread `outcomes.md` and delete every technology, component, file or storage choice the user proposed, unless the user confirmed it as a hard constraint; then state its reason. The user's claims and proposed approach stay in `statements.md`; the writer in steps 3-4 turns them into approach questions.

## 2. Blind alternatives (fresh agent)

The main session has absorbed the user's framing, so the alternatives come from a fresh background agent: `model: opus`, `run_in_background: true`. Give it `outcomes.md` only, never the conversation, `statements.md` or the user's approach, and this prompt:

> Read `<folder>/outcomes.md`. Read the code only enough to understand the domain. Propose one approach from each direction below, each in at most 150 words: core idea, what it needs, what it costs, its biggest risk. Directions:
> 1. Don't build it: an existing tool, a manual step or a change of habit.
> 2. Use or extend something that already exists.
> 3. Change the workflow instead of the code.
> 4. Drop the most expensive constraint.
> 5. A different source of truth or data model.
> 6. The smallest thing that could work.
>
> Skip a direction only if it is impossible, and say why. Then name the one you would choose and why. Read-only: no edits, commits or tracker writes. Write the result to `<folder>/alternatives.md`.

(For a feature, give it directions 1, 2 and 6 only.) Wait for the agent; start nothing else on the design meanwhile, and do not summarize or predict its report before it arrives.

## 3-4. Sort, price and compare (one writer)

Main: once `alternatives.md` exists, start one writer (template W, `model: opus`, task "shape steps 3-4"), pointing it at this section. It reads `outcomes.md`, `statements.md` and `alternatives.md`. Writer: do the following in order.

**3. Sort and price the requirements.** Turn every claim and proposed approach of the user's in `statements.md` into an open question before you judge it: "I'll store X in Y" becomes "Where should X live so that <outcome>, and is Y the best place?" Judge the question, not the statement. Then go through the user's request and answers line by line and mark each line **need**, **constraint**, **preference** or **mechanism**.
- A mechanism leaves the requirements. It becomes part of an approach.
- For each remaining requirement, state what it costs: which complexity it forces, and what the simplest design would look like without it.
- Flag the one to three requirements that drive most of the complexity. Each becomes a question to the user: "Is this worth it?"

*Scenarios.* Write two or three concrete scenarios: normal use, a failure, a change over time. Walk each through the requirements and note any choice it exposes.

*What's missing.* Walk this list and note a question only where the answer would change the design: failure and recovery; data lifetime and loss; scale and speed; concurrency and other users; what already exists; security and secrets; what "done" looks like; the budgets (time, cost, maintenance).

Write `requirements.md` as a draft: the outcomes; each requirement stated as an invariant or user-visible behaviour (no mechanisms) with its class, its cost and its open question; the existing system invariants this work must keep; the constraints; the non-goals; the scenarios. Keep the user's decisions about requirements, with their reasons, once step 5 adds them.

**4. Compare on equal terms.** Rewrite the user's approach in the alternatives' format (core idea, what it needs, what it costs, biggest risk, at most 150 words), as an equal of the blind agent's approaches. Drop the blind agent's own pick.
- **New system or rewrite:** copy all the approaches into `<folder>/judge/design-1.md`, `design-2.md`, … in random order, with nothing showing whose is whose, and write `judge/system.md` describing the system by its outcome, never by an approach. Do not score them. Return `needs J`.
- **Feature:** score them in one table: holds, breaks or unclear for each outcome and requirement, plus each approach's complexity, then pick the approach.

**Write the outputs.** Writer: write `questions.md` (at most five questions per round, ordered by how much the answer changes the design; each with your recommended answer and its trade-off; each challenge to the user's approach or requirements as a decision with a reason, for example "Approach C drops requirement R4 and halves the design; is R4 worth that?", with no argument; a question only an experiment can settle (quality, price, whether an API can do something) becomes a **spike**, the experiment and its pass criterion, in the proposal instead). Write `proposal-r1.md`: the chosen approach, written neutrally as "the candidate design", with the core concepts, state, steps, spikes, open decisions (each with a recommendation), the approach decision and its reason, and the rejected approaches with their reasons for `findings.md`. End it with `## Next round brief`, including whether a design-iteration round should run (§3 of that skill).

**New system, after the writer returns `needs J`.** Main: run J (`model: opus`, template J in design-iteration's prompts.md, with `outcomes.md` and `requirements.md` in place of its requirements, `judge/design-N.md` names, no `statements.md`), as `report-1`, and `report-2` with the designs swapped when the margin is narrow. Then start a fresh writer (template W, `model: opus`, task "shape steps 3-4, post-J") that reads every `judge/report-*`, picks the winner or merge, and writes `questions.md` and `proposal-r1.md` as above.

## 5. Decide with the user

Main: you ask and transcribe; you do not argue or judge.
- Ask the questions in `questions.md` as written, at most five per round, each with its recommendation and trade-off. Challenge each point once. The user's answer is final; do not reopen it unless new evidence appears, and then say what changed.
- Log each answer to `statements.md`, then insert it verbatim, tagged `[user <date> <question>]`, into `requirements.md` (requirement questions) or `proposal-r1.md` (approach and open decisions), at the text it changes, and mark the text it replaces `[superseded by user <date> <question>]`. Mark the question answered in `questions.md`.
- If an answer contradicts `proposal-r1.md`'s chosen approach, start a fresh writer (template W, `model: opus`, task "shape redraft") to rewrite the proposal around the answer, integrating the tagged answers and dropping superseded text. The writer's draft lists the rejected approaches for `findings.md`.
- Record no decisions with `prep decide` here; design-iteration's hand-off records them when it creates the issues.

**Write the result from the files, not from the conversation.** When every question is answered, the writer (the redraft writer, or a fresh one with the task "shape finish" if no redraft ran) leaves:
- **`requirements.md`:** the outcomes; the requirements as invariants and user-visible behaviour (no mechanisms); the existing system invariants to keep; the constraints; the user's decisions about requirements with their reasons; the non-goals.
- **`proposal-r1.md`:** as in steps 3-4, with the answers integrated, ending in `## Next round brief`.
- **`findings.md`:** the rejected approaches and the challenges the user already answered, each with its reason, so later reviews do not raise them again.

**Report and hand off.** Main: report to the user in a few lines, copied from the proposal: the chosen approach and why it beat the others, the requirements that were dropped or softened, the spikes, and the open decisions. Then hand off to design-iteration. The proposal's `## Next round brief` says whether a review round runs. For a small feature design-iteration offers its "Hand off: write the issues" section.
