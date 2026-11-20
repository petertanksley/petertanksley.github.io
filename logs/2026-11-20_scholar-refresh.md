# 2026-11-20 — Scholar refresh and stale-histogram check

Ran `weekly_check.R` by hand: citations 481 -> 484, h 13, i10 15, 0 rules fired, 0 manual events pending, tree rebuilt (30/30 nodes scored).

**Stale histograms.** Compared each paper's current total with `scholar_by_year_n`. Five still disagree, so Scholar is still withholding per-paper charts for them:
schwaba_2026_robust (44 vs 42), tanksley_2024_polygenic (39 vs 38), raffington_2023_associations (40 vs 39), langevin_2022_life (37 vs 36), raffington_2022_socially (66 vs 67, total went down). desteiguer_2025_stability recovered (n = 20). Totals are current; only the year bars lag. Fix from 11-10 is working: nothing was overwritten with empty histograms. The next weekly run retries.
