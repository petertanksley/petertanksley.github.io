# Achievements: the Dungeon Crawler Carl register, and how it maps here

Reference and design note for `data/achievements.yml` and `R/check_achievements.R`. Compiled 2026-09-19
from the DCC fan wiki (Floor 1 list, Achievement and Loot Box mechanics pages, individual achievement
pages; fetched through the wiki's MediaWiki API, the HTML being behind a Cloudflare wall) and Raymond
Camden's 2026-04-01 post, which generates DCC-style achievements with an LLM and is useful only for its
output shape (title / text / rewards list).

## The shape of an achievement in the books

Every one has four parts, in this order:

1. **Header.** `New achievement! <Title>.` The very first one a crawler gets reads
   `Congratulations! You've earned your first achievement: <Title>.`
2. **Title.** Short. Three shapes:
   - a label: *Early Adopter*, *Loner*, *Empty Pockets*, *Crazy Cat Lady*
   - a second-person past-tense statement of the feat: *You've Killed a Mob*, *You've Entered a Guildhall*,
     *You've Discovered and Read an Official Dungeon Sign*
   - a question or exclamation: *Why Aren't You Wearing Pants?*, *Boom!*, *Level-Up, Baby!*, *It Burns, Dunnit?*
3. **Body.** One to three sentences, second person. States the fact flatly, then mocks.
   - "You entered the dungeon wearing no pants. Dude. Seriously?"
   - "You are one of the first 5,000 Crawlers to enter a new World Dungeon. Sucker."
   - "You're a murderer! He probably had a family!"
   - "Congratulations. You know how to open doors."
   - "Wow. You can read. Whoopie."
4. **Reward line.** Always present, always begins `Reward:`. Two kinds:
   - a box: `Reward: You've received a Gold Apparel Box!` Six tiers, ascending: Bronze, Silver, Gold,
     Platinum, Legendary, Celestial. The box *type* is themed to the feat (Pet Box for the cat, Apparel Box
     for the pants, Weapon Box for fighting unarmed, Shoe Box for feet, Goblin Box for explosions,
     Survivor's Box for finishing a boss nearly dead, Asshole's Box for atrocities).
   - a non-box reward that is itself the joke:
     - "Reward: None! Haha. You are so dead."
     - "Reward: Leveling up is your job. You don't get rewards for doing your job."
     - "Reward: That sense of fulfillment you feel? That's reward enough."
     - "Reward: It's probably going to hit back."
     - "Reward: You're now a handsome son of a bitch. That's reward enough."

## What earns what

| Kind of feat | Example | Reward tier |
|---|---|---|
| Doing the routine thing | reaching level 2; entering a guildhall; taking damage | none, with mockery |
| First time you do X | first kill, first loot, first safe room, first magic gear | Bronze (occasionally Silver) |
| Doing X badly or oddly | no pants, no weapon, no supplies, punching a slime | Bronze to Gold, the joke sets the tier |
| Crossing a count | first 5,000 crawlers; >15 mobs in one attack; >1 ton in inventory | Silver to Gold |
| Being the *first crawler ever* to X | first to enter with a cat ("Trailblazing") | Legendary |
| Celestial | almost never awarded; bankrupts the host | reserve it |

Design principle stated outright on the mechanics page: the tutorial floors *drown* you in low-tier boxes for
mundane feats, so you keep playing; later, achievements get rare and personal. The System AI is
"always listening", and rewards or withholds at its discretion. Mockery is the constant; the box is optional.

## Mapping to this site

Our "floor" is the citation record and the publication list. Snapshots in `data/scholar/` are the only
sensor; rules in `data/achievements.yml` are the System AI.

**Structure per rule** (implemented 2026-09-19 in `data/achievements.yml`): `title`, `body` (one or two
sentences, the fact then the mock) and `reward`, which is either a joke line or `{type, tier}`; `tier` may be
a ladder of `{at, tier}` rungs read against the new value. `check_achievements.R` renders
`Reward: You've received a {tier} {type}!` for boxes, so only joke rewards are hand-written.

**Ledger** (implemented): `check_achievements.R --log` writes every fired achievement, fully rendered with
metric, old and new values, snapshot date, `key` (id + date, the page anchor), `paper` (title, for the byline),
`rank` (tier index; sorts within a date) and `featured` (from the paper), to `data/achievements_log.yml`
(committed). The site renders from the ledger, never from the rules. **Entries are archival** (Peter,
2026-09-27): once written they are never re-rendered, so a wording edit, a new variant (which shifts the hash pick)
or a moved rung applies only to achievements earned afterwards, as in the books. `--replay` re-runs every
consecutive snapshot pair but keeps every key already in the ledger verbatim, including entries today's rules would
no longer fire; it only renders and adds keys the ledger lacks (a rule added after the snapshots). `--replay --fresh`
is the one way to rewrite history from today's rules.

**Tier logic** (as implemented for the four current rules; extend by adding rules):

| Trigger here | Books analogue | Tier |
|---|---|---|
| `step` on h-index or i10 | levelling up, "your job" | none: a joke reward |
| `ladder` on h-index 15 / 20 / 25 / 30, and on i10 20 / 30 / 50 / 100 (added 2026-09-27) | crossing a count the committee notices | Silver, Gold, Platinum, Legendary; Committee Box |
| `ladder` on any single paper's citations, quarters 1 / 10 / 25 / 50 / 100 | first kill, then crossing counts | Bronze (lead-author papers only), Silver, Gold, Platinum, Legendary |
| `ladder` on a root paper's descendants (`lineage`, from `builds_on`), 1 / 3 / 5 / 10 | founding a guild | Silver, Gold, Platinum, Legendary; Heirloom Box |
| `round every: 100` on total citations | crossing a count | Silver at 100s, Gold at 500, Platinum at 1000 |
| `year_beat` on Scholar's per-year count (2026-12-16) | beating your own record | none: a joke reward, once a year |
| `year_first`, every 100 / every 1000, on a year's count (2026-12-16) | first time you do X | Bronze / Silver; Calendar Box |
| `revival` on a dormant paper's Scholar count (Necromancy, 2026-10-03; Scholar since 2026-10-10) | raising the dead | Gold, flat; Phylactery Box (Archive Box on mortality papers) |
| hand-logged events (`trigger: manual`, 2026-10-03) | Benefactor boxes, boss kills | talk Silver, grant Gold, award Platinum, media Bronze, IRB first try Legendary (tenure Celestial cut 2026-10-11) |
| `ladder` on `career.reviews` 10 / 25 / 50 / 100 | crossing a count | Bronze at every rung: reviews have a Bronze ceiling, ever |
| `ladder` on `career.articles` 10 / 20 / 30 / 50 / 100 | crossing a count | Bronze, Silver, Gold, Platinum, Legendary; Bibliography Box |
| `ladder` on `career.venues` 25 / 30 / 40 / 50, distinct journals (2026-12-23) | crossing a count | Bronze, Silver, Gold, Platinum; Masthead Box |
| `venue_repeat`: the 2nd / 3rd / 5th paper in one journal (2026-12-23) | doing X again | Bronze, Silver, Gold; Repeat Customer Box |
| `burst`: one paper gains 4+ citations in a week (2026-12-23) | several at one stroke | Bronze, flat; Momentum Box |
| `threshold` at 1 on a paper still in press or a preprint (`early-cite`, 2026-12-23) | finishing before it was assigned | Silver, flat; Advance Copy Box |
| `overtake`: a different paper becomes the most cited outright (2026-12-23) | beating something above your level | Gold, flat; Top Shelf Box |
| `full_set`: every paper from one closed publication year cited at least 1 / 10 / 25 times (2026-12-23) | clearing out a whole category | Bronze, Silver, Gold; Yearbook Box |
| `ledger`: the ledger itself reaches 25 / 50 / 100 / 250 entries (`meta-count`, 2026-12-23) | the system awarding itself | none: a named item |
| Celestial | never | nothing (tenure was the one; cut 2026-10-11, not on the tenure track) |

Peter, 2026-09-19: "attainable, not rock-star." With 30 papers (7 at zero, 8 at one to nine, 15 at ten to
ninety-nine, none at a hundred) the per-paper log10 rule is what keeps the dungeon noisy: seven papers are
one citation from Bronze, eight within a few of Silver, the leader at 64 has Gold in view. The single-paper
"first blood" rule was folded into it; the checker expands `articles.*.` metrics over every paper and picks
the box type from the paper's dominant area (Flask, Handcuff, Challenge Coin; Adventurer on a tie).

Why quarters, not log10 (2026-09-19): log10 left fifteen papers queued for Gold and nothing above it reachable.
Under quarters the next rungs spread 7 / 8 / 6 / 8 / 1 across Bronze to Legendary.

**Template review (Peter, 2026-10-11).** A milestone that fires silences its step joke for the same tick
(`suppresses:` on `h-index-milestone` and `i10-milestone`): one card per event. `review-done` was cut (a Bronze on every
review was noise; the 10 / 25 / 50 / 100 milestones carry reviews alone) and so was `tenure` (not on the tenure track;
Celestial is now awarded by nothing). The `grant` wording was made neutral so it fits intramural awards (no
indirect-cost jokes). Each award is its own event: two NIOSH pilots are two Grant Boxes.

**Percentile rule (retired 2026-10-10).** A ladder on OpenAlex's `cited_by_percentile_year` (97 / 98 / 99 / 100,
papers two calendar years old). Peter dropped OpenAlex entirely on 2026-10-10; Scholar has no equivalent ranking, so
the rule went with it and its one ledger entry (the 2023 Clinical Psychological Science paper, Gold, earned
2026-09-20) was removed by hand, the deliberate exception to "earned is earned". History in
`logs/skilltree/2026-10-10_drop-openalex.md`.

**First-citation Bronze is lead-author only** (Peter, 2026-09-20): a rung may carry `role:` and then exists only
for papers of that role, so a contributing-author paper's ladder starts at Silver, ten citations in. Seven papers
sat one citation from Bronze; that would have been the next flood.

**Founder** (Peter, 2026-09-20: "achievements for papers that are the start of a lineage"). `fetch_scholar.R`
writes `articles.<id>.lineage` into every snapshot: for a paper with no `builds_on` of its own, the number of
papers downstream of it (children, grandchildren ...); 0 for anything mid-lineage. The rule ladders it 1 / 3 / 5 /
10 = Silver / Gold / Platinum / Legendary, Heirloom Box. Lineage is static data, so this fires when a new paper
is added with a `builds_on`, i.e. on the refresh after `add_article.R`. The 2026-09-20 snapshot was backfilled
so the three existing roots (LEO mortality 2025, Gonzalez 2025, Raffington 2022; two descendants each) fired then.

**Necromancy** (Peter, 2026-10-01; built 2026-10-03). A paper is dormant at a snapshot when it is at least three
calendar years old and has no citations in the last complete calendar year *or* so far in the current one; the next
snapshot that shows its Scholar count rise, with the new citations landing in that window or later in its histogram,
raises it. The current-year condition keeps a paper that already woke up from firing again on every later snapshot;
the histogram condition guards against Scholar's merge/dedup jitter. One flat Gold box (no ladder on how long it was silent;
the body says how long, `{silent}`). A paper can rise again if it dies again, since the key carries the date. Data:
Scholar's per-paper histogram, `articles.<id>.scholar_by_year` (`{"2023": 4, ...}`; `{}` = never cited, `null` = no
Scholar row), with `scholar_by_year_n` recording the count it was fetched at so a failed fetch is retried rather than
left stale. Until 2026-10-10 this read OpenAlex `counts_by_year` (`by_year`, still in old snapshots, now ignored).
Snapshots before 2026-10-04 lack the Scholar histogram, so nothing fires across them. **Guardrail:** papers tagged
`mortality` in `articles.yml` (`tags`, a judgement field `extract_cv.R` preserves) take the rule's `by_tag` wording:
the paper wakes, is dusted off, turns up in the archive; never rising-from-the-dead imagery near a paper about people
who died. Same "first blood" problem as 09-19.

**Annual rules** (Peter, 2026-12-16: "track citations per year", "they need to not be a big deal"). Scholar's
histogram is an array of `{year, cites}` in `scholar.by_year`, which `dig()` cannot reach, so `year_beat` and
`year_first` read it directly in `check_achievements.R` (`annual()`), taking the year from the snapshot date. `year-beat`
fires once a year when the running count passes last year's total (a joke reward, no box). `year-century` / `year-thousand`
fire the first time any calendar year reaches a multiple of 100 / 1000 (a year first reaching 200 only counts if no
earlier year reached it; Bronze / Silver Calendar Box; a thousand silences the hundred in the same tick). Jitter guard:
Scholar's histogram wobbles by a cite or three (2025 read 127, then 123), so "first time" is judged against the highest
count any earlier year showed in any snapshot and against the peak the year had already reached, and the ledger key is
stable (`year-beat-<year>`, `year-century-<rung>`) so a dip and re-cross cannot add a second card. These are
career-level entries (no paper): they ride on the character sheet and, being featured, can be the homepage card.
Forward only: 2026 passed 2025's total before the first snapshot (09-18) and 2025's first 100 is pre-history, so
neither fires; the first `year-century` is 200 (2026-12-16) and the first `year-beat` arrives in 2027.

**Forward only** (Peter, 2026-10-03): achievements pop up as things happen. No dump of the past on entering the
dungeon. The one exception is a cumulative milestone (30th article, 50th review), which counts the whole history and
may fire once, at the rung already reached, on the first snapshot that records the count. Per-event rules on a new
metric carry `forward_only: true`, so they stay silent until the metric has a previous value.

**Manual achievements** (Peter, 2026-10-01; built 2026-10-03). `data/achievements_manual.yml` is append-only, one
entry per event `{kind, date, what, where, note?, approx?, slug?}`, logged as it happens (no CV backfill). Each
`kind` is a `trigger: manual` rule in `achievements.yml` (same register: title variants, fact then mock, reward).
`--log` renders events not yet in the ledger (key `<kind>-<date>-<slug>`, `source: manual`); `--replay` keeps them as
written like everything else. `approx: month | year` covers a date known only that precisely; the ledger then carries
`when`, which the page prints in place of a day, and a date group of events is labelled *Event*, not *Snapshot*.
Manual entries have no `article`, so they sit on the origin's character sheet. R&R and desk-reject kinds were
planned and dropped the same day (Peter: they would never get logged).

**Career counts and reviews** (2026-10-03). `fetch_scholar.R` writes `career: {articles, reviews}` into each
snapshot from `data/career.yml`: articles = CV-numbered entries in `articles.yml` (published + in press), reviews = rows
of the `/bob review` card's `## Archive` table, one per submitted round (so `/bob review done` is all it takes; history
back to 2024 reconstructed into the table 2026-10-03, 16 rounds). **Only the count is ever published**: no journal, manuscript id or submission date reaches the
snapshot, ledger or site, and a review achievement is dated to the refresh, because a public journal + date could let
an author identify a blind reviewer. If the card is unreachable, the previous count is kept with a warning.

**Box types**, themed to the feat as the books do. In use: Appendix Box (total citations), Flask Box /
Handcuff Box / Challenge Coin Box (per-paper, by domain, matching the phase stickers), Adventurer Box (tied
domains), Heirloom Box (starting a lineage), Committee Box (h-index and i10 milestones, 2026-09-27), Phylactery / Archive Box
(Necromancy), Reviewer 2 and Bibliography Boxes (career counts), and for manual events Podium, Grant (Benefactor
analogue: someone else paid), Laurel, Soundbite, Protocol and Tenure Boxes (2026-10-03). Not yet used: Coauthor Box, Postdoc Box (junk tier by definition).

**Rendering** (2026-09-20; Peter: gold numeral, career achievements on the origin, achievements separate from
the news stream). Four surfaces, all reading the ledger:

- `achievements.qmd` + `achievements-listing.ejs`: every entry as a system message (header, title, paper byline,
  body, Reward line) on the dark page, grouped by snapshot date, tier colour on the left rule, `#<key>` anchors,
  "Find the hex" linking to `skilltree.html#<article>`. Nav: Research ▸ Achievements.
- `index.qmd` + `achievement-home.ejs`: one dark card under News with the newest *featured* entry (the two
  biomarker papers are `featured: false` and never headline) and the total as a roman numeral. `news.yml` is
  untouched; a big achievement can also get a hand-written news line.
- The tree (`build_tree.R` → `tree.json` → `skilltree.js`): per paper `achievements {n, best, items}` drawn as a
  gold roman numeral upright in the hex's bottom corner, opposite the pips; an Achievements
  section in the panel (tier chip + title, linking to the page); the legend and a fourth stats-card figure.
- Career-level entries (no `article`: h-index, i10, total citations) ride on `meta.origin.achievements`:
  Achievements section on the character sheet only. No numeral on Peter's hex (Peter, 2026-09-27: every
  achievement is his, so a count there marks nothing).

Titles are the joke, as in the books ("Patient Zero.", "Please Stop Refreshing Google Scholar."), vaguely about
the feat and never the bare fact; the body carries the fact (Peter, 2026-09-20). The paper is named by the `paper`
field, printed as a byline on the page and card but not in the panel, which is already the paper.

**Journals** (Peter, 2026-12-23: "achievements for new journals? or repeat pubs in journals?"). `fetch_scholar.R` writes
`venues: {<journal>: {n, latest}}` into each snapshot (CV-numbered articles; the CV's own spelling of the venue) and the
distinct count as `career.venues`. Two rules. `journal-milestone` is an ordinary ladder on `career.venues`: a card per
new journal would fire on nearly every paper (23 of the first 29 were a first appearance), so new journals are counted,
not announced. `journal-repeat` uses the `venue_repeat` trigger: a journal's count reaching 2, 3, or 5; the card rides
on the newest paper in that journal; key `<rule>-<journal>-<rung>`, so once per journal per rung. Forward only: the
2026-12-21 snapshot was backfilled with the map (23 journals, five with repeats), so everything already true is silent
and the next paper is the first that can fire. Name the journal, never rank it.

**Burst** (Peter, 2026-12-23; item 2 of the pick-list). A paper that gains `at: 4` or more citations in a week. Two
guards: the gain is measured from the highest count the paper showed in any earlier snapshot (a Scholar dip and
recovery is not a burst), and over a gap longer than seven days it is scaled to a weekly rate. Snapshots closer
together than a week count as they are. `paper-cited` suppresses it for the same paper, so a paper that crosses a rung
and bursts in one refresh gets the rung card only. `from: 2026-12-23` keeps `--replay` from handing out bursts for
weeks before the rule existed (one would have fired, 2026-10-11). The pick-list said the histogram would guard this;
it cannot, because a Scholar merge moves the histogram too, so the peak guard replaced it. Mortality papers take
plainer wording through `by_tag`.

**Ahead of schedule** (Peter, 2026-12-23; item 3 of the pick-list). `early-cite`: a paper's first citation arrives
while `articles.yml` still lists it as `in_press` or `preprint`. Three small rule fields make it work: `when: {status:
[...]}` restricts a per-paper rule by status (read from `articles.yml`, like year and venue; `{status}` fills as "in
press" / "a preprint"), `once: true` drops the date from the key so the card is earned once per paper however Scholar
wobbles, and `from:` keeps `--replay` from backfilling it. It suppresses `paper-cited` for the same paper, so a
lead-author paper gets this Silver in place of its first-citation Bronze, not both. The two preprints were already
cited when the rule was adopted and stay silent; the two in-press papers have no Scholar row yet and can earn it.
`--replay` now also drops a second firing of a key already used earlier in the same run.

**Achievements about achievements, and named items** (Peter, 2026-12-23; items 6 and 8 of the pick-list). `meta-count`
uses the `ledger` trigger: it reads no snapshot and fires when the count of achievements in the ledger reaches a number
in `at`. The count is the one the site shows (a batch card counts once per paper) minus these cards themselves, so one
can never trigger the next; the card is dated to the entry that crossed the line and keyed `<rule>-<count>`. It is
career-level, so it sits on the character sheet. Its rewards are **named items**: a joke reward may hand over one
specific, slightly disappointing object ("You've received a ...") where the books hand over a souvenir hat. No code
was needed for that, only wording; `h-index-up`, `i10-up` and `year-beat` each gained one item variant. Because a new
variant shifts the hash pick, it changes which line future firings draw, never an earned one.

**Overtake** (Peter, 2026-12-23; item 4 of the pick-list). Fires when a paper becomes the most cited outright: strictly
ahead of every other paper in the new snapshot and not strictly ahead in the old one. A tie at the top is not a lead,
so nothing fires until it breaks. The card rides on the new leader's hex and the key is `overtake-<article>`, no date:
each paper can take the lead once, ever, so two papers trading places on Scholar jitter produce at most one card each.
The lead did not change in any of the first 18 snapshot pairs (68 against 48 when adopted). The rule's `metric` is the
label `articles.leader`, deliberately not `articles.*.`, which would expand it into one rule per paper (the first cut
did exactly that and fired 31 cards in a test). Wording is kind to the paper that was passed, and `by_tag` gives a
mortality paper plain wording. An unfeatured paper taking the lead cannot headline the homepage (`featured` comes from
the paper).

**Full set** (Peter, 2026-12-23; item 5 of the pick-list). `full-set` fires when every CV-numbered paper from one
publication year has been cited at least once, ten times, or 25 times, and in the old snapshot they had not all got
there. Only closed years (before the snapshot's year) with at least `min_n: 3` papers count, so 2020 and 2021 (one
paper each) never qualify and 2026 becomes eligible in 2027. Career-level, on the character sheet; key
`full-set-<year>-<rung>`, once ever. A paper the old snapshot did not know is left out of the old check, so adding an
already-cited paper to a year that was complete all along fires nothing; a jump over two rungs fires the higher only.
When adopted: 2019 and 2023 already complete at ten, 2022 and 2024 each one paper short of it, 2025 complete at one.
No paper is attached, so there is no `by_tag`: the wording must sit over a year that includes mortality papers and
stays on the counting (no roll-call or all-accounted-for phrasing).

**Punch card** (Peter, 2026-12-23; item 7 of the pick-list, the last). Not a card: the ledger entry that brings one
box type to a multiple of five (the fifth Podium Box, the tenth Flask Box) gains a `bonus` line, printed under the
Reward line on the achievements page and the homepage card. One rule, `punch-card` (`trigger: punch`, `every: 5`,
variants in `bonus:`, fills `{box} {n} {nth}`). Boxes are counted across the ledger in order, a batch card
contributing one per paper. Only entries being added are stamped, so nothing already earned changes; when adopted the
most-collected type stood at three. The tree panel does not show the line.

**Batch cards** (Peter, 2026-12-23; from the full wiki list, where seven of one achievement arrive as a single card
marked x7). When one per-paper rule fires for three or more papers in the same refresh (`BATCH_MIN` in
`check_achievements.R`), the checker writes ONE ledger entry instead of N: key `<rule>-<date>`, `count`, and `papers`
(one row per paper with its own tier, box, old and new values). The wording comes from the rule's `batch:` block
(`{n}` = how many; variants allowed), the Reward line is assembled from the papers' boxes, and the card takes the best
tier in the group. A rule without a `batch:` block never collapses (`paper-cited`, `paper-lineage` and `necromancy`
have one). Guardrails: a paper tagged `mortality` (`BATCH_SOLO`), or one whose `by_tag` wording applied, always keeps
its own card, so a shared joke can never land on it; and a firing whose individual key is already in the ledger stays
individual, and a paper already listed in a ledger batch never fires again on its own for that rule and date, so
`--replay` neither re-collapses nor re-splits history, whatever the rules say today. Forward only: the three Founder cards of
2026-09-20 stay three cards. Surfaces: the page prints (xN) and lists the papers, each linking to its hex; the
homepage card prints (xN) and counts the total by papers; `build_tree.R` unpacks a batch so every paper in it gets its
own numeral and a panel row linking to the shared card. Write batch wording that could sit over any of the papers.

**Variation** (Peter, 2026-09-20: "vary the language up so the same achievement doesn't have identical text").
`title`, `body` and a joke `reward` may each be a list of variants; the checker picks one per firing with a
hash of the achievement key (rule + paper + snapshot date), so the same feat reads differently across papers and
dates while `--replay` reproduces the ledger exactly. Peter asked for the clock as the seed; refused, because a
clock seed would rewrite every past achievement on replay. Three variants each at present; add more freely.

**Voice guard.** The books swear and go crude; this site is dry, not zany (CLAUDE.md). Keep the fact-then-
mock rhythm, drop the profanity. Never sass about responders dying; sass about the job, the appendix,
peer review, and Peter.

## Sources

- https://dungeon-crawler-carl.fandom.com/wiki/Floor_1_Achievements (and `/wiki/Achievement`, `/wiki/Loot_Boxes`,
  individual achievement pages). HTML is Cloudflare-walled; `api.php?action=parse&page=<Title>&prop=wikitext`
  serves the wikitext without a challenge.
- https://www.raymondcamden.com/2026/04/01/youve-gained-a-new-achievement
