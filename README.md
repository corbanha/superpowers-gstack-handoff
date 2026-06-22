# superpowers-gstack-handoff

Continue from [GStack](https://garryslist.org) design/spec/review work into the
[superpowers](https://github.com/obra/superpowers) `writing-plans` skill —
without re-running brainstorming or re-answering questions you already settled in
GStack.

GStack and superpowers are two spec-driven development frameworks for Claude
Code. GStack is strong at the **front of the pipeline** — `/spec`,
`/office-hours`, and the `/plan-ceo-review` / `/plan-eng-review` /
`/plan-design-review` gauntlet — which produce a critiqued, scope-shaped design.
superpowers is strong at **turning a settled spec into a TDD implementation
plan** (`writing-plans`) and **executing it** (`executing-plans`,
`subagent-driven-development`).

This bridge lets you do design work in GStack, then say *"continuing from
gstack"* when you start `writing-plans`, and have Claude pull the GStack
artifacts in as the approved spec.

```
GStack /spec or /office-hours          the WHAT
   └─ /plan-ceo|eng|design-review      critique / shape the WHAT
        └─ "continuing from gstack"  ◄── this bridge
             └─ superpowers writing-plans     the HOW (TDD task plan)
                  └─ superpowers executing-plans   build it
```

## How it works

`bin/gstack-handoff` is a dependency-free bash CLI that does the deterministic
heavy lifting:

1. Resolves the GStack project dir the way GStack itself does (slug from the git
   remote, with cache and basename fallback).
2. Discovers design docs, `/spec` archives, CEO plans, and review outputs.
3. Ranks them by recency and flags branch-name matches.
4. Decides whether there's **one clear candidate set**, **genuine ambiguity**,
   or **nothing** — and emits JSON for Claude (or a `--human` summary for you).

`gstack-handoff.md` is the reference Claude reads to interpret that output:
read the clear set, ask the user when ambiguous, offer off-ramps when there's
nothing, then proceed with normal `writing-plans`. It is read-only — nothing is
written back to GStack.

## Install

```bash
git clone https://github.com/<you>/superpowers-gstack-handoff.git
cd superpowers-gstack-handoff
./install.sh        # symlinks bin/gstack-handoff into ~/bin and prints the CLAUDE.md snippet
```

Then add the routing rule the installer prints to your `~/.claude/CLAUDE.md`
(global) or a project `CLAUDE.md`. That rule is what makes "continuing from
gstack" trigger the handoff.

## Usage

You don't normally call the CLI yourself — Claude does. But it's a normal CLI:

```bash
gstack-handoff                 # JSON scan of the current project
gstack-handoff --human         # readable summary
gstack-handoff --slug myrepo   # scan a specific project slug
gstack-handoff --all-projects  # widen to sibling project dirs when empty
gstack-handoff --help
```

## Requirements

- bash, git, coreutils (`stat`, `sed`, `awk`, `sort`) — present on macOS and
  Linux out of the box.
- An existing GStack install (this reads `~/.gstack/projects/`). It reuses
  GStack's `gstack-slug` helper when present and falls back gracefully when not.
- superpowers installed in Claude Code for the `writing-plans` side.

Nothing here modifies GStack or superpowers. It only reads GStack state and adds
one routing rule to your CLAUDE.md.

## Author

Corban Anderson ([@corbanha](https://github.com/corbanha)) — <corban@corbanha.com>

## License

Released into the public domain under [The Unlicense](LICENSE) — do anything you want with it, no conditions.
