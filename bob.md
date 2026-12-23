---
card_schema: bob/2
project: Tanksley Personal Website & CV
type: web
status: active
priority: medium
path: /Users/PTT2/Documents/GitHub/PROJ_tanksley_website
deadline: null
target: null
effort_remaining: monitoring (weekly auto-check to review/push; annual JCR refresh each June/July; news/pubs as they happen)
weekly_commitment: 1h
last_updated: 2026-12-23
repo: https://github.com/petertanksley/petertanksley.github.io
blockers: null
blocking_others: null
importance: medium
phase: in-progress
sync: github
---

## Objectives

- Maintain current academic CV as a Quarto document (HTML + PDF output)
- Personal website with about page and occasional posts
- CV is the primary deliverable — must stay current for grant applications and job materials

## Start Here Next Session

- State 2026-12-22: 12-21 weekly refresh (512 citations) and the 12-16 per-year achievement rules are on GitHub.
  Open: should small perks headline the homepage card (`featured: false`)? Still `git fetch` first (see Notes).
  Also 12-22: the one book-verbatim achievement line rewritten, ledger entry hand-fixed
  (`logs/2026-12-22_achievement-borrowed-line.md`). DCC list mined: pick-list awaiting Peter in
  `logs/skilltree/2026-12-22_dcc-list-trigger-patterns.md`. Item 1 built 2026-12-23 (batch (xN) cards,
  `logs/skilltree/2026-12-23_batch-cards.md`); then journal rules and burst
  (`logs/skilltree/2026-12-23_journals-and-burst.md`). Cited-while-in-press built too. Peter likes all eight; the ledger-count card and named-item
  rewards are built as well; overtake, full set, and the punch card too: all eight pick-list items are built. Batch,
  journal, and burst wording is Bob's draft, not yet reviewed by Peter.
- Scholar refresh is automatic: laptop launchd job, Mondays 08:30, refreshes + notifies, never commits (CLAUDE.md
  "Weekly check"). When it notifies: review, then commit + push the snapshot, `scholar.json`, ledger, `tree.json`.
- Publications change in `5_skilltree/data/articles.yml`, never in the CV: edit → rate in the Shiny app if new →
  `build_tree.R` + `render_cv_pubs.R` → commit.

## This Week
- [x] 2026-11-10 CV pushes (layout pass, R01 unfunded, NSF Co-PI roles, then a heading keep-with-content fix; `logs/2026-11-10_cv-layout-funding.md`): live PDF checked 2026-11-10, no stranded headings
- [ ] Nothing due; weekly check runs itself Mondays (latest manual 2026-11-20: 484 citations, h 13, i10 15, nothing fired; five papers still carry stale histograms (Scholar chart soft block; see `logs/2026-11-20_scholar-refresh.md`); checked 2026-12-02 on the 11-30 snapshot: every cited paper has a histogram within 1-4 of its total, so recovered; 11-30 refresh 489 citations, h 13, i10 15, pushed 12-02; 12-07 refresh 497 citations, h 13, i10 15, nothing fired, pushed 12-07; 12-08 manual refresh 500 citations, h 13, i10 15, `citations-century` Gold fired, pushed 12-08, news line `citations-500` added, `logs/2026-12-08_scholar-refresh-500.md`; 12-14 weekly 504, nothing fired; 12-16 manual refresh 505, 2026 year count 201, nothing fired; per-year citation rules added and `year-century-200` logged, both on GitHub, `logs/2026-12-16_annual-citation-rules.md`; 12-21 weekly 512, nothing fired, pushed 12-22)
- [x] Project hex stickers on the Projects page link like their titles (2026-11-10)
- [x] 2026-11-28 added liu_2026_association (PNAS Nexus, in press, CV #29, 2/2 tie, sticker and JIF done, pushed, CI green; `logs/2026-11-28_liu-pnas-nexus.md`
- [x] 2026-12-02 anatomogramdata blurb on the Projects page now leads with why it exists (pushed, CI green; `logs/2026-12-02_scholar-refresh-anatomogram.md`)

## Upcoming Milestones

- When PNAS Nexus publishes the Liu paper: set `doi:`, `status: published`, `citation:` in `articles.yml`; rerun `build_tree.R`, `render_cv_pubs.R`
  (JIF 4.8 from JCR 2025 already in `jcr_2025_pnas-nexus.csv`; June/July 2027 JCR refresh should export it properly).
- TBD, on signature: NIOSH HELD FY2027 intramural pilots, BCOPS DNAm ($125k) and BCOPS biological age ($100k), informally
  approved 2026-10-09 via Desta for the full requested amounts; ~$50k direct to Peter over two years. Nothing signed
  yet, so no CV line or news item until it is. Once signed: one `news.yml` item + CV grants line + two `grant` events in
  `achievements_manual.yml` (one per pilot, `slug: dnam` / `slug: bioage`); dry-run `check_achievements.R` first and
  change a slug if both cards draw the same wording.
- When the DOI resolves: entry 28 (Tanksley, Logan, & Barnes, AJPH, in press) has a reserved DOI,
  10.2105/AJPH.2026.308833 (not live as of 2026-10-21; do not add it to the site until it resolves). Then set `doi:`,
  `status: published`, `citation:` in `articles.yml`; the homepage and research-page `.worklist` blocks are
  hand-written and need the same edit.
- June/July 2027: new JCR year — export all 22 journals into `5_skilltree/data/jcr/jcr_<year>.csv`, run
  `build_journals.R` then `build_tree.R`, commit. Clears nearest-year flags on papers published earlier that year.
- Backlog, unscheduled: phase stickers beside the matching Research-page
  sections; achievements extras (total-citation ladder, box-reward variants, reviews from the `/bob review`
  archive; proposals in `logs/skilltree/2026-09-19_achievements-rules.md`); hex brightness ceiling 1.3 → 1.4 if
  the top papers look flat; optional wide scene on the Projects page (`logs/2026-09-22_trapdoor-scene.md`);
  fun-feature list (404 dungeon floor first) in `logs/2026-10-01_fun-ideas.md`.

## Notes

- Live at https://petertanksley.github.io; CI `.github/workflows/publish.yml` renders on push to `main`
- GitHub repo renamed to `petertanksley/petertanksley.github.io` (old `PROJ_tanksley_website` URL redirects); local
  remote updated; local folder keeps the `PROJ_tanksley_website` name by Peter's choice
- CV source `2_cv/tanksley_cv.qmd`, CSS `2_cv/tanksley_cv.css`; publication block `2_cv/_publications.qmd` is
  generated from `5_skilltree/data/articles.yml` by `render_cv_pubs.R`, never hand-edited (`add_article.R <DOI>`)
- Two-page CV is built on demand, not maintained (2026-10-28): steps in CLAUDE.md "Two-page CV"
- Skill tree, stats card, impact pips, achievements: generator in `5_skilltree/`; PROJ_skill_tree repo archived
- Citations are Google Scholar only, display and achievements (OpenAlex dropped 2026-10-10)
- Hex stickers: finals in `www/hex/` + `www/hearth.jpg`; pipeline `4_stickers/`; CV band via `4_stickers/hexband.R`
- Phase marks: coin (first responders), handcuffs (criminology); helmet and magnifying glass archived beside them
- News feed: `news.yml` → `news-listing.ejs` / `news-listing-home.ejs`; achievements are a separate stream
- Landing masthead = 4-sticker hex collage; real headshot lives on About only
- Conventions (voice, content rules, feed, stickers, JCR/pips, CI and pagedjs gotchas): `CLAUDE.md`
- `gh` is installed at `/opt/homebrew/bin/gh` (logs from 2026-11-10 say it was absent; wrong). After a push, check CI with
  `gh run list --limit 3`.
- `git fetch` before any work here: this clone was 8 commits behind on 2026-10-21 and a session redid the OpenAlex
  drop from scratch (`logs/skilltree/2026-10-21_stale-clone-refresh.md`)
- History: `logs/` and `logs/skilltree/`; prune records `logs/2026-09-02_bob-prune.md`,
  `logs/2026-09-22_bob-prune.md`, `logs/2026-10-28_bob-prune.md`
