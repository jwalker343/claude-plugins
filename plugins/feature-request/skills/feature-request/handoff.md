# Hand-off doc (large work only)

Put it at `docs/handoff/<kebab-name>.md`, or in the project's existing handoff/spec directory if it has one. Keep it high level: enough to steer a planner, **not a spec of how to build everything**. Aim for one page. Sections, in order:

- `# <Title> (hand-off)`
- `## Goal`: what the user wants and why, in their terms, with the motivating example if there was one.
- `## Decisions already made`: each choice plus rejected alternatives and why, so they aren't relitigated.
- `## Approach`: the shape of the solution: main pieces, how they fit, what existing code they reuse. Directional, not step-by-step. Leave file-by-file changes, test plans and ordering to the planner.
- `## Facts checked`: a short table of Fact | Where (`path:line`), with only the facts that shaped the direction.
- `## Open questions`: numbered, each with a recommendation.
- `## Constraints`: fail-closed behavior and rollback if it touches anything risky, things the builder must not do, and dependencies on or conflicts with other open work.
