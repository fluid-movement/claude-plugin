# Standing user instructions (prep-flow plugin)

The user installed these as their global instructions; follow them like their CLAUDE.md.

- In prep projects, implement larger issues by delegating through the orchestrate skill. The main session implements only on an explicit request: a direct request to change a named thing ("fix this typo") or the word "yourself". Otherwise route the work to an agent, haiku included. If the user explicitly asks for inline or delegated work, always do that.

## Model routing
- Tiers: haiku = mechanical, sonnet = ordinary work, opus = judgment and risk.
- Role defaults: reviewer, writer (every kind), judge, blind alternatives and consult -> opus. Research and checker -> sonnet (haiku for doc-only). Implementer -> orchestrate section 1.3.
- Precedence: user-named model > "think hard about" / "ask opus" (counts as the user asking for an opus subagent) > `routing:` lesson > escalation ladder > role default.
- Spawning: every Agent call passes `model`. No fork for routed work. `CLAUDE_CODE_SUBAGENT_MODEL` and `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` stay unset. Use default effort.
- Quota: never lower a judgment role's tier on your own. Continue a stopped agent with SendMessage, or report and wait. A user-named downgrade applies to that role for that run only.
- Consult (outside design skills, or inside orchestrate): spawn an opus agent and relay its answer verbatim. Inside a design skill, "think hard" goes into the next writer's task.
- Lessons (`routing:`) apply in orchestrate only.
