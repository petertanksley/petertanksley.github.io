# petertanksley.github.io — conventions for anyone working in this repo

Status and scheduling live in `bob.md`; history in `logs/`. This file is how to work here.

## Voice (Peter, 2026-09-05)

The prose on this site is **eccentric and irreverent**, and that is deliberate. It is
Peter's personal site, not an institutional one. When writing or rewriting anything
user-facing (homepage, news, about, project blurbs, post intros):

- Say what the thing *is*, in plain words and in Peter's voice. Do not parrot the formal
  name of the article, journal, newsletter, or grant as the headline.
- Lighthearted, not jokey. Dry beats zany. A wink, not a laugh track.
- One idea per sentence; no information dumps. A news blurb is **one sentence**.
- Do not harp on credentials or numbers (author counts, impact factors, dollar figures)
  unless the number *is* the joke. Peter would rather understate.
- Confident, not hedged. No "interestingly", "it is worth noting", "I am honored to".
- **No sass about first responders dying.** Saying that Peter studies mortality is fine; jokes,
  glibness, or vivid flourishes about the deaths themselves are not. State it plainly and
  save the irreverence for the surrounding material (methods, career, R, himself).
- Worked examples, both approved:
  - Headline: "Career achievement unlocked: get published in Nature. Check."
    Blurb: "I was part of a project on the genetics of personality that took years to
    come together, and boy, did it finally land."
  - Headline: "Wrote a thing for police chiefs about which mortality numbers actually matter."
    Blurb: "Over on Tactical Science, an essay on the death statistics a chief can do
    something with, and why the answer changes at 45."

Exception: the CV (`2_cv/`) is formal and stays formal. Publication titles there and in the
`.worklist` blocks on the research/home pages are quoted exactly.

## Content rules

- High-level only. Project detail belongs on alerrt-research.org; this site points there.
- The ALERRT research unit is the **Research Ring** (never "wing").
- Do not feature the McAllister/Gonzalez firefighter biomarker papers.
- Harden Lab link is https://www.kpharden.com/.
- Real headshot appears on the About page only; the landing page uses the sticker collage.
- Wide pixel-art scenes: `www/hearth.jpg` closes About, `www/trapdoor.jpg` closes the landing page
  (2026-09-22; camera on the lab floor, so the visitor is the thing everyone is staring at). Both use
  `.scene-figure`/`.hearth-figure`. Prompts are the `hearth` and `trapdoor*` entries in `bananarama.yaml`;
  lessons in `logs/2026-09-22_trapdoor-scene.md`. No third scene on About; Projects is the next candidate slot.

## News feed

- Source of truth: `news.yml`. Fields: `date`, `id`, `title` (the headline), `description`
  (the one-sentence blurb; markdown links allowed and encouraged).
- Rendering: `news-listing-home.ejs` on the homepage (latest 3; links stripped; headline ->
  `news.html#<id>`) and `news-listing.ejs` on `news.qmd` (everything; links live; anchors).
  Mirrors the Research Ring site's `_media_entries.yaml` / `_render_media.R` pattern.
- Always give an entry an `id`, or the homepage headline can only link to the top of the page.
- Optional `image` (+ `image-alt`) puts a photo under the blurb on the news page only (`www/<file>.jpg`,
  1200 px wide is plenty); the homepage list stays text. First used 2026-09-27 for the Cincinnati trip.
  For several photos use `images:` instead, a list of `{src, alt, position?}` drawn as a two-up grid of 3:4 tiles
  (`.news-photos`); `position` is a CSS object-position to keep a face in a cropped landscape shot. First used
  2026-10-27 for IACP. Phone photos: HEIC → `sips` to JPEG, then `magick::image_orient()` + `image_strip()` (drops
  GPS); magick cannot read iPhone HEIC directly.
- Quarto's EJS: no `<%# %>` comments (bare SyntaxError), and the escaping convention is
  reversed from standard EJS (`<%= %>` is raw, `<%- %>` escapes).
- **Never put an optional fragment alone on a template line.** `<% if (x) { %>...<% } %>` on its own line
  renders as a blank line when false, and a blank line ends pandoc's raw-HTML block: everything after it is
  `<p>`-wrapped and, inside a grid, collapses into the first column. Bit twice on 2026-09-27 (news photo, then the
  homepage achievement card on the first paper-less entry). Keep optional fragments on the line of a fragment that
  always renders, and re-render whenever an entry lacks a field the previous entries all had.

## Hex stickers

- Style: 16-bit pixel art, sepia-warm, Dresden-universe homage with Peter's likeness and dogs,
  anachronisms welcome. **Hexagons, never hexagrams or pentagrams.** Skull stays nameless, with one exception: the Projects entry
  for the `/bob` scheduler, which is named for it and credits the Dresden Files (Peter, 2026-10-20).
- **bananarama resizes reference finals IN PLACE.** Any `www/hex/<id>.png` cited as `[../www/hex/<id>]` comes
  back 444x512 instead of 480x554, silently (2026-09-27: the origin, two rank finals and six lineage parents from
  the 09-18 runs). After any generation run that cites a final, re-frame the cited files from
  `4_stickers/finals_src/` (`frame_hex(src, out, height = 554)`, or `pick_*.R --no-build`); `build_tree.R` now warns
  on any final that is not 480x554.
- **One clean symbolic subject per hex.** Stickers are read at 92px on the CV band; anything
  that needs magnifying to parse gets cut. Judge candidates *after* hex-clipping.
- Pipeline: `4_stickers/bananarama.yaml` (prompts; append, existing outputs are skipped) ->
  `frame_hex.R` (clip to 480x554 point-up hex) -> `www/hex/`. Band: `hexband.R` ->
  `_hexband.qmd` (append new names to `stickers`, rerun). Refs in `4_stickers/refs/` are
  gitignored personal photos. Full lessons: `logs/2026-09-01_sticker-generation.md`.
- **Per-article stickers are rule-driven, not hand-prompted** (2026-09-18). `4_stickers/motifs.yml`
  is the vocabulary (one object per area, a rank sentence per level, secondary accents, lineage
  openers); `compose_articles.R` reads it with `articles.yml` and writes `articles.yaml` for
  bananarama. Primary object = highest area rating; level = depth in `builds_on` (capped at 3);
  parents are attached as reference images, so generation runs one lineage tier at a time:
  `compose_articles.R` -> `bananarama("4_stickers/articles.yaml")` -> `preview_candidates.R <id>`
  (contact sheet, framed + 92 px) -> `pick_sticker.R <id> <n>` (frames to `www/hex/<id>.png`, sets
  `sticker:`, archives the winning square to `finals_src/`, rebuilds the tree) -> compose again for
  the next tier. Sticker name = article id. Losing candidates are gitignored scratch.
  Tune the art in `motifs.yml`, never in the R. Article stickers do **not** join the CV hex band.
  Rank must read as glow/light at 92 px; small etched details vanish. Log:
  `logs/skilltree/2026-09-18_article-stickers.md`.
- **Phase marks are the domain objects, drawn alone** (Peter, 2026-09-19): first responders = the tri-service
  challenge coin on a ledge (`www/hex/responders.png`), criminology = iron handcuffs with a key
  (`www/hex/criminology.png`), biosocial = the flask and helix (`genomics.png`, unchanged). Same objects as
  `motifs.yml`, so an article sticker reads as an instance of its phase mark. Generated fresh in
  `bananarama.yaml` round 3, never copied from an article sticker (Peter rejected that route the same day).
  The old helmet and magnifying glass are kept as `responders_helmet.png` / `criminology_glass.png`.
  Winning squares in `finals_src/`. Prompt lesson repeated: with `[motif_refs/coin]` attached the model zooms
  into the coin face unless the scene text comes first and sizes the coin ("no taller than half the picture").
  Brightness: text alone swung from cellar-dark to sunroom-pale; the fix was attaching the flask's own square
  (`motif_refs/flask_lighting.jpg`) as a lighting/palette reference. Cite it for any future phase mark so the
  set stays matched.

## Skill tree (`skilltree.qmd`, `5_skilltree/`)

- **R thinks, JS draws.** Data, validation and geometry live in `5_skilltree/R/`; `www/skilltree.js`
  only puts SVG on the page from `www/tree.json`. `5_skilltree/data/articles.yml` is the source of
  truth; `extract_cv.R` refreshes its bibliographic fields from the CV and never touches the
  judgement fields (areas, role, contribution, effort, blurb, builds_on, featured, sticker). Peter
  edits those in the Shiny app (`5_skilltree/tools/rate_articles/`), which auto-saves.
- `www/tree.json` and `www/hex/sm/` are committed build outputs: rerun `build_tree.R` after any
  YAML edit and commit the result. They are declared under `resources` in `_quarto.yml` because
  Quarto cannot see assets referenced only from JS/JSON.
- Layout: hexagonal year rings (2019 on ring 2, ring 1 empty, Peter's `puzzled` sticker at the
  origin) with three area axes, biosocial 240° / criminology 120° / first responders 0°; direction
  is the vector sum of the 0–3 area ratings; each article takes the free cell on its ring nearest
  its angle, purest first. Lineage: neighbours get a weld across the shared border above the tiles,
  longer links a curve beneath. **Tie rule** (2026-09-18): an honest two-way tie between areas is
  always written 2/2, never 3/3 or 1/1; `helpers.R::normalize_tie()` fixes it on save and
  `build_tree.R` refuses anything else. Ties get a fused sticker object (`motifs.yml` `pairs`).
- Interaction: **hover highlights, click flips.** Nothing geometric changes on hover (a hover
  transform thrashes enter/leave at the hex edges). Click flips once and opens the detail panel;
  `#id` deep links. Never rotate a sticker. The resting dim is a filled `hex-shade` path, never a
  CSS `filter` on an SVG `<image>` (GPU Chrome and Safari drop the image). Verify interaction in a
  real browser, not only headless. Year labels (2026-10-21) hover-highlight their ring's papers and click-open a year
  view (`#year-<yyyy>`, staggered hex grid, titles only); picking a tile lands on the normal card via `nodeToggles`.
  The label's hit box stays inside its own cell and short of any rank bead, so it never steals a neighbour's hover.
  A class-change bead belongs to its year: it lights with the papers and leads the year view as a gold tile that
  opens the class-change screen.
- Muted tier (`featured: false`) is visual only. Nothing on the page explains why a node is muted;
  legend wording is "contributing author". Blurbs for muted papers get the same care as any other.
- Stickers per article go through the `4_stickers/` pipeline unchanged; until one exists a node
  shows `blank_dark.png`, which `build_tree.R` cuts from `blank.png`'s alpha.
- **Citation stats** (2026-09-18): `5_skilltree/R/fetch_scholar.R` scrapes Peter's public Google
  Scholar profile (no API exists; Scholar only, OpenAlex dropped 2026-10-10), writes `www/scholar.json` (declared in
  `_quarto.yml` resources) and a dated snapshot in `5_skilltree/data/scholar/`. **Run it locally and
  commit the outputs**; never from CI (no R there, and Scholar blocks datacenter IPs). Expect the odd
  block: the script keeps the last snapshot's Scholar block and warns. `skilltree.js` draws the card in
  the tree's upper-right corner; the tree renders without the file. Per-article counts are in the JSON
  but not displayed (they drive the achievements below).
- **Achievements** (2026-09-19, on the site 2026-09-20): Dungeon Crawler Carl system messages when a citation
  metric crosses a line. Rules in `5_skilltree/data/achievements.yml` (title = the feat only, body = fact then mock,
  `reward` = a tiered box themed by the paper's dominant area or a joke line; register and tier logic in
  `5_skilltree/ACHIEVEMENTS.md`). `check_achievements.R` diffs the two newest snapshots; `--log` writes what fired,
  fully rendered, to the ledger `data/achievements_log.yml`, which is **the only source every surface reads**:
  the achievements page (`achievements.qmd` + `achievements-listing.ejs`, dark like the tree, grouped by snapshot
  date, anchors on `key`), the homepage card (`achievement-home.ejs`: the newest *featured* entry, so the two
  biomarker papers never headline; total as a roman numeral), and via `build_tree.R` the tree: a gold roman
  numeral upright in each hex's bottom corner (opposite the pips) counting that paper's achievements, an Achievements
  section in the panel, career-level entries (no `article`) on the origin's character sheet only, never as a numeral on Peter's hex (2026-09-27), a fourth
  figure on the stats card. **Achievements are a separate stream from `news.yml`** (Peter, 2026-09-20); a big one
  can also get a hand-written news line. The ledger is derived state: after editing a rule's wording run
  `check_achievements.R --replay` to rebuild it from every snapshot pair. **Refresh = `Rscript 5_skilltree/R/refresh.R`**
  (fetch, log, build tree, in that order), then commit the snapshot, `scholar.json`, the ledger and `tree.json`.
  **Weekly check** (2026-10-11): a launchd agent on Peter's **laptop only**
  (`~/Library/LaunchAgents/com.petertanksley.website-weekly-check.plist`, Mondays 08:30, runs on wake) calls
  `5_skilltree/R/weekly_check.R`: fast-forward if clean, `fetch_scholar.R --skip-unchanged` (quiet week or Scholar
  block = nothing written), log, build tree, then a macOS notification. It **never commits or pushes**; Peter says
  "push the weekly refresh" in a session and that push still needs his yes. Log `~/Library/Logs/tanksley_website_weekly.log`.
  Not CI and not a cloud agent: Scholar blocks datacenter IPs. Do not install it on the desktop too (git race).
  The first real refresh (2026-09-20) fired 12 percentile achievements at once and Peter called it noise: the
  percentile rule took `min_age: 2` and the top 3% (retired with OpenAlex 2026-10-10, its one entry removed). Same day:
  first-citation Bronze is for lead-author papers only (a rung may carry `role:`), and a **Founder** rule fires when a
  paper with no `builds_on` gains descendants (`articles.<id>.lineage`, which the fetcher computes from `articles.yml`
  into each snapshot). Ledger after replay: three Founder Silvers. Title, body and joke
  reward may be lists of variants; one is picked per firing by a hash of the key, never the clock, so replay is exact.
  **Necromancy and manual events** (2026-10-03): a `revival` rule raises a paper that is 3+ years old and went a
  calendar year uncited (reads Scholar's `scholar_by_year`, needed in both snapshots; `tags: [mortality]` papers get death-free wording), and
  talks / grants / awards etc. are hand-appended to `data/achievements_manual.yml` as they happen (append-only; `--log`
  renders new ones). **Forward only**: no retrospective achievements except cumulative milestones (`career.*` ladders).
  Reviews are counted from the `/bob review` archive; publish the count only, never a journal or date (blind review).
  **Batch cards** (2026-12-23): three or more papers firing one per-paper rule in one refresh collapse into a single ledger entry with `count` and `papers`, shown as one (xN) card; mortality-tagged papers never join one; forward only. Any code that reads the ledger must handle an entry with `papers` and no `article`.
  **Journals and burst** (2026-12-23): snapshots carry a `venues` map and `career.venues`; a ladder counts distinct journals, `venue_repeat` fires on the 2nd / 3rd / 5th paper in one journal (name the journal, never rank it), and `burst` fires when a paper gains 4+ citations in a week. `early-cite` fires once when a paper is first cited while still in press or a preprint. `overtake` fires once per paper when it becomes the most cited outright (a tie is not a lead). `full-set` fires when every paper from one closed publication year (3+ papers) has been cited at least 1 / 10 / 25 times. `punch-card` adds a `bonus` line (not a card) to the entry that completes every fifth box of one type; ledger readers may meet a `bonus` field. `meta-count` (`trigger: ledger`) fires when the ledger itself reaches 25 / 50 / 100 / 250 and never counts its own cards; a joke reward may be a named item instead of a box. Rule fields `from: <date>` (no replay backfill), `when: {status: [...]}`, and `once: true` (dateless key, one card per paper).
  **Annual rules** (2026-12-16): `year_beat` (this year passes last year) and `year_first` (first calendar year to reach each 100 / 1000, Bronze / Silver Calendar Box) read `scholar.by_year` with stable ledger keys so Scholar jitter cannot re-fire them; they are small perks, not events. Details in `5_skilltree/ACHIEVEMENTS.md`.
- **Impact-factor pips** (2026-09-19): 1-3 gold dots inside a hex's top vertex mark the venue's Clarivate JIF in
  the JCR year **before** the article's year (`JIF_LAG`), at `IMPACT_TIERS` 5 / 10 / 25 in `build_tree.R`; the panel
  prints the number, the JCR year and the band definition for every node with a JIF, the tooltip a terse suffix.
  Data: `5_skilltree/data/jcr/jcr_<year>.csv` are raw JCR exports (Peter, via the TXST library; the JIF is
  proprietary, no package or API has the historic series) -> `build_journals.R` -> `data/journals.yml`
  (generated, never hand-edited) -> `build_tree.R`. Venues are matched on normalised title with an `ALIASES` map for
  CV spellings; do not rename venues on the CV for this. If the JCR year has no JIF (emerging-sources journals
  before JCR 2022) the **nearest** year is used and flagged, never "latest". New venue: re-export the year(s) it
  needs into `data/jcr/`, rerun both builders. Never show a JIF on the CV or in prose (voice rule above).
- Styles are the `.skilltree*` block at the end of `theme.scss`: a self-contained dark panel with
  `--st-*` tokens. Area colours come from `AREA_COL` in `build_tree.R` via `tree.json`; do not
  hardcode them in the qmd or SCSS.
- **The page is dark end to end** (2026-09-10): navbar, title, tree and footer all sit on `$ink`, the
  title block is centred over the figure, and the tree has no card edge. Mechanism: the page's
  `include-in-header` adds `page-dark` to `<html>` before first paint (no paper flash) and the
  `html.page-dark` block in `theme.scss` restyles the chrome. Reusable: any page can opt in the same
  way. Keep the name "Skill tree"; Peter decided the same day not to rename it to something literal.
- **Foreshadowing:** the Research page ends on a dark `.tree-card` (raw HTML in `research.qmd`,
  styles in `theme.scss`) so the visitor has seen the ink palette before the page flips. It is the
  only in-site link to the tree besides the navbar; keep it if the Research page is restructured.
- **Career ranks (2026-09-27):** `5_skilltree/data/ranks.yml` is an ORDERED chain (each entry evolves from the
  one above: Doctoral Student 2019 -> Postdoc 2020 -> Research Scientist 2024). `build_tree.R` decides the
  geometry (`meta.ranks`: a 38-unit bead on the right flank of the ring's year label, left if the right is
  taken, above as a loud-warning fallback) and `skilltree.js` draws `.rank-node` markers: art under an ink
  shade with a gold ring, flipped to article size on click, opening the `.sp-evo` class-change screen
  (previous sticker -> arrow -> new sticker; the first rank shows one hex). Deep links `#rank-<year>`. The
  key is `ranks`, never `career`, which already means an achievement with no article. Class names only, no
  level numbers; the character sheet's "Level 2" line stays hand-written. Art: `4_stickers/ranks.yaml`
  (one tier at a time; each later rank cites the previous framed final) -> `preview_candidates.R <id> --dir
  ranks --parent <prev>` -> `pick_rank.R <id> <n>`. Missing art falls back to `blank_dark` so the markers
  ship before the stickers exist.
- **Easter egg (2026-09-10):** clicking Peter's hex at the origin (or visiting `#me`) flips it and
  opens a joke RPG character sheet in the detail panel: Level 2 Research Scientist, Class: None,
  Race: Homeschooled, etc. The lines live in the `SHEET` object at the top of the panel section of
  `www/skilltree.js`, not in the YAML; edit them there. Keep it deadpan and in Peter's voice; do not
  advertise it in the legend.
- **Panel behaviour (2026-09-10):** a pinned hex grows to `--lit` (1.8) and is lifted into the SVG's
  top layer so welds and labels pass under it; `fitAroundPanel()` pads the wrap so the tree rescales
  clear of the drawer (1 s ease); the panel's Lineage section lists builds-on / built-on-by rows that
  open the connected article in place. Roles are lead and contributing only; co-lead was removed.
- **The CV's publication list is generated** (2026-09-09): `2_cv/_publications.qmd` is written by
  `5_skilltree/R/render_cv_pubs.R` from the same YAML and included by the CV. Never edit the
  publication block in `tanksley_cv.qmd` or the include by hand. Strings print verbatim from the
  YAML (`authors_cv` is the exact author line the CV shows), so fix wording in the YAML.
- **Adding a paper:** `Rscript 5_skilltree/R/add_article.R <DOI>` (CrossRef → new YAML entry; expect
  to fix Title Case and add Peter's middle initial), rate it in the Shiny app, then
  `build_tree.R` and `render_cv_pubs.R`, then commit YAML + `tree.json` + `_publications.qmd`. The
  home/research `.worklist` blocks are still hand-written.
- Preprints carry no blurb (Peter, 2026-09-09): the panel shows none, the app does not require one.

## Two-page CV (on demand, not maintained)

Peter, 2026-10-28: the two-page CV is built when an application needs one, not kept current. `2_cv/tanksley_cv_2page.qmd`
is a template that was accurate as of 2026-10-28. Do not update it when papers, talks or grants change; refresh it at build time.

1. Copy the template to a dated working copy for the application, or edit it in place if nobody needs the old one.
2. Refresh content from the sources of truth: publications from `5_skilltree/data/articles.yml` (or the generated
   `2_cv/_publications.qmd`), presentations, funding and awards from `2_cv/tanksley_cv.qmd`. The count lines
   ("N peer-reviewed articles", "N conference presentations and N invited talks") are counted from those files, never
   copied forward. Pick the selected publications and talks to fit the application.
3. Render locally: `quarto render 2_cv/tanksley_cv_2page.qmd --to typst`. The PDF lands beside the source (gitignored).
   Typst styling is in `2_cv/_cv2_header.typ`. Font is Helvetica Neue, local only, which is why `_quarto.yml` keeps the
   file off the site render and CI never builds it.
4. Check it is exactly two pages (`python3 -c "import pymupdf;print(pymupdf.open('2_cv/tanksley_cv_2page.pdf').page_count)"`),
   and trim the selected lists if it runs over.
5. Hand the PDF over (Desktop or wherever the application needs it). It never goes on the site.

Built originally for the 2026-10-06 research accelerator application (`logs/2026-10-06_two-page-cv-and-clone-sync.md`).

## Build gotchas

- **Cache-busted script src hides the file from Quarto.** `skilltree.qmd` loads
  `www/skilltree.js?v=...` so browsers refetch after an edit. The query string stops Quarto's
  resource discovery from matching the file, so `docs/www/skilltree.js` silently stops updating.
  `www/skilltree.js` is therefore listed under `project.resources` in `_quarto.yml`; keep it there.
  Bump the `?v=` value whenever the JS changes (2026-09-10).

- CV publication entries must be fenced divs (`::: {.pub-item}`), never raw single-line
  `<div>`; pandoc leaves those open and truncates the TOC. (Generated now; the generator emits them.)
- Raw HTML blocks go in ```` ```{=html} ```` fences or Quarto wraps each line in `<p>`.
- `row` as a class name collides with Bootstrap's grid.
- Headless Chrome screenshots at narrow widths overflow body text on every page; viewport
  quirk, not a layout bug.
- CI (`.github/workflows/publish.yml`) renders on push to `main`, including the pagedjs CV
  PDF, using the runner's preinstalled Chrome. Locally, `quarto render 2_cv/tanksley_cv.qmd` builds
  only the HTML; add `--to pdf` to rebuild the PDF.
- The pagedjs PDF is a standalone HTML render **without the site theme**, and Quarto's
  `when-format="html"` conditional is TRUE for it (pandoc's target is html). Anything screen-only in
  the CV must be hidden with a rule scoped to `.pagedjs_page` in `tanksley_cv.css`, as the hex band
  now is (it printed as seven broken-image alt texts on the PDF's last page from 2026-09-02 to 09-09).
- A `position: fixed` overlay written inside page content can never rise above the fixed-top navbar
  (z 1030): Quarto's content column is its own stacking context (`z-index: 998; opacity: .999`), so
  z-index inside it is capped. Portal the element to `<body>` from JS instead (the skill tree does
  this for its panel and tooltip).
