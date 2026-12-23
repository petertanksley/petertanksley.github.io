# 2026-12-22: trigger patterns from the full DCC achievement list (pick-list, nothing built)

Peter saved the wiki's Achievement page as a PDF (filed, gitignored, at
`5_skilltree/refs/dcc_wiki_achievements_2026-12-22.pdf`; about 150 achievements across eleven floors). This note
mines it for **mechanics we lack**. No wording is taken from it: the titles and bodies are the novels' prose, and
anything built from this list gets written fresh in the site's voice. Book analogues are named by title only.

Status 2026-12-23: Peter likes all eight. Built: 1 (batch cards) and 2 (burst, with a peak guard in place of the
histogram guard proposed below), 3 (cited while in press), 4 (overtake), 5 (full set), 6 (ledger-count card), and 8 (named-item rewards). 7 (punch card) last. All eight are built. See `2026-12-23_batch-cards.md` and `2026-12-23_journals-and-burst.md`.

Frequency figures come from the 19 snapshots on file (2026-09-18 to 12-21, 18 consecutive pairs).

## Recommended three

| # | Mechanic | Book analogue | Sensor | Code | How often | Guards |
|---|---|---|---|---|---|---|
| 1 | **Collapse repeats into one card.** When one rule fires for several papers in the same refresh, show a single card marked (xN) that lists the papers, instead of N cards. | *Fight the Power! (x7)* | The checker's own firing list for a snapshot pair | New: a grouping pass in `check_achievements.R`, a list of papers on the ledger entry, small changes to the listing template and to how `build_tree.R` counts numerals | Adds no cards; removes them. This is the direct answer to the 12-at-once refresh of 2026-09-20 | Each paper must still get its own numeral on its hex; mortality-tagged papers cannot share a card whose wording they could not carry alone |
| 2 | **Burst.** One paper picks up several citations inside a single refresh. | *Three Cheers for Slaughter* (several at one stroke) | `articles.<id>.scholar`, new minus old; `{delta}` already exists | New trigger `burst` with `at:` and a per-week normalisation, because manual refreshes make some gaps one day and others ten | At +4 in a week: once in 18 pairs. At +3: twice. So roughly quarterly at +4 | A Scholar merge can fake a jump; require the paper's histogram to account for the gain, as Necromancy does. Needs `by_tag` wording for mortality papers |
| 3 | **Ahead of schedule.** A paper is cited while it is still in press or a preprint. | The quest finished before it was handed out | `status` in `articles.yml` plus `articles.<id>.scholar` reaching 1 | Small: a `when:` condition on status in the per-paper expansion | Rare. Two in-press papers have no Scholar row yet; both preprints are already cited, so forward-only keeps them silent | One card per paper, ever (stable key). Any role, since it is about timing, not the first-citation Bronze |

## Worth considering

| # | Mechanic | Book analogue | Sensor | Code | How often | Guards |
|---|---|---|---|---|---|---|
| 4 | **Overtake.** A different paper becomes the most cited. | Beating something above your level | Rank order of `articles.*.scholar` | New trigger | The leader changed in none of 18 pairs. Leader 68, runner-up 48, so perhaps one firing in the next year or two | Stable key per new leader so a tie flickering back and forth cannot re-fire; a `featured: false` paper taking the lead must not headline the homepage |
| 5 | **Full set.** Every paper from one publication year has been cited (or has reached ten). | Clearing out a whole category at once | `articles.*.scholar` grouped by `year` from `articles.yml` | New trigger | A handful, ever. 2022 and 2024 are each one paper short of all-at-ten; 2026 has five of ten cited | Forward-only: years already complete stay silent. Adding a paper to a finished year re-opens it, so key on year plus rung and fire once |
| 6 | **Achievements about achievements.** A card when the ledger itself reaches 25, 50, 100 entries. | The system awarding one mostly to itself | Length of `achievements_log.yml` | Tiny | Ledger holds 10 after three months, so the first would arrive around mid-2027 | Must not count itself; joke reward, no box |
| 7 | **Punch card.** The fifth box of one type earns something extra. | The pick-it-up-four-more-times promise | Ledger counts by box type | Small, in the render step | Low: the most common type has appeared a few times | Decide whether it is a second card or a line added to the fifth one; the second is quieter |
| 8 | **Named-item rewards.** A reward that is a specific silly object instead of a box or a shrug. | The souvenir hat, the earplugs, the sushi kit | None | **None**: `reward` already accepts free text, so this is wording only | No change in volume | Voice only. Cheapest thing on this page |

## Not detectable as things stand

- **Quiet streaks and "nothing happened"** (a floor survived without doing the usual thing). The weekly job runs
  `fetch_scholar.R --skip-unchanged`, which writes no snapshot in a quiet week, so the checker cannot see a quiet
  week at all. Would need the job to record that it ran.
- **Doing it oddly, with a box upgrade** (*Hadji*, *Bandit*). Scholar gives counts, not who cited or how, so there
  is no odd route to detect.
- **First N in the world** (*Early Adopter* and the first-five and first-ten family). No comparison population.

## Considered and set aside

- **Failure achievements** (failed quests, last place, won by default). They would have to be hand-logged, and
  R&R and desk-reject kinds were dropped on 2026-10-03 for exactly that reason.
- **The rescinded achievement** (one removed after the fact). A Scholar dedup that drops a count below a rung is
  the natural trigger, and per-paper counts did drop in 3 of 18 pairs, but revoking collides with "earned is
  earned". A new card that merely remarks on the drop would fire on Scholar noise.
- **Warnings and nudges** ("one citation from the next rung"). Pure volume.
- **Retroactive awards** (the batch handed over late): forward-only rules them out.
- Anything keyed to venue prestige, anything about reviews beyond the count, and anything Celestial: existing rules
  already settle these.
- The large share of the list that is violence, kills and casualties has no clean analogue on a site whose subject
  includes mortality, and is not mapped.

## Observations about the register, for wording later

- Bodies in the later floors run long: some are a full digression that only reaches the feat in the last line.
  Ours are capped at two sentences; an occasional long one for a rare event (an award, a Legendary) would be in
  keeping.
- A reward line sometimes fakes "nothing" and then reverses. Usable once, for something big.
- Some rewards change the interface (a new tab, markers on the map) instead of handing over a box. The tree could
  do the same: a rare achievement that unlocks something visible on a hex.
