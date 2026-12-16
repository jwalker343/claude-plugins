---
name: feature-request
description: Use when the user says "/feature-request", asks to turn an idea, bug or discussion into a feature request, "write it up in the todos", "hand this off", "add this to the todo list", "log this idea", or describes something they want built later rather than now
argument-hint: <short description of the feature>
---

# Write up a feature request for a planning agent

The output is **documentation only**: an entry in the project's todo file, and for large work a short hand-off doc. A fresh planning agent with none of this conversation will pick it up, do its own research and planning, and build it. Your job is to steer it in the right direction, not to plan for it. Don't change any code, config, data or services. Don't edit other entries unless the user asks (for example, to merge or update one), and don't commit unless asked.

The request is: $ARGUMENTS

If that is empty, use the idea from the conversation.

## Steps

1. **Settle what gets built.** After a quick look at the code (step 2 can come first), decide whether any answers would clearly change the feature.
   - **Ask** 1-3 questions when they steer the feature: its scope, who it's for, or a fork where the options lead to different features. Ask them **all at once, before writing**, with `AskUserQuestion` and 2-4 concrete options each. If it's a real design question, use `discuss:discuss` instead.
   - **Ask one question** when the request is empty or so vague that two readers would build different things.
   - **Don't ask** about anything the planner can settle from the code, about implementation choices, or about project standards. Apply the standards yourself.

   Write the answers into the entry as plain statements. Anything still unsettled goes under **Open** with your recommendation. Never decide it silently.
2. **Check facts, read-only.** Open the code the request touches and confirm what you're about to claim. Every claim about current behavior needs a `path:line` or a read-only command you ran this session. If you didn't see it, don't state it as fact. Orient with whatever the project already has (`CLAUDE.md`, `AGENTS.md`, a code map, `docs/`), but stop once you can steer the planner. The planner will do the deep read.
3. **Find the todo file and `WONTDO.md`.** Look for an existing todo file, case-insensitive: `docs/todo.md`, `docs/TODO.md`, `TODO.md`, `todo.md`, then a search for `todo*.md`. Use the first match and **follow its existing format** (headings, entry style, ordering). If none exists, create `docs/todo.md` with a `# Todo` heading and a `## Build` section.
   Then check for `WONTDO.md` next to the todo file or at the repo root. It lists ideas the user decided not to build. If the request matches one, say so and ask whether they've changed their mind before writing anything. If they have, remove it from `WONTDO.md` when you add the entry. Don't create `WONTDO.md` here.
4. **Pick the size.**
   - **Basic feature or bug (the default):** todo entry only.
   - **Large or complex:** also write a hand-off doc when any of these is true: it spans several subsystems, it needs phasing or sequencing, it has more than ~3 open questions, or the entry won't fit in one short paragraph. If unsure, write the todo entry only; the planner can ask.
5. **Write the todo entry.** Add it at the end of the best-fitting section (usually `## Build`; match the file's own sections, and use a later/backlog section if the user says it's low priority). If the file has its own entry format, use that. Otherwise use:

   ```markdown
   ### <Short imperative title>

   <2-5 sentences: what the user wants and why, as behavior, in their words where
   possible. If the user gave direction on approach ("keep it local", "no cloud calls"),
   or a project convention obviously applies, add it as a plain sentence here.>

   **Done when:** <one observable outcome>
   **Where to look:** <1-4 `path` or `path:line` pointers>
   **Open:** <only questions whose answer changes the feature, each with a recommendation>
   ```

   - Describe behavior, not implementation. Give at most a sentence or two of direction.
   - Quote the user's wording for names and labels.
   - Use only those three labelled lines, each optional, and leave out any that would be empty. Don't use sub-bullets.
   - For large work, keep the paragraph short and add `**Details:** [<file>](handoff/<file>)` (path relative to the todo file).
6. **Write the hand-off doc (large work only).** Put it at `docs/handoff/<kebab-name>.md`, or in the project's existing handoff/spec directory if it has one. Keep it high level: enough to steer a planner, **not a spec of how to build everything**. Aim for one page. Sections, in order:
   - `# <Title> (hand-off)`
   - `## Goal`: what the user wants and why, in their terms, with the motivating example if there was one.
   - `## Decisions already made (<today>)`: each choice plus rejected alternatives and why, so they aren't relitigated.
   - `## Approach`: the shape of the solution: main pieces, how they fit, what existing code they reuse. Directional, not step-by-step. Leave file-by-file changes, test plans and ordering to the planner.
   - `## Facts checked (<today>)`: a short table of Fact | Where (`path:line`), with only the facts that shaped the direction.
   - `## Open questions`: numbered, each with a recommendation.
   - `## Constraints`: fail-closed behavior and rollback if it touches anything risky, things the builder must not do, and dependencies on or conflicts with other open work.
7. **Reply to the user** with the entry's title and location (and the hand-off doc link, if any), the number of Open questions, and this start line:
   > Implement the "<title>" item in `<todo file>`. Start in plan mode, confirm the open items with me, then build it.

## Common mistakes

| Mistake | Fix |
|---|---|
| Entry says "option C" or "as discussed" | Spell the choice out; the planner never saw the discussion |
| Facts from memory | Re-check against the code this session, or leave them out |
| Entry written as labelled bullets | Write a short paragraph; only Done when / Where to look / Open are labelled lines |
| Asked about something the code or project standards answer | Settle it yourself; ask only what changes the feature |
| Undecided item stated as settled | Move it to Open with a recommendation |
| Hand-off doc for a small feature | Put it in the todo entry; the planner handles the rest |
| Hand-off doc with implementation steps, test plan, file-by-file changes | Cut it. Steer with goal, decisions, direction and pointers, then stop |
| Created a second todo file, or re-added a `WONTDO.md` idea without asking | Search for existing files first and match their format |
| Started implementing "while you're in there" | Stop at the docs; the planning agent builds it |
