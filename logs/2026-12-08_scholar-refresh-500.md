# 2026-12-08: manual Scholar refresh, 500 citations

- Peter asked for an off-cycle stat check on a hunch that the total had reached 500. `git fetch` first (main unchanged
  on the remote), then `Rscript 5_skilltree/R/refresh.R`.
- Result: citations 497 -> 500 exactly, 5-year 481 -> 484, h 13, i10 15 (5-year h 13, i10 14).
- One rule fired, `citations-century` (`scholar.citations` 497 -> 500): "Somebody Read the Appendix.", Gold Appendix
  Box, featured. Logged to `achievements_log.yml` as `citations-century-2026-12-08`; ledger now holds 9 entries, 6 of
  them career-level on the origin. It is the newest featured entry, so it takes the homepage achievement card.
- `build_tree.R` clean: 31 nodes, 31 of 31 stickers, no warnings beyond the usual package-version notes.

## State after

- Committed locally: snapshot `5_skilltree/data/scholar/2026-12-08.json`, `www/scholar.json`, the ledger,
  `www/tree.json`, bob.md, this log. Not pushed at the time of writing; the 12-07 log commit `0b3a6cb` is also still
  local.
- No `news.yml` line written for the 500. Achievements are a separate stream; a hand-written news item is Peter's call.
- Next automatic event: weekly check Monday 2026-12-14.
