# 2026-12-02: Scholar refresh pushed, anatomogramdata blurb

## Scholar refresh (11-30 auto run)

- `git fetch` clean; clone was only ahead by `98b0d85` (Liu log), nothing behind.
- Monday 11-30 launchd run: citations 485 -> 489, h 13, i10 15, no achievements fired, ledger unchanged.
- Stale-histogram question left open on 11-20 (five papers): checked on the 11-30 snapshot. Every paper with citations has a
  per-year histogram whose sum is within 1-4 of its total (ordinary Scholar lag), so treated as recovered. Not diffed
  paper-by-paper against the 11-20 list of the five.
- Committed snapshot, `scholar.json`, `tree.json` with bob.md (`last_updated: 2026-12-02`) as `48a7261`; pushed on Peter's yes.
  The bob push gate checks before a chained command runs, so commit and push must be separate Bash calls.

## Projects page

- anatomogramdata blurb now opens with why it exists ("Built because my cancer-site mortality work needed a body map and I
  wanted a current one."); the buried "I needed an anatomogram..." sentence was folded into it. Credit to gganatogram and the
  Claude-wrote-the-code line unchanged. `projects.qmd`, commit `b048494`, pushed on Peter's yes. Page not rendered locally
  (text-only change); CI green and Pages deployed.

## State after

- Clone in sync with GitHub at `b048494`. Nothing uncommitted.
- Still open, all external or optional: Liu DOI/publication, AJPH entry 28 DOI, NIOSH pilots on signature, June/July 2027 JCR
  refresh, unscheduled backlog (see bob.md).
- Next automatic event: weekly check Monday 2026-12-07, leaves changes uncommitted for review.
