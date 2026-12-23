# Plan: collapse repeated achievements into one (xN) card

Status: COMPLETED 2026-12-23 (Peter chose 3 or more; built and verified the same day)

## Goal

When one per-paper rule fires for several papers in the same refresh, the site shows one card marked (xN) that lists
the papers, instead of N near-identical cards. Item 1 of `logs/skilltree/2026-12-22_dcc-list-trigger-patterns.md`.

## Approach

Collapse **in the ledger, going forward**, not at render time. The ledger stays the only source every surface reads,
and entries already earned stay exactly as written (the three Founder cards of 2026-09-20 remain three cards).

- **Rule side** (`achievements.yml`): a per-paper rule may carry a `batch:` block with its own `title` and `body`
  variants (`{n}` = how many papers). A rule without one is never collapsed. Blocks written for `paper-cited`,
  `paper-lineage`, and `necromancy`.
- **Checker** (`check_achievements.R`): after suppression, group firings by base rule within the snapshot pair. A group
  of `BATCH_MIN` or more becomes one entry: key `<rule>-<date>`, `count`, `papers: [{article, title, tier, box, old, new}]`,
  the batch title and body, and a combined Reward line ("2 Silver Flask Boxes, a Gold Handcuff Box, and ..."). `tier`
  and `rank` take the best in the group; `featured` is true if any member is.
- **Guardrail**: a paper tagged `mortality`, or one whose `by_tag` wording applies, is never folded into a batch. It keeps its own
  card with its own wording, so a shared joke can never land on it.
- **Archival safety**: a firing whose individual key is already in the ledger stays individual, so `--replay` cannot
  re-collapse history or duplicate it.
- **Surfaces**: listing template shows (xN) and the paper list with hex links; homepage card shows (xN) and counts
  the total by papers, not entries; `build_tree.R` gives every paper in a batch its own numeral and panel row (linking
  to the batch card) and counts the total the same way. `skilltree.js` unchanged.

## Files

`5_skilltree/data/achievements.yml`, `5_skilltree/R/check_achievements.R`, `5_skilltree/R/build_tree.R`,
`achievements-listing.ejs`, `achievement-home.ejs`, `theme.scss` (list styling), `5_skilltree/ACHIEVEMENTS.md`,
`CLAUDE.md` (one line).

## Verification

1. Synthetic snapshot pairs in the scratchpad (`--dir --ledger --manual`): below threshold stays individual; at
   threshold collapses; a mortality-tagged paper stays out; `--log` twice is idempotent; `--replay` over the real
   snapshots leaves the real ledger byte-identical.
2. Render the achievements page and homepage against a test ledger containing a batch; check the grid survives
   (the EJS blank-line trap) and anchors resolve.
3. `build_tree.R` against the same test ledger: numerals on each batched paper, total counts papers.
4. Restore the real ledger; confirm `git diff` shows no change to it or to `tree.json`.

## Open choice

`BATCH_MIN`: 3 (recommended; two cards is not a flood, and each keeps its own joke) or 2.
