---
name: feature-request
description: Use when the user asks to turn an idea, bug or discussion into a feature request, "write it up in the todos", "hand this off", "add this to the todo list", or add an item to TODO.md / todo.md
---

# Write up a feature request for a planning agent

The output is **documentation only**: an entry in the project's todo file, and for large work a short hand-off doc. A fresh planning agent with none of this conversation will pick it up, do its own research and planning, and build it. Your job is to steer it in the right direction, not to plan for it. Don't change any code, config, data or services.

## Steps

1. **Settle the decisions first.** If the conversation hasn't decided the approach, ask 1-3 questions (or use `discuss:discuss` if it's a real design question) before writing. Anything still undecided goes under **Open decisions** with your recommendation. Never decide it silently.
2. **Check facts, read-only.** Open the code the request touches and confirm what you're about to claim. Every claim about current behavior needs a `path:line` or a read-only command you ran this session. If you didn't see it, don't state it as fact. Orient with whatever the project already has (`CLAUDE.md`, `AGENTS.md`, a code map, `docs/`), but don't go beyond what steers the planner: the planner will do the deep read.
3. **Find the todo file.** Look for an existing one, case-insensitive: `docs/todo.md`, `docs/TODO.md`, `TODO.md`, `todo.md`, then a search for `todo*.md`. Use the first match and **follow its existing format** (headings, checkbox style, ordering). If none exists, create `docs/todo.md` with a `# Todo` heading and a `## Build` section.
4. **Pick the size.**
   - **Basic feature or bug (the default):** todo entry only.
   - **Large or complex:** also a hand-off doc, when any of these is true: it spans several subsystems, it needs phasing or sequencing, it has more than ~3 open decisions, or the entry won't fit in about 6 lines. If unsure, use the todo entry only; the planner can ask.
5. **Write the todo entry.** Under the best-fitting section (usually `## Build`; match the file's own sections). Use the file's format; if it has none, use:

   ```markdown
   - [ ] **<Short name>.** <Problem and the chosen approach in 1-3 sentences.>
     - Decided: <choices made with the user, plus rejected alternatives only if likely to be relitigated>
     - Start at: <`path:line` pointers to the code to touch or reuse>
     - Open: <questions the planner must confirm with the user, each with your recommendation>
     - Constraints: <hard limits specific to this feature, if any>
     (added <YYYY-MM-DD>)
   ```

   Drop any sub-bullet that has nothing to say. Quote the user's wording for names and labels. If you wrote a hand-off doc, replace the details with one line: `Details: [<file>](handoff/<file>)` (path relative to the todo file).
6. **Write the hand-off doc (large work only).** `docs/handoff/<kebab-name>.md`, or the project's existing handoff/spec directory if it has one. High level: enough to steer a planner, **not a spec of how to build everything**. Aim for one page. Sections, in order:
   - `# <Title> (hand-off)`
   - `## Goal`: what the user wants and why, in their terms, with the motivating example if there was one.
   - `## Decisions already made (<today>)`: each choice plus rejected alternatives and why, so they aren't relitigated.
   - `## Approach`: the shape of the solution: main pieces, how they fit, what existing code they reuse. Directional, not step-by-step. Leave file-by-file changes, test plans and ordering to the planner.
   - `## Facts checked (<today>)`: short table of Fact | Where (`path:line`), only the facts that shaped the direction.
   - `## Open decisions`: numbered, each with a recommendation.
   - `## Constraints`: fail-closed behavior and rollback if it touches anything risky, things the builder must not do, dependencies on or conflicts with other open work.
7. **Reply to the user** with the todo entry's location (and the hand-off doc link, if any), the open-decision count, and this start line:
   > Implement the "<Short name>" item in `<todo file>`. Start in plan mode, confirm the open items with me, then build it.

## Common mistakes

| Mistake | Fix |
|---|---|
| Entry says "option C" or "as discussed" | Spell the choice out; the planner never saw the discussion |
| Facts from memory | Re-check against the code this session, or leave them out |
| Hand-off doc for a small feature | Put it in the todo entry; the planner handles the rest |
| Hand-off doc with implementation steps, test plan, file-by-file changes | Cut it. Steer with goal, decisions, direction and pointers, then stop |
| Undecided item written as a decision | Move it to Open with a recommendation |
| Created a second todo file | Search for an existing one first and match its format |
| Started implementing "while you're in there" | Stop at the docs; the planning agent builds it |
