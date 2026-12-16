# 2026-12-16: per-year citation achievements

Peter noticed the 2026 Scholar year count had crossed 200 (201 on the 12-16 pull) and asked for per-year rules.

- Three rules in `5_skilltree/data/achievements.yml`: `year-beat` (this year passes last year's total; joke reward),
  `year-century` (first calendar year to reach each multiple of 100; Bronze Calendar Box), `year-thousand` (same at
  1000; Silver; silences the hundred in the same tick). Small perks by design.
- New triggers `year_beat` / `year_first` in `check_achievements.R` (`annual()`): `scholar.by_year` is an array, so
  `dig()` cannot reach it. Year comes from the snapshot date. Forward-only, stable ledger keys
  (`year-beat-<year>`, `year-century-<rung>`), "first" judged against the best count any earlier year showed in any
  snapshot plus the year's own earlier peak, because Scholar's histogram jitters (2025: 127 then 123).
- "New multiple only" (Peter's check): crossing 100 or 200 again in 2027 stays silent; only 300 would fire. Tested on
  synthetic 2027 snapshots (rollover, dip and re-cross, skipped rung, thousand over hundred).
- Ledger: one new entry, `year-century-200` (2026-12-16, "Calendar Overachiever", Bronze). Appended with `--log`, not
  `--replay`, because replay reorders the manual events.
- Forward only: 2026 passed 2025 before the first snapshot (09-18), and 2025's first 100 is pre-history, so the first
  `year-beat` is 2027.
- Open: the card is career-level and featured, so it headlines the homepage until something newer fires. Peter has not
  said whether small perks should be `featured: false`.
- Docs: `ACHIEVEMENTS.md` (tier table + "Annual rules"), CLAUDE.md achievements bullet.
