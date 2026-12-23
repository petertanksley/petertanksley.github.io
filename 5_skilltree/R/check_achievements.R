# check_achievements.R — diff citation snapshots against data/achievements.yml, render what fires as a Dungeon
# Crawler Carl system message (title / body / Reward line), and optionally write it to the ledger.
#
# Usage (from repo root):
#   Rscript 5_skilltree/R/check_achievements.R                 dry run: print what would fire (newest two snapshots)
#   Rscript 5_skilltree/R/check_achievements.R --log           also append to data/achievements_log.yml
#   Rscript 5_skilltree/R/check_achievements.R --replay        re-run every consecutive snapshot pair; entries already in the
#                                                              ledger are PRESERVED verbatim (an achievement, once earned, is
#                                                              archived), only keys never seen before are rendered and added
#   ... --replay --fresh                                       the old behaviour: discard the ledger and re-render everything
#                                                              from today's rules (deliberately rewrite history)
#   Rscript 5_skilltree/R/check_achievements.R --dir <dir>     snapshots elsewhere (tests)
#   ... --ledger <file>                                       ledger elsewhere (tests)
#   ... --manual <file>                                       manual-event file elsewhere (tests)
# Triggers: step (any increase), round (crosses a multiple of `every`), threshold (reaches `at` once),
# log10 (reaches a new power of ten), ladder (reaches a rung `at` of the reward tier ladder that old had not),
# year_beat / year_first (this year's count passes last year's total / first reaches a multiple of `every` no earlier year
# reached; read scholar.by_year, stable keys), revival (a dormant paper's count rises; reads articles.<id>.scholar_by_year), manual (never fires from snapshots: a
# template for hand-logged events in data/achievements_manual.yml, rendered and merged by --log and --replay),
# venue_repeat (the 2nd / 3rd / 5th paper in one journal; reads the snapshot's `venues` map, stable keys), burst (a paper
# gains `at` or more citations in a week, measured from its earlier peak), overtake (a paper becomes the most cited
# outright; once per paper), full_set (every paper from one closed publication year has reached a rung), punch (no card: a `bonus` line on the entry that completes every Nth box of a type), ledger (the ledger's own count reaches a
# number in `at`; see meta_cards()).
#
# The ledger is committed: every fired achievement is written out in full (rendered text, metric, old and new
# values, snapshot date) with a `key` (<id>-<date>) that the site uses as the anchor. The site renders from the
# ledger, never from the rules (build_tree.R puts per-paper counts on the hexes; achievements.qmd lists it;
# index.qmd shows the latest). Re-running --log for the same snapshot pair is idempotent. Entries are archival
# (Peter, 2026-09-27): once in the ledger they are never re-rendered, so a wording edit, a new variant (which shifts the
# hash pick) or a moved rung applies only to achievements earned afterwards. --replay backfills keys the ledger lacks
# (e.g. a rule added after the snapshots) and keeps everything else as written; --fresh is the one way to rewrite.
# Batch cards (2026-12-23): BATCH_MIN or more papers firing one per-paper rule in one snapshot pair become a single
# entry with `count` and `papers`; see collapse_batches() below.
# Register and tier logic: 5_skilltree/ACHIEVEMENTS.md. Exit 0 always; with < 2 snapshots it says so.

suppressPackageStartupMessages({ library(here); library(yaml); library(jsonlite); library(purrr); library(stringr) })
args      <- commandArgs(trailingOnly = TRUE)
do_log    <- "--log" %in% args
do_replay <- "--replay" %in% args
do_fresh  <- "--fresh" %in% args
snap_dir  <- if (any(i <- args == "--dir")) args[which(i)[1] + 1] else here("5_skilltree", "data", "scholar")
RULES     <- here("5_skilltree", "data", "achievements.yml")
LEDGER    <- if (any(j <- args == "--ledger")) args[which(j)[1] + 1] else here("5_skilltree", "data", "achievements_log.yml")
MANUAL    <- if (any(k <- args == "--manual")) args[which(k)[1] + 1] else here("5_skilltree", "data", "achievements_manual.yml")
TIERS     <- c("Bronze", "Silver", "Gold", "Platinum", "Legendary", "Celestial")
BATCH_SOLO <- "mortality"   # papers carrying one of these tags never join a batch card: they always keep a card of their own
BATCH_MIN <- 3L   # (Peter, 2026-12-23) this many papers firing one rule in one refresh collapse into a single (xN) card

rules <- read_yaml(RULES)
arts  <- read_yaml(here("5_skilltree", "data", "articles.yml")); arts <- set_names(arts, map_chr(arts, "id"))
AREA_NAMES <- c(biosocial = "biosocial", criminology = "criminology", responders = "responders")
dominant <- function(a) { ar <- unlist(a$areas[names(AREA_NAMES)]); if (!length(ar) || sum(ar == max(ar)) > 1) "mixed" else names(ar)[which.max(ar)] }

# a rule whose metric contains `articles.*.` expands to one rule per article in articles.yml; the paper's title, venue,
# year and dominant area fill {paper} {venue} {year} and pick the box type when `reward.type` is a map by area
expand <- function(r) {
  if (is.null(r$metric) || !str_detect(r$metric, fixed("articles.*."))) return(list(r))
  map(arts, function(a) { e <- r; e$metric <- str_replace(r$metric, fixed("articles.*."), paste0("articles.", a$id, "."))
    e$id <- paste(r$id, a$id, sep = "-"); e$base <- r$id; e$paper <- a; e })
}
rules <- flatten(map(rules, expand))
manual_rules <- keep(rules, ~ identical(.x$trigger, "manual")); manual_rules <- set_names(manual_rules, map_chr(manual_rules, "id"))
rules <- discard(rules, ~ identical(.x$trigger, "manual"))
meta_rules <- keep(rules, ~ identical(.x$trigger, "ledger")); rules <- discard(rules, ~ identical(.x$trigger, "ledger"))
punch_rule <- keep(rules, ~ identical(.x$trigger, "punch")); rules <- discard(rules, ~ identical(.x$trigger, "punch"))
punch_rule <- if (length(punch_rule)) punch_rule[[1]] else NULL
files <- sort(list.files(snap_dir, pattern = "^\\d{4}-\\d{2}-\\d{2}\\.json$", full.names = TRUE))
if (length(files) < 2) cat("no previous snapshot in", snap_dir, "; nothing to compare, manual events only\n")
date_of <- function(f) str_remove(basename(f), "\\.json$")

dig  <- function(x, path) { for (k in str_split_1(path, fixed("."))) { x <- x[[k]]; if (is.null(x)) return(NA) }; if (is.null(x)) NA else as.numeric(x) }
fill <- function(tpl, o, n, a = NULL, extra = NULL) {
  vals <- c("{old}" = format(o), "{new}" = format(n), "{delta}" = format(n - o), "{times}" = if (n == 1) "once" else paste(format(n), "times"),
            "{s}" = if (n == 1) "" else "s")                                 # a plural
  if (!is.null(a)) vals <- c(vals, "{paper}" = a$title, "{venue}" = a$venue %||% "", "{year}" = format(a$year),
                             "{status}" = switch(a$status %||% "published", in_press = "in press", preprint = "a preprint", "published"))
  if (length(extra)) vals <- c(vals, set_names(unlist(extra), paste0("{", names(extra), "}")))   # {silent}; manual {what} {where} {note}
  str_replace_all(str_squish(tpl), fixed(vals))
}
# variants: title / body / joke reward may be a vector of alternatives; one is picked per firing, seeded from the
# achievement key so the same paper on the same date always reads the same and --replay is exact. Never the clock.
hash32 <- function(s) { h <- 0; for (c in utf8ToInt(s)) h <- (h * 31 + c) %% 2147483647; h }
pick   <- function(x, key, salt) if (length(x) <= 1) x else x[[hash32(paste(key, salt)) %% length(x) + 1]]
# log10 rungs: 1, 10, 100, 1000 ...; zero sits below the first rung
rung <- function(x) if (x < 1) -1 else floor(log10(x))

# the rungs of a rule's ladder that apply to this paper: a rung with `role:` exists only for papers of that role
rungs_of <- function(r) { rw <- r$reward$tier; if (is.character(rw)) return(list())
  keep(rw, ~ is.null(.x$role) || (!is.null(r$paper) && identical(r$paper$role, .x$role))) }
# the Reward line: a joke string, or a box whose tier is fixed or read off a ladder against the new value
reward_of <- function(r, o, n, key, extra = NULL) {
  rw <- r$reward
  if (is.character(rw)) { txt <- fill(pick(rw, key, "reward"), o, n, r$paper, extra); return(list(text = if (str_starts(txt, "Reward:")) txt else paste("Reward:", txt), tier = NA, box = NA)) }
  if (is.null(rw$type)) stop("rule ", r$id, ": reward must be text or {type, tier}")
  type <- if (is.character(rw$type)) rw$type else {                       # a map by dominant area, with a `mixed` fallback
    d <- if (is.null(r$paper)) "mixed" else dominant(r$paper); rw$type[[d]] %||% rw$type[["mixed"]] %||% stop("rule ", r$id, ": no box type for area ", d) }
  tier <- if (is.character(rw$tier)) rw$tier else {
    ladder <- keep(rungs_of(r), ~ n >= .x$at); if (!length(ladder)) stop("rule ", r$id, ": no ladder rung at or below ", n)
    ladder[[which.max(map_dbl(ladder, "at"))]]$tier }
  if (!tier %in% TIERS) stop("rule ", r$id, ": unknown tier '", tier, "'")
  list(text = sprintf("Reward: You've received %s %s %s!", if (grepl("^[AEIOU]", tier)) "an" else "a", tier, type), tier = tier, box = type)
}

# by_tag: a rule may carry {<tag>: {title, body, reward}} overrides, used when the paper carries that tag in
# articles.yml (`tags`). The first matching tag wins. Mortality papers draw death-free Necromancy wording this way.
tagged <- function(r) {
  if (is.null(r$by_tag) || is.null(r$paper)) return(r)
  hit <- intersect(names(r$by_tag), unlist(r$paper$tags)); if (!length(hit)) return(r)
  ov <- r$by_tag[[hit[1]]]; for (f in names(ov)) r[[f]] <- ov[[f]]; r$tag_hit <- TRUE; r
}
# Necromancy (2026-10-03). A paper is dormant at the old snapshot when it is at least `min_age` calendar years old
# then and has zero citations in each of the last `dormant_years` complete calendar years AND so far in the current
# one (so a paper that already woke up does not fire again on every later snapshot). It revives when its count rises
# and the new snapshot's histogram shows the citations landing in or after that window (guards Scholar's merge/dedup
# jitter). Reads Scholar's per-paper histogram, scholar_by_year (OpenAlex counts_by_year until 2026-10-10). Needs it in
# BOTH snapshots: snapshots before 2026-10-04 lack it, so nothing fires across them. Returns NULL (no fire) or the
# number of complete calendar years the paper had been silent, read back as far as the histogram and its age allow.
revived <- function(r, old, new, old_date, new_date, o, n) {
  if (is.na(o) || is.na(n) || n <= o || is.null(r$paper)) return(NULL)
  Y <- as.integer(substr(old_date, 1, 4)); pub <- r$paper$year
  if (Y - pub < (r$min_age %||% 0)) return(NULL)
  by_o <- old$articles[[r$paper$id]]$scholar_by_year; by_n <- new$articles[[r$paper$id]]$scholar_by_year
  if (is.null(by_o) || is.null(by_n)) return(NULL)
  cites <- function(by, yrs) map_dbl(as.character(yrs), ~ as.numeric(by[[.x]] %||% 0))
  window <- (Y - (r$dormant_years %||% 1)):Y
  if (any(cites(by_o, window) > 0)) return(NULL)
  if (!any(cites(by_n, min(window):as.integer(substr(new_date, 1, 4))) > 0)) return(NULL)
  silent <- 0L                                               # cap the look-back at ten years
  lo <- max(pub + 1, Y - 10)
  if (Y - 1 >= lo) for (y in (Y - 1):lo) { if (cites(by_o, y) > 0) break; silent <- silent + 1L }
  max(silent, 1L)
}

# Annual rules (Peter, 2026-12-16). Scholar's per-year histogram is an ARRAY of {year, cites} in each snapshot
# (scholar.by_year), so dig() cannot reach it; these two triggers read it directly. The year is the NEW snapshot's
# calendar year, never the clock. Both are forward-only (a snapshot without by_year is skipped, never zero-filled) and
# jitter-proof: Scholar's histogram wobbles by a cite or three (2025 read 127, then 123), so "first time" is judged
# against the PEAK the year had reached in every earlier snapshot, and the ledger key is stable (rule + rung/year).
#   year_beat   this year's running count passes last year's total (once a year)
#   year_first  this year's count reaches a multiple of `every` that NO earlier calendar year ever reached (the best
#               prior year is the highest count any earlier year showed in any snapshot, so a dip cannot re-fire it)
snap_cache <- new.env()
snap_of    <- function(f) { k <- basename(f); if (is.null(snap_cache[[k]])) snap_cache[[k]] <- read_json(f); snap_cache[[k]] }
year_cites <- function(snap, y) {                                 # NA when the snapshot has no histogram at all
  by <- snap$scholar$by_year; if (is.null(by)) return(NA_real_)
  v <- keep(by, ~ identical(as.integer(.x$year), as.integer(y))); if (length(v)) as.numeric(v[[1]]$cites) else 0 }
annual <- function(r, old, new, old_date, new_date) {
  Y <- as.integer(substr(new_date, 1, 4)); n <- year_cites(new, Y); o <- year_cites(old, Y)
  if (is.na(n) || is.na(o)) return(NULL)
  fs    <- files[map_chr(files, date_of) <= new_date]
  early <- fs[map_chr(fs, date_of) <= old_date & substr(map_chr(fs, date_of), 1, 4) == as.character(Y)]
  peak  <- max(c(0, map_dbl(early, ~ year_cites(snap_of(.x), Y)), na.rm = TRUE))     # highest this year had been before `new`
  if (identical(r$trigger, "year_beat")) {
    prev <- year_cites(new, Y - 1)
    if (is.na(prev) || prev <= 0 || !(n > prev && peak <= prev)) return(NULL)
    return(list(o = o, n = n, key = paste(r$id, Y, sep = "-"), extra = list(year = Y, prevyear = Y - 1, prev = prev)))
  }
  by_best <- map_dbl(fs, function(f) { by <- snap_of(f)$scholar$by_year %||% list()
    max(c(0, map_dbl(keep(by, ~ as.integer(.x$year) < Y), ~ as.numeric(.x$cites)))) })
  best <- max(c(0, by_best)); rung <- (n %/% r$every) * r$every
  if (rung < r$every || rung <= best || rung <= peak) return(NULL)
  list(o = o, n = n, key = paste(r$id, rung, sep = "-"), extra = list(year = Y, rung = rung, best = best))
}

# Journal repeats (Peter, 2026-12-23). Each snapshot carries `venues`: {<journal>: {n, latest}} (fetch_scholar.R; CV-numbered
# articles only). A `venue_repeat` rule becomes one rule per journal whose count reached a rung of the reward ladder
# that the old snapshot had not: the 2nd, 3rd, 5th paper in the same journal. The card rides on the newest paper in
# that journal (`latest`), so its hex gets the numeral. Forward only (a snapshot without `venues` fires nothing, so
# repeats from before 2026-12-21 stay silent) and the key is stable (<rule>-<journal>-<rung>): once per journal per rung.
ORD <- c("first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth")
venue_rules <- function(r, old, new) {
  if (is.null(old$venues) || is.null(new$venues)) return(list())
  at <- map_dbl(r$reward$tier, "at")
  unname(compact(imap(new$venues, function(v, name) {
    n <- as.numeric(v$n); o <- as.numeric(old$venues[[name]]$n %||% 0); hit <- at[n >= at & o < at]
    if (!length(hit)) return(NULL)
    e <- r; e$id <- paste(r$id, slug_of(name), sep = "-"); e$paper <- if (is.null(v$latest)) NULL else arts[[v$latest]]
    e$pre <- list(o = o, n = n, key = paste(e$id, max(hit), sep = "-"), extra = list(venue = name, nth = if (n <= length(ORD)) ORD[n] else paste0(n, "th")))
    e })))
}
# Overtake (Peter, 2026-12-23). Fires when a paper becomes the most cited outright: strictly ahead of every other paper
# in the new snapshot, and not strictly ahead in the old one. A tie at the top is not a lead, so nothing fires until it
# breaks. The card rides on the new leader; the key is <rule>-<article> with no date, so each paper can take the lead
# once, ever, and two papers trading places on Scholar jitter cannot produce a stream of cards. Forward only (an old
# snapshot with no counts fires nothing). Fills {pyear} {pvenue} (the paper it passed) and {behind} (that paper's count).
overtake_rules <- function(r, old, new) {
  cites <- function(s) { v <- map_dbl(set_names(names(arts)), ~ as.numeric(s$articles[[.x]]$scholar %||% NA)); v[!is.na(v)] }
  co <- cites(old); cn <- cites(new); if (!length(co) || !length(cn)) return(list())
  lead <- function(v) { w <- names(v)[v == max(v)]; if (length(w) == 1) w else NULL }
  top <- lead(cn); if (is.null(top) || identical(top, lead(co))) return(list())
  was <- setdiff(names(co)[co == max(co)], top); was <- was[was %in% names(cn)]; if (!length(was)) return(list())
  prev <- was[which.max(cn[was])]
  e <- r; e$id <- paste(r$id, top, sep = "-"); e$paper <- arts[[top]]
  e$pre <- list(o = if (top %in% names(co)) co[[top]] else 0, n = cn[[top]], key = e$id,
                extra = list(pyear = arts[[prev]]$year, pvenue = arts[[prev]]$venue %||% "", behind = cn[[prev]]))
  list(e)
}
# Full set (Peter, 2026-12-23). Fires when EVERY CV-numbered paper from one publication year has reached a rung of the
# reward ladder (cited at least once, ten times, ...) and in the old snapshot they had not all reached it. Only closed
# years (before the new snapshot's year) with at least `min_n` papers count. Career-level: no paper, so the card sits on
# the character sheet. Key <rule>-<year>-<rung>, once ever, so a paper added to a finished year cannot re-award it; a
# paper the old snapshot did not know is left out of the old check, so adding an already-cited paper to a year that was
# complete all along fires nothing. A jump over two rungs fires the higher one only. Fills {setyear} {n} {atleast}.
fullset_rules <- function(r, old, new, new_date) {
  if (!length(old$articles) || !length(new$articles)) return(list())
  at <- map_dbl(r$reward$tier, "at"); cv <- keep(arts, ~ !is.null(.x$cv_number)); now <- as.integer(substr(new_date, 1, 4))
  cnt <- function(s, ids) map_dbl(ids, ~ as.numeric(s$articles[[.x]]$scholar %||% 0))
  unname(compact(imap(split(map_chr(cv, "id"), map_int(cv, "year")), function(ids, y) {
    if (as.integer(y) >= now || length(ids) < (r$min_n %||% 3)) return(NULL)
    known <- intersect(ids, names(old$articles)); mn <- min(cnt(new, ids)); mo <- if (length(known)) min(cnt(old, known)) else 0
    hit <- at[mn >= at & mo < at]; if (!length(hit)) return(NULL); top <- max(hit)
    e <- r; e$id <- paste(r$id, y, sep = "-")
    e$pre <- list(o = mo, n = mn, key = paste(e$id, top, sep = "-"), extra = list(setyear = y, n = length(ids),
      atleast = if (top == 1) "once" else paste(if (top <= length(WORDS)) WORDS[top] else top, "times")))
    e$reward$tier <- keep(r$reward$tier, ~ .x$at == top)[[1]]$tier              # the rung reached, not the rung the minimum happens to sit above
    e })))
}
# Burst (Peter, 2026-12-23): one paper gains `at` or more citations in a week. The gain is measured from the highest
# count the paper had shown in ANY earlier snapshot, not just the last one, so a Scholar dip followed by a recovery is
# not a burst; and it is scaled to a seven-day rate when the two snapshots are further apart than that (a month's
# gap is not a burst either). Snapshots closer than a week count as they are.
burst_from <- function(id, o, old_date) {
  fs <- files[map_chr(files, date_of) <= old_date]
  max(c(o, map_dbl(fs, ~ as.numeric(snap_of(.x)$articles[[id]]$scholar %||% NA))), na.rm = TRUE)
}

# everything that fires between two snapshots, rendered; `quiet` suppresses the per-achievement printout (replay)

# Batch cards (Peter, 2026-12-23; the books hand out seven of one achievement as a single card marked x7). When one
# per-paper rule fires for BATCH_MIN or more papers in the same snapshot pair, the firings collapse into ONE ledger
# entry: key <rule>-<date>, `count`, `papers` (one row per paper with its own tier and box), wording from the rule's
# `batch:` block ({n} = how many), a combined Reward line, and the best tier in the group. Three things stay out:
# a rule with no `batch:` block; a paper whose by_tag wording applied or that carries a BATCH_SOLO tag (a shared joke
# must never land on a mortality paper, so it always keeps its own card); and a firing whose individual key is already in the ledger (`have`), so --replay
# can neither re-collapse history nor duplicate it. Earned cards stay as they were written.
WORDS <- c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve")
oxford <- function(v) if (length(v) < 3) paste(v, collapse = " and ") else paste0(paste(head(v, -1), collapse = ", "), ", and ", tail(v, 1))
# ...and the other direction: a paper already listed in a ledger batch for this rule and date never fires again on its
# own, even if today's rules would no longer batch it (it gained a tag, a rung moved, BATCH_MIN changed). `members` is
# batch_members() of the ledger: "<rule>|<date>|<article>".
batch_members <- function(ledger) unlist(map(keep(ledger, ~ !is.null(.x$papers)), function(e) paste(e$id, e$date, map_chr(e$papers, "article"), sep = "|")))
collapse_batches <- function(fired, have, new_date, members = character()) {
  fired <- discard(fired, ~ !is.null(.x$.base) && !is.null(.x$article) && paste(.x$.base, new_date, .x$article, sep = "|") %in% members)
  base <- map_chr(fired, ~ .x$.base %||% NA_character_)
  ok   <- !is.na(base) & map_lgl(fired, ~ !is.null(.x$.batch) && !isTRUE(.x$.tagged) && !.x$key %in% have)
  gone <- rep(FALSE, length(fired))
  for (b in unique(base[ok])) {
    i <- which(ok & base == b); n <- length(i); if (n < BATCH_MIN) next
    g <- fired[i]; bt <- g[[1]]$.batch; key <- paste(b, new_date, sep = "-")
    g <- g[order(map_int(g, "rank"), map_dbl(g, ~ as.numeric(.x$new)), decreasing = TRUE)]       # best tier first, then the bigger number
    txt <- function(v, salt) str_replace_all(str_squish(pick(v, key, salt)), fixed(c("{n}" = format(n))))
    tiers <- map_chr(g, ~ .x$tier %||% NA_character_)
    reward <- if (anyNA(tiers)) { if (is.null(bt$reward)) g[[1]]$reward else { r <- txt(bt$reward, "reward"); if (str_starts(r, "Reward:")) r else paste("Reward:", r) }
    } else {
      lab <- paste(tiers, map_chr(g, "box")); u <- unique(lab)                                     # already in tier order
      parts <- map_chr(u, function(l) { k <- sum(lab == l)
        if (k == 1) paste(if (grepl("^[AEIOU]", l)) "an" else "a", l) else paste(if (k <= length(WORDS)) WORDS[k] else k, str_replace(l, "Box$", "Boxes")) })
      sprintf("Reward: You've received %s!", oxford(parts)) }
    e <- list(key = key, id = b, date = new_date, since = g[[1]]$since, metric = g[[1]]$.metric, count = n,
              title = txt(bt$title, "title"), body = txt(bt$body %||% "", "body"), reward = reward,
              papers = map(g, ~ compact(list(article = .x$article, title = .x$paper, tier = .x$tier, box = .x$box, old = .x$old, new = .x$new))))
    if (!anyNA(tiers)) e$tier <- TIERS[max(match(tiers, TIERS))]
    e$rank <- max(map_int(g, "rank")); e$featured <- any(map_lgl(g, ~ isTRUE(.x$featured)))
    fired[[i[1]]] <- e; gone[i[-1]] <- TRUE
  }
  fired[!gone]
}

fire <- function(old_file, new_file, quiet = FALSE, have = character(), members = character()) {
  old <- read_json(old_file); new <- read_json(new_file)
  old_date <- date_of(old_file); new_date <- date_of(new_file)
  fired <- list()
  # min_age: a per-paper rule ignores papers younger than this many calendar years at the snapshot date. A paper
  # that was too young at the OLD snapshot counts as 0 there, so its first eligible snapshot fires the rung it sits on.
  age_ok <- function(r, date) is.null(r$min_age) || is.null(r$paper) || (as.integer(substr(date, 1, 4)) - r$paper$year) >= r$min_age
  for (r in flatten(map(rules, ~ switch(.x$trigger %||% "", venue_repeat = venue_rules(.x, old, new), overtake = overtake_rules(.x, old, new),
                                        full_set = fullset_rules(.x, old, new, new_date), list(.x))))) {
    if (!age_ok(r, new_date)) next
    # `when: {status: [...]}` (2026-12-23): a per-paper rule that only looks at papers whose status in articles.yml is listed
    if (!is.null(r$when$status) && !(!is.null(r$paper) && (r$paper$status %||% "published") %in% unlist(r$when$status))) next
    if (!is.null(r$from) && new_date < format(r$from)) next     # `from:` a rule adopted on a date never fires on earlier snapshots, even on --replay
    ann <- NULL                                                 # annual triggers compute their own o, n, key and fill-ins
    if (r$trigger %in% c("year_beat", "year_first")) { ann <- annual(r, old, new, old_date, new_date); if (is.null(ann)) next; o <- ann$o; n <- ann$n
    } else if (!is.null(r$pre)) { ann <- r$pre; o <- ann$o; n <- ann$n                    # venue_repeat: venue_rules() already decided
    } else { o <- dig(old, r$metric); n <- dig(new, r$metric) }
    if (is.na(n)) next
    extra <- if (is.null(ann)) NULL else map(ann$extra, format)
    if (identical(r$trigger, "revival")) {                     # judged on the raw values: no zero-fill, old must be eligible too
      rv <- revived(r, old, new, old_date, new_date, o, n); if (is.null(rv)) next
      extra <- list(silent = format(rv), ys = if (rv == 1) "" else "s")
    }
    if (identical(r$trigger, "burst")) {                       # a paper with no earlier count cannot burst
      if (is.na(o) || is.null(r$paper)) next
      from <- burst_from(r$paper$id, o, old_date); span <- as.numeric(as.Date(new_date) - as.Date(old_date))
      if ((n - from) * 7 / max(span, 7) < r$at) next
      o <- from
    }
    # forward_only (Peter, 2026-10-03): a metric the old snapshot did not carry yet never fires (no dump of past events
    # the first time a count is recorded). Cumulative ladders leave it off, so they may fire once for history.
    if (is.na(o) && isTRUE(r$forward_only)) next
    if (is.na(o) || !age_ok(r, old_date)) o <- 0               # a metric that did not exist yet (e.g. an uncited paper) counts as 0
    r <- tagged(r)
    hit <- switch(r$trigger,
      step      = n > o,
      round     = (n %/% r$every) > (o %/% r$every),
      threshold = n >= r$at && o < r$at,
      log10     = rung(n) > rung(o),
      ladder    = { at <- map_dbl(rungs_of(r), "at"); length(at) > 0 && any(n >= at & o < at) },
      revival   = TRUE,                                        # revived() already decided
      year_beat = TRUE, year_first = TRUE,                     # annual() already decided
      venue_repeat = TRUE, burst = TRUE, overtake = TRUE, full_set = TRUE,      # venue_rules() / the burst block / overtake_rules() already decided
      stop("unknown trigger '", r$trigger, "' in rule ", r$id))
    if (!hit) next
    key <- if (!is.null(ann)) ann$key else if (isTRUE(r$once)) r$id else paste(r$id, new_date, sep = "-")   # annual / venue keys are stable; `once: true` = one card per paper, ever
    rw <- reward_of(r, o, n, key, extra)
    num <- function(x) if (x == round(x)) as.integer(x) else x          # whole counts print as 12, not 12.0
    a <- list(key = key, id = r$id, date = new_date, since = old_date, metric = r$metric,
              old = num(o), new = num(n),
              title = fill(pick(r$title, key, "title"), o, n, r$paper, extra), body = fill(pick(r$body %||% "", key, "body"), o, n, r$paper, extra),
              reward = rw$text)
    if (!is.null(r$paper)) { a$article <- r$paper$id; a$paper <- r$paper$title }   # id for the hex link, title for the byline
    if (!is.na(rw$tier)) a$tier <- rw$tier
    if (!is.na(rw$box))  a$box  <- rw$box
    a$rank     <- if (is.na(rw$tier)) 0L else match(rw$tier, TIERS)                # sorts the page within a date; 0 = joke reward
    a$featured <- is.null(r$paper) || !isFALSE(r$paper$featured)                  # the homepage card skips unfeatured papers (CLAUDE.md)
    # a per-paper rule silences the named rules for the SAME paper too (paper-cited over burst: one card per event)
    a$suppresses <- c(r$suppresses, if (!is.null(r$paper) && length(r$suppresses)) paste(r$suppresses, r$paper$id, sep = "-"))   # dropped below, never written
    a$.base <- r$base; a$.batch <- r$batch; a$.tagged <- isTRUE(r$tag_hit) || any(unlist(r$paper$tags) %in% BATCH_SOLO); a$.metric <- sub(paste0(".", r$paper$id %||% "", "."), ".*.", r$metric %||% "", fixed = TRUE)   # for collapse_batches(), never written
    fired[[length(fired) + 1]] <- a
  }
  # suppresses (2026-10-11): a milestone that fires silences the step joke for the same tick (one card per event)
  drop  <- unlist(map(fired, "suppresses"))
  fired <- map(discard(fired, ~ .x$id %in% drop), ~ { .x$suppresses <- NULL; .x })
  fired <- map(collapse_batches(fired, have, new_date, members), ~ .x[!str_starts(names(.x), fixed("."))])
  if (!quiet) for (a in fired) {
    if (is.null(a$count)) cat(sprintf("\n[%s] %s: %s -> %s\nNew achievement! %s\n%s\n%s\n", a$id, a$metric, format(a$old), format(a$new), a$title, a$body, a$reward))
    else cat(sprintf("\n[%s] %s: %d papers\nNew achievement! %s (x%d)\n%s\n%s\n%s\n", a$id, a$metric, a$count, a$title, a$count, a$body,
                     paste(map_chr(a$papers, ~ sprintf("  - %s: %s -> %s%s", .x$article, format(.x$old), format(.x$new), if (is.null(.x$tier)) "" else paste0(" (", .x$tier, " ", .x$box, ")"))), collapse = "\n"), a$reward))
  }
  fired
}
write_ledger <- function(ledger) {
  header <- c("# achievements_log.yml — GENERATED ledger of every achievement that has fired; the site renders from this file.",
              "# Written by 5_skilltree/R/check_achievements.R --log (append) or --replay (rebuild from all snapshots).",
              "# Do not edit by hand: fix the wording in achievements.yml and run --replay. `key` is the anchor on achievements.html.", "")
  # logicals as true/false, not R yaml's yes/no: Quarto's YAML 1.2 reader would keep "no" as a truthy string
  tf <- function(x) { r <- ifelse(x, "true", "false"); class(r) <- "verbatim"; r }
  writeLines(c(header, as.yaml(ledger, indent.mapping.sequence = TRUE, handlers = list(logical = tf))), LEDGER)
}

# ---- achievements about achievements (Peter, 2026-12-23) ---------------------------------------------
# A `trigger: ledger` rule never looks at a snapshot: it fires when the ledger itself reaches a count in `at`. The
# count is achievements earned as the site counts them (a batch card counts once per paper) and leaves out these cards
# themselves, so one can never trigger the next. The card is dated to the entry that crossed the line; the key is
# <rule>-<count>, once ever; {rung} is the count reached. `from:` applies to the crossing date.
meta_cards <- function(entries, have) {
  if (!length(meta_rules) || !length(entries)) return(list())
  es <- discard(entries, ~ .x$id %in% map_chr(meta_rules, "id")); if (!length(es)) return(list())
  es <- es[order(map_chr(es, "date"))]; cum <- cumsum(map_dbl(es, ~ as.numeric(.x$count %||% 1)))
  out <- list()
  for (r in meta_rules) for (at in unlist(r$at)) {
    key <- paste(r$id, at, sep = "-"); i <- which(cum >= at)[1]
    if (is.na(i) || key %in% have) next
    d <- es[[i]]$date; if (!is.null(r$from) && d < format(r$from)) next
    o <- if (i > 1) cum[i - 1] else 0; n <- cum[i]; extra <- list(rung = format(at)); rw <- reward_of(r, o, n, key, extra)
    out[[length(out) + 1]] <- list(key = key, id = r$id, date = d, metric = "ledger", old = as.integer(o), new = as.integer(n),
      title = fill(pick(r$title, key, "title"), o, n, NULL, extra), body = fill(pick(r$body %||% "", key, "body"), o, n, NULL, extra),
      reward = rw$text, rank = 0L, featured = TRUE)
  }
  out
}

# ---- punch card (Peter, 2026-12-23) ------------------------------------------------------------------
# Not a card of its own: the entry that brings one box type to a multiple of `every` (the 5th Podium Box, the 10th ...)
# gains a `bonus` line, which the page and the homepage card print under the Reward line. Boxes are counted across the
# ledger in order, a batch card contributing one per paper. Only entries being added are stamped (`fresh`); an entry
# already in the ledger is never touched, and `from:` applies to the entry's date. Fills {box} {n} {nth}.
boxes_of <- function(e) if (!is.null(e$papers)) unlist(map(e$papers, ~ .x$box)) else e$box
stamp_punch <- function(prior, add, fresh = rep(TRUE, length(add))) {
  r <- punch_rule; if (is.null(r) || !length(add)) return(add)
  cnt <- table(unlist(map(prior, boxes_of)) %||% character())
  for (i in seq_along(add)) for (b in boxes_of(add[[i]])) {
    k <- (if (b %in% names(cnt)) cnt[[b]] else 0) + 1; cnt[b] <- k
    if (!fresh[i] || k %% r$every != 0 || !is.null(add[[i]]$bonus) || (!is.null(r$from) && add[[i]]$date < format(r$from))) next
    txt <- str_replace_all(str_squish(pick(r$bonus, paste(add[[i]]$key, b), "bonus")),
                           fixed(c("{box}" = b, "{n}" = format(k), "{nth}" = if (k <= length(ORD)) ORD[k] else paste0(k, "th"))))
    add[[i]]$bonus <- if (str_starts(txt, "Punch card:")) txt else paste("Punch card:", txt)
  }
  add
}

# ---- manual events ---------------------------------------------------------------------------------
# data/achievements_manual.yml is hand-appended, one entry per event: {kind, date, what, where?, note?, approx?, slug?}.
# `kind` names a `trigger: manual` rule in achievements.yml, whose title / body / reward render the entry ({what}
# {where} {note} {year}). `approx: month | year` marks a date known only that precisely (the CV backfill); the page
# then prints the month or year instead of a day. Key = <kind>-<date>-<slug>, slug from `what` unless given (two
# events with the same title in the same approximate period need an explicit slug). Rendered entries go into the
# ledger under the same archival rules as citation entries: once in, never re-rendered.
MONTHS <- c("January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December")
slug_of <- function(x) { w <- str_split_1(str_squish(str_replace_all(str_to_lower(x), "[^a-z0-9 ]", " ")), " ")
  w <- w[!w %in% c("a", "an", "the", "of", "in", "on", "to", "and", "for", "from", "with", "at", "by")]; paste(head(w, 4), collapse = "-") }
manual_entries <- function() {
  if (!file.exists(MANUAL)) return(list())
  ev <- read_yaml(MANUAL) %||% list()
  out <- map(ev, function(e) {
    d <- format(e$date)
    if (!str_detect(d, "^\\d{4}-\\d{2}-\\d{2}$")) stop("manual event '", e$what, "': date must be YYYY-MM-DD (use approx: for month/year)")
    r <- manual_rules[[e$kind]] %||% stop("manual event '", e$what, "': no `trigger: manual` rule with id '", e$kind, "'")
    key <- paste(e$kind, d, e$slug %||% slug_of(e$what), sep = "-")
    extra <- list(what = e$what, where = e$where %||% "", note = e$note %||% "", year = substr(d, 1, 4))
    rw <- reward_of(r, 0, 1, key, extra)
    a <- list(key = key, id = e$kind, date = d, source = "manual",
              title = fill(pick(r$title, key, "title"), 0, 1, NULL, extra), body = fill(pick(r$body %||% "", key, "body"), 0, 1, NULL, extra),
              reward = rw$text, what = e$what)
    if (!is.null(e$approx)) a$when <- switch(e$approx, month = paste(MONTHS[as.integer(substr(d, 6, 7))], substr(d, 1, 4)),
                                              year = substr(d, 1, 4), stop("manual event '", e$what, "': approx must be month or year"))
    if (!is.na(rw$tier)) a$tier <- rw$tier
    if (!is.na(rw$box))  a$box  <- rw$box
    a$rank <- if (is.na(rw$tier)) 0L else match(rw$tier, TIERS)
    a$featured <- TRUE
    a
  })
  k <- map_chr(out, "key"); if (any(d <- duplicated(k))) stop("duplicate manual keys (add a `slug:`): ", paste(unique(k[d]), collapse = ", "))
  out
}
manual <- manual_entries()

if (do_replay) {
  # every consecutive pair, oldest first, so the ledger reads in the order things happened. Existing entries are
  # archival: an entry whose key is already in the ledger is kept exactly as written (its wording, tier and values
  # were earned under the rules of the day), and one the rules no longer produce (a rung moved) is kept too. Only
  # keys never seen before are rendered. --fresh discards the ledger and re-renders everything from today's rules.
  old_ledger <- if (!do_fresh && file.exists(LEDGER)) read_yaml(LEDGER) else list()
  if (is.null(old_ledger)) old_ledger <- list()
  by_key <- set_names(old_ledger, map_chr(old_ledger, ~ .x$key %||% paste(.x$id, .x$date, sep = "-")))
  ledger <- list(); kept <- 0L; added <- 0L; used <- character()
  for (k in seq_len(max(0, length(files) - 1)) + 1) {
    d <- date_of(files[k])
    f <- fire(files[k - 1], files[k], quiet = TRUE, have = names(by_key), members = batch_members(old_ledger))
    f <- discard(f, ~ .x$key %in% used)      # a dateless key (`once`, journal rungs) that fires again after Scholar jitter is still one card
    is_old <- map_lgl(f, ~ !is.null(by_key[[.x$key]]))
    f <- map2(f, is_old, ~ if (.y) by_key[[.x$key]] else .x)               # earned already: keep as written
    used <- c(used, map_chr(f, "key"))
    # entries earned on this date that today's rules would not fire (e.g. a rung was raised): earned is earned
    orphans <- keep(by_key, ~ identical(.x$date, d) && !identical(.x$source, "manual") && !(.x$key %||% "") %in% used)
    used <- c(used, names(orphans))
    f <- stamp_punch(ledger, f, fresh = !is_old)
    kept <- kept + sum(is_old) + length(orphans); added <- added + sum(!is_old)
    cat(sprintf("%s -> %s: %d fired (%d kept as written, %d new)%s\n", date_of(files[k - 1]), d, length(f), sum(is_old), sum(!is_old),
                if (length(orphans)) sprintf(", %d earned under earlier rules kept", length(orphans)) else ""))
    ledger <- c(ledger, f, unname(orphans))
  }
  # manual events: kept as written when already in, rendered when new; one the file no longer lists stays (earned is earned)
  m_old <- map_lgl(manual, ~ !is.null(by_key[[.x$key]]))
  ledger <- c(ledger, stamp_punch(ledger, map2(manual, m_old, ~ if (.y) by_key[[.x$key]] else .x), fresh = !m_old))
  used <- c(used, map_chr(manual, "key")); kept <- kept + sum(m_old); added <- added + sum(!m_old)
  m_gone <- keep(by_key, ~ identical(.x$source, "manual") && !(.x$key %||% "") %in% used)
  ledger <- c(ledger, unname(m_gone)); used <- c(used, names(m_gone)); kept <- kept + length(m_gone)
  # cards about the ledger itself: kept as written when already in (the orphan pass above may have carried them), rendered when new
  mc <- discard(meta_cards(ledger, character()), ~ .x$key %in% used); mc_old <- map_lgl(mc, ~ !is.null(by_key[[.x$key]]))
  ledger <- c(ledger, map2(mc, mc_old, ~ if (.y) by_key[[.x$key]] else .x)); used <- c(used, map_chr(mc, "key")); kept <- kept + sum(mc_old); added <- added + sum(!mc_old)
  cat(sprintf("manual events: %d (%d kept as written, %d new)%s\n", length(manual), sum(m_old), sum(!m_old),
              if (length(m_gone)) sprintf(", %d no longer in %s kept", length(m_gone), basename(MANUAL)) else ""))
  # anything left whose date matches no snapshot pair (a snapshot was removed): keep it at the end and say so
  stray <- keep(by_key, ~ !(.x$key %||% "") %in% used)
  if (length(stray)) { cat(sprintf("%d entr%s dated to no current snapshot pair, kept at the end\n", length(stray), if (length(stray) == 1) "y" else "ies")); ledger <- c(ledger, unname(stray)); kept <- kept + length(stray) }
  write_ledger(ledger)
  cat(sprintf("replayed %d snapshot pair%s into %s: %d entries (%d kept, %d added%s)\n", max(0, length(files) - 1), if (length(files) == 2) "" else "s",
              basename(LEDGER), length(ledger), kept, added, if (do_fresh) ", --fresh: all re-rendered" else ""))
  quit(save = "no", status = 0)
}

ledger <- if (file.exists(LEDGER)) read_yaml(LEDGER) else list()
if (is.null(ledger)) ledger <- list()
keys <- map_chr(ledger, ~ .x$key %||% paste(.x$id, .x$date, sep = "-"))

fired <- list()
if (length(files) >= 2) {
  cat(sprintf("comparing %s -> %s\n", date_of(files[length(files) - 1]), date_of(files[length(files)])))
  fired <- fire(files[length(files) - 1], files[length(files)], have = keys, members = batch_members(ledger))
  cat(sprintf("\n%d card%s fired\n", length(fired), if (length(fired) == 1) "" else "s"))
}
pending <- keep(manual, ~ !.x$key %in% keys)
for (a in pending) cat(sprintf("\n[manual %s] %s\nNew achievement! %s\n%s\n%s\n", a$date, a$what, a$title, a$body, a$reward))
cat(sprintf("%d manual event%s not yet in the ledger\n", length(pending), if (length(pending) == 1) "" else "s"))

add  <- stamp_punch(ledger, c(keep(fired, ~ !.x$key %in% keys), pending))
for (a in keep(add, ~ !is.null(.x$bonus))) cat(sprintf("\n[punch card] on %s\n%s\n", a$key, a$bonus))
meta <- meta_cards(c(ledger, add), keys)
for (a in meta) cat(sprintf("\n[%s] the ledger: %d -> %d\nNew achievement! %s\n%s\n%s\n", a$id, a$old, a$new, a$title, a$body, a$reward))
if (do_log && length(c(fired, pending, meta))) {
  add <- c(add, meta)
  write_ledger(c(ledger, add))
  cat(sprintf("logged %d new (%d already in %s)\n", length(add), length(fired) + length(pending) + length(meta) - length(add), basename(LEDGER)))
}
