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

## Later the same day: cited while in press (pick-list item 3)

- `early-cite`: first citation while `articles.yml` lists the paper as `in_press` or `preprint`. Flat Silver Advance
  Copy Box, once per paper, replaces the first-citation card for that paper in the same refresh.
- New rule fields: `when: {status: [...]}`, `once: true` (dateless key), plus `{status}` as a fill-in.
- Found while testing: on `--replay`, a dateless key that fired twice (count 1, then 0, then 1 again) was written
  twice. Replay now skips a key already used earlier in the run. This also covers the journal-repeat keys.
- Verified on a synthetic chain: in-press lead paper 0 to 1 gave the Silver and no Bronze; in-press paper with no
  Scholar row going to 2 gave the Silver; an already-cited preprint, nothing; published papers, the usual cards; a
  drop to 0 and return to 1, no second card under `--log` or `--replay`. The batch and journal/burst suites re-run
  clean. `--replay` over the 19 real snapshots: ledger identical.
- Wording is Bob's draft, unreviewed, like the rest of today's.

## Later still: ledger-count card and named-item rewards (pick-list items 6 and 8)

- `meta-count` (`trigger: ledger`): a card when the ledger reaches 25 / 50 / 100 / 250 achievements. Counts as the site
  does, excludes its own cards, dated to the entry that crossed, keyed `meta-count-<count>`. Ledger is at 10.
- Named items: wording only. One item variant added to `h-index-up`, `i10-up`, and `year-beat`; `meta-count` uses items
  for all three of its rewards.
- Verified with the thresholds temporarily at 12 / 13 against the batch test ledger (10 real + 2 solo + one x4 batch):
  both fired once, with the batch counted as four; a second `--log` added nothing; `--replay` kept both as written.
  Thresholds restored to 25 / 50 / 100 / 250. Real dry run: nothing fires. Real `--replay`: ledger identical.
- Wording is Bob's draft, unreviewed.

## Overtake (pick-list item 4)

- `overtake` trigger: a paper becomes the most cited outright. Flat Gold Top Shelf Box, card on the new leader, key
  `overtake-<article>` (once per paper, ever), `from: 2026-12-23`. A tie is not a lead.
- First cut used `metric: articles.*.scholar`, which the checker expands per paper: a test fired 31 identical cards.
  The metric is now the label `articles.leader`.
- Verified on a synthetic chain: tie at the top, nothing; one ahead, the card; the old leader retaking it, its own one
  card; the first paper leading again, no second card; a mortality paper taking the lead, the plain wording.
  `--replay` stable. Real dry run: nothing. Real `--replay`: ledger identical. Earlier suites re-run clean.
- Wording is Bob's draft, unreviewed.

## Full set (pick-list item 5)

- `full_set` trigger: every CV-numbered paper from one closed publication year (three or more papers) cited at least
  1 / 10 / 25 times. Yearbook Box, Bronze / Silver / Gold. Career-level, key `full-set-<year>-<rung>`, `from: 2026-12-23`.
- Verified on a synthetic chain: 2022's last paper reaching ten gave Silver; 2026 closing with uncited papers, nothing;
  all of 2026 jumping past one and ten in a single refresh gave one card (ten) and a x4 batch for the papers; 2024
  reaching ten gave Silver. Real dry run: nothing. Real `--replay`: ledger identical. Earlier suites clean.
- Wording changed once after reading the output: "fully accounted for" and "All Present." read like a roll call, which
  is the wrong echo on this site. Now "Every member of the class of ..." and "No Stragglers."
- Seen, not fixed: after a batch card is in the ledger, a later `--replay` writes it at the end of its date group
  instead of where it was. Same content; the page sorts by date and tier, so nothing visible changes.
- Wording is Bob's draft, unreviewed.

## Punch card (pick-list item 7, the last)

- `punch-card` (`trigger: punch`, `every: 5`): the entry that completes every fifth box of one type gains a `bonus`
  line under its Reward. Not a card, so no added volume. `achievements-listing.ejs`, `achievement-home.ejs`, and
  `theme.scss` print it.
- Verified: four extra test talks on a copy of the real ledger put the bonus on the third (the fifth Podium Box) and
  nowhere else; a second `--log` and a `--replay` left it as written; with `every` temporarily at 2, a batch card whose
  papers took a type past a multiple was stamped once. `every` restored to 5. Achievements page rendered against the
  test ledger: the line prints and the grid holds. Real ledger restored, unchanged; real `--replay` identical.
- Not seen rendered: the bonus line on the homepage card (the newest test entry was not the stamped one). Same
  template pattern as the page.
- A punch-card line can land under a mortality paper's card. It jokes about coupons and boxes, never the paper, which
  the voice rule allows; flagged for Peter in case he would rather it skip those cards.
- Wording is Bob's draft, unreviewed. That is the whole pick-list built.
