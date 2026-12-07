# 2026-12-07: Scholar refresh reviewed and pushed

- Monday 12-07 launchd run left `www/scholar.json`, `www/tree.json` and `5_skilltree/data/scholar/2026-12-07.json`
  uncommitted, as designed.
- Review: citations 489 -> 497, 5-year 473 -> 481, h 13, i10 15 (no ladder rung crossed), 2026 bucket 182 -> 189.
  Gains on desteiguer_2025_stability (+2), tanksley_2020_identifying (+2), and +1 each on wertz_2023_genetic,
  langevin_2022_life, raffington_2022_socially, williams_2026_genomic. Scholar block `live`, so the 11-20 stale-histogram
  problem has not returned. `achievements_log.yml` has no diff (last change 10-27): nothing fired. Read from the diff and file
  state; `check_achievements.R` was not rerun by hand.
- Committed as `8c7645f` (snapshot, both JSONs, bob.md `last_updated: 2026-12-07`) and pushed with `6140abc` on Peter's yes.
  Commit and push were separate Bash calls (bob gate). CI (Render and Publish) green in 58 s, Pages deployed.

## State after

- Clone in sync with GitHub at `8c7645f` before this log; this log is a separate local commit, not pushed.
- Still open, all external or optional: Liu DOI/publication, AJPH entry 28 DOI, NIOSH pilots on signature, June/July 2027
  JCR refresh, unscheduled backlog (see bob.md).
- Next automatic event: weekly check Monday 2026-12-14.
