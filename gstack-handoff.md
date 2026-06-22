# Continuing from GStack into superpowers `writing-plans`

This is the reference Claude reads when the user says they want to **continue
from GStack** — i.e. they did their design/spec/review work with GStack
(`/spec`, `/office-hours`, `/plan-ceo-review`, `/plan-eng-review`,
`/plan-design-review`) and now want superpowers `writing-plans` to turn that
settled design into a TDD implementation plan, **without re-running
brainstorming and without re-asking questions already answered in GStack.**

The flow is **pull-based and read-only**: superpowers reaches into GStack's
state dir, reads the artifacts, treats them as the approved spec, and proceeds.
Nothing is written back to GStack.

## When this applies

Trigger when, at the start of a `writing-plans` session, the user says something
like:

- "continuing from gstack"
- "use the gstack docs / design / spec for this"
- "pick up from my gstack plan-eng-review"
- "we already specced this in gstack"

If the user invokes `writing-plans` normally with no such cue, ignore this doc —
run the standard skill (which expects a superpowers brainstorming spec).

## Step 1 — Run the discovery CLI (do this BEFORE asking anything)

```bash
gstack-handoff
```

(If `gstack-handoff` is not on `PATH`, it hasn't been installed yet. Tell the
user: "The `gstack-handoff` CLI isn't on my PATH — run `./install.sh` from the
superpowers-gstack-handoff repo, or tell me the path to `bin/gstack-handoff`."
Then call it by the path they give. Do not guess an install location.)

It resolves the GStack project dir the same way GStack does (slug from the git
remote, with cache + basename fallback), discovers design/spec/review
artifacts, ranks them by recency, and emits JSON. It **never errors on "nothing
found"** — that is a normal result with `"status":"none"`.

Key JSON fields:

| Field | Meaning |
|-------|---------|
| `status` | `clear` \| `ambiguous` \| `none` — your branch point |
| `slug` / `branch` / `project_dir` | what it resolved, so you can show the user |
| `candidates[]` | discovered artifacts, newest first |
| `candidates[].category` | `spec`, `design`, `ceo-plan`, `eng-review`, `design-rev`, `decisions` |
| `candidates[].path` | absolute path to read |
| `candidates[].age` / `recent` | freshness signal — recent docs are likelier what the user means |
| `candidates[].branch_match` | filename contains the current branch token (stronger signal) |
| `buildable_count` | how many `spec`/`design` anchors exist (the artifacts a plan is built from) |
| `ambiguity_reason` | present when `status` is `ambiguous`; explains what's unclear |

## Step 2 — Branch on `status`

### `status: "clear"`
There is one obvious candidate set. **Do not ask the user which docs to use.**
Just report what you're about to read and read it:

> "Continuing from GStack. Found your design doc `…-design-…md` (13d ago) plus
> an eng-review and the project's active decisions. Reading those now."

Read, in this priority order (highest authority first for "what to build"):

1. **`spec`** — the `/spec` archive. Most authoritative; carries acceptance
   criteria, file tables, and an issue number in frontmatter. If it has
   `spec_issue_number`, you may also `gh issue view <N>` for the canonical body.
2. **`design`** — the office-hours design doc: problem statement, constraints,
   chosen approach, explored alternatives.
3. **`ceo-plan`** — accepted scope expansions + vision. **Read this carefully:**
   it may have *added* scope the base design/spec doesn't spell out. The plan
   must cover accepted items and exclude deferred/skipped ones.
4. **`eng-review` / `design-rev`** — findings and decisions from the review
   gauntlet. Fold these into the plan (e.g. an eng-review that said "add an
   idempotency key" is a requirement, not a suggestion).
5. **`decisions`** — `decisions.active.json`, durable settled calls with
   rationale. **Do not contradict these** without flagging it to the user.

### `status: "ambiguous"`
There are multiple plausible anchor docs (e.g. two recent design docs, or a
spec *and* a design doc competing to be the source of truth). **Stop and ask.**
Show the candidates with their ages and let the user pick:

> "I found more than one design/spec for this project and I'm not sure which to
> build from:
>   1. `…-design-20260608-…md` (13d ago) [branch match]
>   2. `…-design-20260601-…md` (20d ago)
> Which should I treat as the source of truth? Or if neither, say so and I'll
> continue with normal `writing-plans`."

After the user picks, proceed as in the `clear` case using their choice as the
primary anchor.

### `status: "none"`
No GStack artifacts for this project. **Do not invent them.** Tell the user and
offer the off-ramps:

> "I didn't find any GStack design/spec docs for this project (slug `skills`,
> dir `~/.gstack/projects/skills`). A few possibilities:
>   - Wrong project/branch — if your GStack work was on another repo or branch,
>     give me the slug and I'll re-scan (`gstack-handoff --slug <slug>`), or I
>     can widen the search with `--all-projects`.
>   - You meant to start fresh — say so and I'll run `writing-plans` normally
>     (or `brainstorming` first if the design isn't settled yet)."

Honor the user's correction. If they say it was a mistake, just continue with
the normal superpowers flow — no GStack pull.

## Step 3 — Hand the bundle to `writing-plans`

Once you've read the chosen artifacts, **treat them collectively as the approved
spec** — the same role a superpowers `brainstorming` spec plays. Then run
`writing-plans` exactly as normal:

- Scope check → File Structure → Task decomposition with `Files:` / `Interfaces:`
  blocks and `- [ ]` TDD steps.
- **Ask clarifying questions only for genuine gaps** — places where the GStack
  artifacts are silent, or where the CEO plan / reviews contradict the base
  design. You are not re-interrogating a settled design; you're filling holes.
- Save the plan to the superpowers location:
  `docs/superpowers/plans/YYYY-MM-DD-<feature>.md`.

The GStack docs are **input context, not the output**. The plan you write is a
native superpowers plan that `executing-plans` / `subagent-driven-development`
can run.

## Cross-worktree / slug-mismatch note

The slug is derived from the git remote, so a `writing-plans` session must be in
the **same repo** as the GStack work for auto-resolution to land on the same
project dir. If the user did GStack work in a different worktree or the slug
resolves wrong, re-run with an explicit slug:

```bash
gstack-handoff --slug <the-right-slug>      # see ~/.gstack/projects/ for options
gstack-handoff --all-projects               # widen when the primary dir is empty
```

`gstack-handoff --human` prints a readable version of any scan for debugging.
