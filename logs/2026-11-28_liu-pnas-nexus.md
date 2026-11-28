# 2026-11-28 — Liu et al., PNAS Nexus, added to CV and skill tree

Accepted at PNAS Nexus (manuscript PNASNEXUS-2026-00843RR). Added by hand as an `in_press` entry because there is no DOI yet and
`add_article.R` needs one.

- Entry `liu_2026_association`, CV #29, Peter 4th of 7 (Liu, Barnes, DiRienzo, Tanksley, Ryan, Teschendorff, Belsky), role contributing.
- Peter rated it in the Shiny app: areas biosocial 2 / criminology 2 / responders 0 (an honest tie, so the fused flask-and-handcuffs
  object), no `builds_on`, blurb his own (arrest, FFCWS epigenetic profile scores, cell-type composition shift).
- Sticker took three rounds (3 candidates each, $0.20 per round via bananarama). Round 1 was the tie object with the default biosocial variant, `brain`, which Peter rejected as too close to `tanksley_2023_history` (same variant, same 180 degree ray). Round 2 used `motif: child` (single silhouette), then Peter asked for the longitudinal angle: round 3 used a new `growing` variant in `motifs.yml` (a small child and a taller adolescent, side by side, rising from the flask). Picked #3, framed 480x554, square in `4_stickers/finals_src/`. Lesson: two ties on the same ray share a sticker unless `motif:` differs; check the biosocial variant against the neighbor before the first run. Rejected rounds archived in `4_stickers/articles/archive-liu-*`.
- PNAS Nexus JIF: 4.8 (JCR 2025, Q1 in both categories; 3.8 in 2024, about 3.0 in 2023), below the first pip tier (5), so no pips; the panel prints the number. Peter downloaded the journal-profile PDF, not a CSV, so the row is hand-transcribed into `5_skilltree/data/jcr/jcr_2025_pnas-nexus.csv` (header line says so; the raw `jcr_2025.csv` is untouched) and the README table gained the journal.
- The screenshot of the submission record lists reviewers; kept out of this public repo.
- Same day, Monday's Scholar refresh (2026-11-23 snapshot) was committed on its own.

- Pushed 2026-11-28 on Peter's explicit yes (`c7ac451..789a5cb`, four commits: Scholar refresh, paper, JIF, sticker). CI "Render and Publish" green in 1m1s, Pages deploy green. The node was checked in a local `quarto preview` only for placement and the sticker; hover/click was Peter's to judge. Not done: homepage and research-page `.worklist` blocks, a `news.yml` line.
- The 2026-11-23 Scholar snapshot was committed and pushed unreviewed: whether the five stale histograms from 11-20 recovered was not checked.

Next: when the DOI resolves, set `doi:`, `status: published`, `citation:` in `articles.yml`, then rerun `build_tree.R` and `render_cv_pubs.R` (the JIF is already in). Edit the hand-written worklist blocks if the paper is added there.
