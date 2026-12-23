# 2026-12-23: batch (xN) achievement cards

First item built from the pick-list in `2026-12-22_dcc-list-trigger-patterns.md`. Peter: "I like all of these
suggestions, let's start with the first." Plan: `logs/plans/2026-12-23_achievement-batch-cards.md`.

## What it does

Three or more papers firing the same per-paper rule in one refresh now produce one ledger entry and one card marked
(xN), listing the papers with each one's box. Peter chose the threshold (3, over 2): two cards is not a flood and
each keeps its own joke.

## Decisions

- **Collapse in the ledger, forward only**, not at render time. Earned cards stay as written; the three Founder cards
  of 2026-09-20 remain three.
- **Mortality-tagged papers never join a batch** (`BATCH_SOLO`), and neither does a paper whose `by_tag` wording
  applied. The first cut only excluded the latter, and a test showed two mortality papers folded into "Cited in Bulk"
  because `paper-cited` has no `by_tag`; fixed before anything shipped.
- A firing whose individual key is already in the ledger stays individual, so `--replay` cannot re-collapse history.
- Batch wording (three rules: `paper-cited`, `paper-lineage`, `necromancy`) is Bob's draft; **Peter has not reviewed
  it yet**. Edit the `batch:` blocks in `achievements.yml`.

## Verified

Synthetic snapshot pairs in the session scratchpad: six papers crossing a rung gave one (x4) card plus two solo
mortality cards; two papers stayed as two cards; `--log` twice was idempotent; `--replay` kept the batch as written;
`--replay` over the 19 real snapshots reproduced the real ledger entry for entry (same order as the unmodified code
gives). Achievements page, homepage card, and tree built against the test ledger: card renders with the paper list,
homepage total counts papers, each batched paper gets its own numeral and panel row. Real ledger and `tree.json`
restored; neither changed.

Not checked: the tree panel in a real browser with a batch row (the row is built by the same R as every other row,
and `skilltree.js` was not touched).

## Note for later

`--replay` moves manual entries to the end of the ledger. That is the existing behaviour, not something this change
introduced, and the page sorts by date anyway.
