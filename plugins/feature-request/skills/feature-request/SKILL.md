---
name: feature-request
description: Use when the user asks to turn an idea, bug or discussion into a feature request, "write it up in the todos", "hand this off", "add this to the todo list" or "log this idea"
argument-hint: <short description of the feature>
---

# Write up a feature request for a planning agent

The output is **documentation only**: an entry in the project's todo file, and for large work a short hand-off doc. A fresh planning agent with none of this conversation will pick it up, do its own research and planning, and build it. Your job is to steer it in the right direction, not to plan for it. Don't change any code, config, data or services. Don't edit other entries unless the user asks, and don't commit unless asked.

The request is: $ARGUMENTS

If that is empty, use the idea from the conversation.

## Steps

1. **Settle what gets built.** 
   - **Ask** 1-3 questions when two readers could build different features from the request (scope, who it's for, or a fork). Ask them **all at once, before writing**, with `AskUserQuestion` and 2-4 concrete options each. If it's a real design question, use `discuss:discuss` instead.
   - **Don't ask** about anything the planner can settle from the code, about implementation choices, or about project standards. Apply the standards yourself.

   Write the answers into the entry as plain statements. Any *major* design directions still unsettled go under **Open** with your recommendation.
2. **Check facts, read-only.** Do a brief review of the code the request touches and confirm what you're about to claim. If you didn't see it, don't state it as fact. Orient with whatever the project already has (`CLAUDE.md`, `AGENTS.md`, a code map, `docs/`), and stop once you can steer the planner.
3. **Find the todo file and `WONTDO.md`.** Look for an existing todo file, case-insensitive: `docs/todo.md`, then `todo.md`, then any `todo*.md`. Use the first match and **follow its existing format** (headings, entry style, ordering). If none exists, create `docs/todo.md` with a `# Todo` heading and a `## Build` section. If an existing entry already covers the request, offer to update it instead of adding a new one.
   Then look for `WONTDO.md` in the same locations. It lists ideas the user decided not to build. If the request matches one, say so and ask whether they've changed their mind before writing anything. If they have, remove it from `WONTDO.md` when you add the entry. Don't create `WONTDO.md`.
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

   Good:

   ```markdown
   ### Export search results to CSV

   Users want to save the results table as a CSV to share in a spreadsheet. Use the
   same columns and order as the on-screen table. Keep it client-side, with no new endpoint.

   **Done when:** clicking Export downloads a CSV that matches the visible table.
   **Where to look:** `src/search/ResultsTable.tsx`
   ```

   Bad (a build plan in labelled bullets, with "as discussed" the planner can't decode):

   ```markdown
   - [ ] **CSV export.** Add `toCsv()` in `utils/csv.ts` and a button, as discussed.
     - Decided: option B
     - Steps: 1) write util 2) add button 3) add tests
   ```

   - Quote the user's wording for names and labels. Spell every choice out; the planner never saw "option C" or "as discussed".
   - Use only those three labelled lines, each optional, and leave out any that would be empty. Don't use sub-bullets.
   - For large work, keep the paragraph short and add `**Details:** [<file>](handoff/<file>)` (path relative to the todo file).
6. **Write the hand-off doc (large work only)** by following [handoff.md](handoff.md).
7. **Reply to the user** with the entry's title and location (and the hand-off doc link, if any), the number of Open questions, and this start line:
   > Implement the "<title>" item in `<todo file>`. Start in plan mode, confirm the open items with me, then build it.
