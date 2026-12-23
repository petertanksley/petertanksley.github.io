# 2026-12-23: journal achievements and burst

Peter asked whether there were achievements for new journals or repeat publications in a journal (there were none),
then: "knock out the journal one, then let's do burst." Both journal rules were built, since they were proposed as a pair.

## Journals

- `fetch_scholar.R` now writes `venues: {<journal>: {n, latest}}` and `career.venues` into each snapshot (and so into
  `www/scholar.json`), and the quiet-week fingerprint includes the per-journal counts.
- `journal-milestone`: ladder on distinct journals, 25 / 30 / 40 / 50, Masthead Box. At 23 now, so two new journals away.
- `journal-repeat` (`venue_repeat` trigger): 2nd / 3rd / 5th paper in one journal, Repeat Customer Box, card on the
  newest paper in that journal.
- The 2026-12-21 snapshot and `www/scholar.json` were backfilled by hand with the map (text insertion, nothing else in
  the files touched), so the five existing repeats are silent and next Monday's quiet-week check does not write a
  snapshot just because the field is new.
- Not built: a card per new journal. 23 of 29 papers were a first appearance; it would be noise.

## Burst

- `burst` trigger, `at: 4` per week, flat Bronze Momentum Box. Gain measured from the paper's earlier peak; scaled to a
  weekly rate over gaps longer than seven days; `paper-cited` suppresses it for the same paper; `from: 2026-12-23`.
- New general rule field `from:`. Without it a `--replay` would have added a burst for 2026-10-11.
- `suppresses` on a per-paper rule now also silences the named per-paper rules for the same paper.

## Verified

Synthetic chain (12-21, 12-24, 12-28) replayed into an empty ledger: a journal going 1 to 2 gave Bronze, 2 to 3
Silver, 3 to 4 nothing, two brand-new journals nothing, 23 to 25 distinct journals the Masthead Bronze; +4 gave a
burst, +3 nothing, a dip of 4 then recovery nothing, +4 across a rung the rung card only, a mortality paper the plain
wording. A 35-day gap with +4: nothing. `--replay` over the 19 real snapshots: ledger identical, nothing added. Live
dry run of the fetcher: 29 articles, 19 reviews, 23 journals.

## Open

All wording (batch, journal, burst) is Bob's draft. Peter has not reviewed it.
