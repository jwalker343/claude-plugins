---
name: suggest-feature
description: Suggest new feature ideas fitted to the user's taste, learned fresh each run from what they accepted (the todo file) and turned down (WONTDO.md), then file their picks and passes. Use when the user asks for feature ideas, "suggest features" or "what should we build next".
argument-hint: "[how many, default 10] [optional focus area]"
---

# Suggest features from the user's track record

The user's taste lives in two files that grow as they choose: the todo file (accepted) and
`WONTDO.md` (turned down). On a first run neither may exist; this run's choices create them.
Rebuild the profile from the files every run. Never save it anywhere (skill, memory, docs) or
reuse one from an earlier run.

Arguments: $ARGUMENTS. A number is how many ideas (default 10); other words are a focus area.

## 1. Read the evidence

Find the files with the same lookup as `feature-request`: the first case-insensitive match of
`docs/todo.md`, `todo.md`, then `todo*.md`; `WONTDO.md` in the same places. Read before
forming any view:

- **Todo file.** Signal strength follows the file's own sections and markers: done (checked,
  struck through, done section) > in progress > open > later/backlog (weak; fine to build on,
  don't lean on it). Scope notes inside entries ("considered and dropped", "X only", "not Y")
  are among the strongest signals.
- **`WONTDO.md`.** Ideas seen and rejected. Weigh stated reasons most.
- **Context, for what counts as new** (not taste): `README.md`, `CLAUDE.md`/`AGENTS.md`,
  design docs, a skim of the source tree, and `git log --oneline -30` (done entries are often
  deleted from the todo file, so commits show what was built).

**First run** (neither file exists): skip step 2. Base ideas on what the project is, who uses
it and visible gaps; make every idea exploratory and spread them across areas so each pick or
pass teaches the most. Tell the user this run starts their lists. **Thin evidence** (one file,
or under ~5 entries total): build the profile anyway and say it's thin.

## 2. Build the profile

Find the dimensions that separate accepted from rejected ideas, derived from the evidence, not
a fixed list. Typical ones: who it serves, control vs automation, setup vs daily use,
reliability vs convenience, compliance or security, scope size, which areas get investment,
and how the user trims ideas. For each pattern, count supporting and contrary entries. One
entry is a hint, not a rule; where the lists conflict, say so rather than pick a side. Note
gaps: areas the user hasn't been shown yet.

## 3. Generate ideas

About 75% fit the profile (extend accepted directions, build on done or open entries, fill a
hole one leaves); about 25% explore gaps, never areas the user clearly rejected. Each idea:

- Doesn't duplicate a todo entry (any section), a `WONTDO.md` entry or built code (grep when
  unsure). A close variant of a rejected idea is a duplicate unless it changes the rejected
  part; then say what changed.
- Is 1–2 sentences of user-visible behaviour, not implementation.
- Has a short **why you** naming its evidence ("extends *Export to CSV*; you've accepted every
  export feature"), or says it's exploratory and names the gap. Name related entries by title,
  or ID if the file uses IDs.

## 4. Present

1. **What I read from your lists:** 4–8 bullets, each pattern with its evidence (entry titles)
   and strength, conflicts flagged. Make it concrete; this is how the user corrects a wrong
   read. First run: 2–4 bullets on what you read from the project.
2. **Ideas**, numbered, grouped by area, exploratory ones marked.
3. Ask which to add to the todo file, which to `WONTDO.md`, and what to trim or merge, e.g.
   `add 1, 4; won't do 2; 5 but only X`. Unmentioned ideas are left unrecorded.

## 5. Record the choices

- **Accepted:** load the `feature-request` skill once and follow it for each idea; it owns the
  entry's format and location, and creates the todo file if needed. Give it the idea as
  accepted, any priority, and for trimmed ideas what was dropped, so the entry records it (that
  is evidence for later runs). Ask any questions it needs for all ideas in one batch, and
  replace its per-entry reply with the single reply below.
- **Turned down:** append to `WONTDO.md` in its format, else `### Title` plus 1–3 sentences.
  Add **Why not:** only if the user gave a reason. Create the file if missing, next to the todo
  file (else in `docs/`), with a `# Won't do` heading.
- **Changed mind:** to revive a rejected entry, hand it to `feature-request` (it removes the
  `WONTDO.md` entry); to reject an accepted one, move it from the todo file to `WONTDO.md`.

Reply once with the titles added to each file. Don't commit unless asked, and don't plan or
build any feature.
