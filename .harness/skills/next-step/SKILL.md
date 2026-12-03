---
name: next-step
description: Definir o próximo passo no fluxo de desenvolvimento Godot.
---

# Next Step — What Do I Do Next?

This skill is read-only — it reports findings but writes no files.

This skill figures out where the project is and tells you the one thing to do
next. The main path comes first: make a game (`/prototype`), change it after you
play it, then grow it into a project you keep building. The stages below, with
their design documents, agents, `team-*` pipelines and stage gates, are **studio
mode**, the path at `workflow` `standard` or `full`. It is **lightweight** — not a full
audit. For a full gap analysis, use `/project-stage-detect`.

## Live Project State

These are resolved before this skill runs. Use them as-is:

- **`project.stage`** from the config block is the authoritative phase for Step 2
  — it already applies the `project.yaml` → `production/stage.txt` fallback, and
  preserves values containing spaces (`Systems Design`).
- **`workflow`** from the config block is the tier for Steps 2 and 5 — do not re-read it.
- If no config block rendered, shell preprocessing is disabled; fall back to the
  defaults in `.claude/docs/config-resolution.md`.

## Step 1b: Find Skills Not in the Catalog

After reading the catalog, list `.claude/skills/*/SKILL.md` to get the full list
of installed skills. For each file, extract the `name:` field from its frontmatter.

Compare against the `command:` values in the catalog. Any skill whose name does
not appear as a catalog command is an **uncataloged skill** — still usable but not
part of the phase-gated workflow.

Collect these for the output in Step 7 — show them as a footer block:

```
### Also installed (not in workflow)
- `/skill-name` — [description from SKILL.md frontmatter]
- `/skill-name` — [description]
```

Only show this block if at least one uncataloged skill exists. Limit to the 10
most relevant based on the project's stage (QA skills in production, team
skills in production/polish, etc.).

## Step 3: Read Session Context

Read `production/session-state/active.md` if it exists — but only its STATUS
and CHECKPOINT blocks (schema: `.claude/docs/templates/session-state.md`); the
narrative below them can be long. Find the markers
(search `production/session-state/active.md` for `<!-- /?(STATUS|CHECKPOINT) -->`, with line numbers)
and read from the first to the last. A file with no markers predates the schema: read its
last `## Session Extract` block instead. Extract:
- What was most recently worked on
- Any in-progress tasks or open questions
- Current epic/feature/task from STATUS block (if present)

This tells you what the user just finished or is stuck on — use it to personalize
the output. It runs at every tier: at `minimal` it is the only read of the
checkpoint Step 4m relies on (a checkpoint saying "Next step: /story-done" means
the work is written). From here, `minimal` goes to **Step 4m**, not Step 4.

## Step 4m: The Minimal Path (`workflow: minimal` only)

At `minimal` the route is the catalog's `paths.minimal`, not a phase: engine →
`design/game-brief.md` → stories → `/dev-story` ↔ `/story-done`. Resolve it in
one call:

```
bash .claude/scripts/artifact-check.sh --path minimal
```

Map the statuses exactly as in Step 4. `implement` and `story-done` are
`NO_CHECK` by design — the story status lines below are their check. The next
step is the first of these that applies:

1. `engine-setup` not PRESENT → the main path first. Look for
   `prototypes/*/index.html`:
   - a match → a game is made. Not played yet → `→ Next up` is to play it
     and ask for changes in plain words ("make the jump higher"). Once
     played (its folder has a `feel-log.md` or a `REPORT.md`, or its brief
     an `After play:` line or a line under `## Keep`) → `→ Next up` is to
     grow it: `/prototype` and say grow it (its
     verdict, then one question: keep iterating, or grow it into a real web
     project), with `/setup-engine` under "Coming up after that" for an
     engine instead
   - When the person asks for a change to a made game, or says they love or
     hate it, `→ Next up` is `/prototype` with their words, whatever else this
     list finds: it makes a change with an accept-or-undo question and a
     checkpoint, takes a love-it as a Keep line, and on hate it it offers fix
     (recommended), pivot or kill. Never answer it with a change or a drop of
     your own
   - no match, and the code root holds fewer than 10 source files → no game
     yet: `→ Next up` is `/prototype` (make a game you can play),
     with `/setup-engine` under "Coming up after that" as the way to start
     on an engine instead. With design documents in `design/gdd/`, it is
     built from their concept doc, as in Step 5's **A design with nothing to play**
     (its first case)
   - no match, and 10 or more source files → `/setup-engine`, as before
2. `game-brief` not PRESENT → `/reverse-document design [code root]` when the
   code root already holds the game (10 or more source files, the test Step 2
   uses for `production`): at `minimal` it writes `design/game-brief.md` from
   what is built. Otherwise, with nothing under `prototypes/` yet, the main
   path first: `→ Next up` is `/prototype` (say the game in one line; on Web it
   is playable, and writes the brief, on an engine it is a quick
   throwaway build), with `/brainstorm` under "Coming up after that" for
   someone with no idea yet. With a prototype made, `/brainstorm` (at `minimal`
   it writes the one-page brief), which on a built game would start a new idea.
3. `create-stories` not PRESENT:
   - **a grown game** (a `production/qa/evidence/grow-*/replay.args` file) → `→ Next up` is one feature a sitting:
     say the next feature in your own words to `/prototype` (the brief's first
     `[ ]` Features line is the suggestion, when there is one); it is built,
     checked and committed in one sitting. `/cut` goes under "Coming up after
     that". Stories, epics and gates only when the person asks for them (then
     `/create-stories`, as below)
   - otherwise `/create-stories` with no argument (at `minimal` it builds the
     stories straight from the brief's Features list). When the brief has no
     `[ ]` Features item and its `## Your systems` list has no `thin stand-in`
     or `later` system, `→ Next up` is: every feature in the brief is built, so
     say what to add next, in your own words, and `/create-stories` adds it to
     the brief's Features (with your yes) and makes its stories. `/cut` goes
     under "Coming up after that"
4. Stories exist → the list below was printed by `.claude/scripts/story-status.sh`
   before you read this skill: one line per unfinished story, **already in
   the route's order** — `IN_REVIEW`, then `IN_PROGRESS`, then `TODO` (a
   `Ready` or `Not Started` story) in build order — then `BLOCKED`, `OTHER`,
   `NO_STATUS` and the `COMPLETE` count:

!`bash "${CLAUDE_SKILL_DIR}/../../scripts/story-status.sh"`

   **Next up is the story on the first `IN_REVIEW`, `IN_PROGRESS` or `TODO`
   line.** The list is already current; do not run the script again, and do
   not re-read or re-rank the story files:
   an `In Review` story is closed before an `In Progress` one continues — its
   work is written, and `/story-done` is quick.
   - `IN_REVIEW` → its work is written and waiting to be closed:
     `/story-done [path]`
   - `IN_PROGRESS` → it is **not** done — whatever the code or commits
     suggest, only `/story-done` makes a story Complete. Recommend
     `/story-done [path]` only if the user, `active.md` or the git log says
     its implementation is written; otherwise `/dev-story [path]` to carry on
   - `TODO` → `/dev-story [path]`
   - **a story that deepens a system** (a `TODO` story, or an `IN_PROGRESS` one
     with nothing written yet, whose header reads `> **Build step**: deepen —
     <system>`): look for that system's design doc, `design/gdd/<system>.md`
     (the name lowercased, a leading a, an or the dropped, spaces as hyphens:
     `shop.md` for "a shop"). None there → Next up is `/design-system <system>`
     first, and say why in one plain line: "Story NNN builds <system> out in
     full, and there is no design for it yet. `/design-system <system>` writes
     one, for this one system, so the story is built from your choices and not
     the AI's guesses." The story goes first under Coming up after that. The doc
     is there → `/dev-story [path]` as for any story, with no design line
   - a `BLOCKED` story → name it and its blocker; it is never Next up
   - **no `IN_REVIEW`, `IN_PROGRESS` or `TODO` line, but `BLOCKED`, `OTHER` or
     `NO_STATUS` lines remain** → nothing can be built next, and the build
     order is **not** done. Name each of those stories with its status as
     written, and a blocked story's blocker (read it from that story's file).
     Next up is clearing the first of them: resolve its blocker, or give an
     `OTHER` or `NO_STATUS` story a `Status:` line the route reads (`Ready`
     once it can be built)
   - **every story `Complete` (or `Done`)** → the brief's build order is done.
     Say so, and offer three ways on: play the build; the next feature: on a grown game, `/prototype` builds it, one feature a sitting; otherwise
     say what to add next, in your own words, and `/create-stories` adds it to the brief's Features
     (with your yes) and makes its stories; or, if the game has outgrown a one-page
     brief, `/project-settings` to raise `modes.rigor`.

   **A game past the light path's size.** With stories, read the brief's Features
   list (count its `[x]` and `[ ]` items, not a cut `[-]`) and its Skeleton line, if
   it has one. The game has outgrown the light path when `M` on the `COMPLETE`
   line is 9 or more, the Features list has 9 or more items, or the Skeleton line
   names four or more systems. Nine is `.claude/docs/settings-guidance.md` § 4's
   "about 9 systems"; four systems is the brief's own mark for a systemic game.
   Then add the **Studio mode** line to the `minimal` shape in Step 7, naming the
   count that passed. It is a suggestion: Next up stays the story, and nothing
   waits on it. Show it once: only while the `COMPLETE` line reads `0 of M` (no
   story built yet, when switching costs least), and never twice in one
   conversation. Once it shows, leave out Step 9's rigor line.

**At `minimal`, never present any of these as required or as a blocker:** the
game concept doc, art bible, systems map, GDDs, `/create-epics`, a sprint plan,
`/gate-check`, or sprint close-out (`/smoke-check`, `/team-qa`,
`/retrospective`). The brief replaces the design documents and its build order
replaces the sprint plan (`.claude/docs/workflow-modes.md` — `minimal` floor).
Every one of them still runs if the user asks for it; mention one only when the
user's argument asks about it. The one exception is a deepen story's design doc
above: one system's, named before that story only.

Then skip Steps 5 and 8, and present with the `minimal` shape in Step 7.

## Step 6: Check for In-Progress Work

If `active.md` shows an active task or epic:
- Surface it prominently at the top: "It looks like you were working on [X]"
- Suggest continuing it or confirm if it's done

Approaching the **[next stage]** stage gate → run `/gate-check` when ready.
```

The studio-mode line under the heading labels the path and changes no step.

**At `minimal`** use this shape instead — no phase label, no gate line. `N`
counts only stories whose status line says `Complete` or `Done`, and only those
go under ✓ Done. `N` and `M` are the two numbers on the `COMPLETE` line; it
names no finished story, so ✓ Done gives their count, not their titles:

```
## Where You Are: Minimal path — [N] of [M] stories complete

**In progress:** [from active.md, if any]

### ✓ Done
- Engine: [engine] · Game brief · [N] stories

### → Next up
**[Story NNN: title]** — [what it delivers]
Command: `/story-done [story-path]` for an In Review story, or an In Progress one whose work is written; otherwise `/dev-story [story-path]`, or `/design-system <system>` first for a deepen story whose system has no design doc (Step 4m), with its one line of why

### Coming up after that
- [the next Ready stories in build order, at most 3]

### ~ Studio mode (only when Step 4m's size check passed)
[M stories / N features / N systems]: past the size one brief fits. Studio mode adds a design doc per system and architecture decisions; `/project-settings` switches it on. Optional: the stories build as they are either way.
```

A grown game with no stories: the heading reads `Minimal path — grown game, [N] of [M] Features
built` (the brief's `[x]` and `[ ]` lines), ✓ Done names the grow, and Next up is the next
feature, with `/prototype` as its command.

**Formatting rules:**
- `✓` for confirmed complete
- `→` for the current required next step (only one — the first blocker)
- `~` for optional steps available now
- Show commands inline as backtick code
- If a step has no command (e.g. "Implement Stories"), explain what to do instead of showing a slash command
- For MANUAL steps, ask the user: "I can't tell if [step] is done — has it been completed?"

Verdict: **COMPLETE** — next steps identified.

## Step 9: Escalation Paths

After the recommendations, if the user seems stuck or confused, add:

```

## Collaborative Protocol

- **Never auto-run the next skill.** Recommend it, let the user invoke it.
- **Ask about MANUAL steps** rather than assuming complete or incomplete.
- **Match the user's tone** — if they sound stressed ("I'm totally lost"), be
  reassuring and give one action, not a list of six.
- **One primary recommendation** — the user should leave knowing exactly one thing
  to do next. Optional steps and "coming up" are secondary context.
