# the texts of a card, in their order: those of <text> elements and those of tooltips
card_texts <- function(svg) {
  texts <- regmatches(svg, gregexpr(">[^<>]+</(text|title)>", svg))[[1]]
  gsub("^>|</(text|title)>$", "", texts)
}

test_that("the activity card shows the kinds of contributions, the weekdays and the repositories", {
  svg <- plot_activity_card(get_example_stats(), file = NULL)
  texts <- card_texts(svg)
  for (text in c("GitHub activity of example-user", "14 Mar 2019 – 3 Dec 2026",
                 "Pull requests", "654", "Issues", "474", "Reviews", "356", "New repositories",
                 "14", "since Mar 2019", "Followers", "87", "following 41",
                 "Contributions by type", "Commits: 2,479 contributions (60%)",
                 "Private: 155 contributions (3.8%)", "4.1K", "contributions",
                 "Contributions by weekday", "per weekday, Dec 2025 – Nov 2026",
                 "Most committed repositories", "commits, since Mar 2019",
                 "tidysurvey: 783 commits",
                 "Contributions as the contribution graph of the GitHub profile counts them.")) {
    expect_true(text %in% texts, info = text)
  }
  # the names of the legend whole, beside a ring a little smaller
  expect_true(all(c("Pull requests", "New repos") %in% texts))
  expect_false(any(grepl("…", texts)))
  # the days of the week in their order, Monday first
  expect_equal(texts[texts %in% c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")],
               c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"))
  expect_true("Wed: 234 contributions" %in% texts)
})

test_that("each kind of contribution has its own colour, whatever the others", {
  for (theme in c("dark", "light")) {
    col <- card_colors(theme)
    types <- c("Commits", "Pull requests", "Issues", "Reviews", "New repos", "Private")
    expect_equal(type_colors(types, col), c(col$categorical, col$muted))
    # the colour follows the kind, not its place: without commits, issues stay aqua
    expect_equal(type_colors(c("Issues", "Private"), col), c(col$categorical[3], col$muted))
  }
  svg <- plot_activity_card(get_example_stats(), file = NULL, theme = "light")
  expect_match(svg, sprintf('fill="%s"', card_colors("light")$categorical[2]), fixed = TRUE)
  # the kinds without contributions are left out of the ring
  types <- get_example_stats()$contribution_types
  types$reviews <- 0
  expect_equal(type_data(types)$label, c("Commits", "Pull requests", "Issues", "New repos",
                                         "Private"))
})

test_that("the weekdays add up the contributions of the 12 months, in UTC days", {
  stats <- get_example_stats()
  d <- card_data(stats, 30)
  expect_equal(sum(weekday_data(d)$value), sum(d$months$value))
  # 1 December 2025 was a Monday and 7 December a Sunday
  stats$contributions <- data.frame(date = c("2025-12-01", "2025-12-07", "2025-11-30"),
                                    count = c(5, 2, 9))
  week <- weekday_data(card_data(stats, 30))
  expect_equal(week$value, c(5, 0, 0, 0, 0, 0, 2))   # 30 November is before the 12 months
})

test_that("repositories of others are named with their owner", {
  commits <- data.frame(owner = c("example-user", "Example-User", "r-lib"),
                        repo = c("plotkit", "website", "gh"))
  expect_equal(repo_label(commits, "example-user"), c("plotkit", "website", "r-lib/gh"))
  stats <- get_example_stats()
  stats$commits$owner[stats$commits$repo == "tidysurvey"] <- "someone"
  expect_match(plot_activity_card(stats, file = NULL), ">someone/tidysurvey</text>", fixed = TRUE)
})

test_that("the visitors card shows the visitors, the sites and the pages of the last 14 days", {
  svg <- plot_visitors_card(get_example_stats(), file = NULL)
  texts <- card_texts(svg)
  for (text in c("GitHub visitors of example-user", "19 Nov – 2 Dec 2026", "Visitors", "176",
                 "unique, last 14 days", "Page views", "554", "Cloners", "190", "Referring sites",
                 "6", "Visited", "8 of 8", "repositories", "unique per day, last 14 days",
                 "20 Nov 2026: 52 visitors", "google.com: 103 page views", "Most viewed pages",
                 "tidysurvey/issues: 24 page views",
                 "GitHub counts visitors per repository: a visitor of two counts twice.")) {
    expect_true(text %in% texts, info = text)
  }
})

test_that("the visitors card counts the traffic of the last collection only", {
  stats <- get_example_stats()
  # an older collection, with its own 14 days, is not added to the last one
  older <- stats$traffic
  older$fetched <- "2026-11-20"
  older$visitors <- 1000
  stats$traffic <- rbind(older, stats$traffic)
  stats$referrers <- rbind(transform(stats$referrers, fetched = "2026-11-20", referrer = "old.example"),
                           stats$referrers)
  texts <- card_texts(plot_visitors_card(stats, file = NULL))
  expect_true("176" %in% texts)
  expect_false(any(grepl("old.example", texts, fixed = TRUE)))
})

test_that("pages are named by their path, without the user name", {
  expect_equal(page_label(c("/example-user/plotkit", "/Example-User/plotkit/issues/3", "/other/x"),
                          "example-user"),
               c("plotkit", "plotkit/issues/3", "other/x"))
})

test_that("the GitHub Actions card shows the runs, their success and their time", {
  svg <- plot_actions_card(get_example_stats(), file = NULL)
  texts <- card_texts(svg)
  for (text in c("GitHub Actions of example-user", "3 Nov – 2 Dec 2026", "Runs", "86",
                 "last 30 days", "Succeeded", "90%", "of 86 finished", "Failed", "9", "Run time",
                 "9.8 h", "Workflows", "4", "in 4 repositories", "GitHub Actions runs",
                 "Busiest workflows", "R-CMD-check: 60 runs", "Run time by repository",
                 "start to end of the runs, last 30 days", "tidysurvey: 5.3 h of runs",
                 "Run time: from the start of each run to its end, not the minutes GitHub bills.")) {
    expect_true(text %in% texts, info = text)
  }
  svg <- plot_actions_card(get_example_stats(), file = NULL, days = 7, panels = "top_failed")
  expect_match(svg, ">Most failed workflows</text>", fixed = TRUE)
  expect_match(svg, ">failed runs, last 7 days</text>", fixed = TRUE)
})

test_that("a success share near 0% or 100% never rounds to either", {
  tiles <- function(conclusion, minutes = 1) {
    runs <- data.frame(repo = "a", workflow = "w", conclusion = conclusion, minutes = minutes)
    stats::setNames(vapply(actions_tiles(list(ndays = 30, actions = runs)), `[[`, "", 2),
                    vapply(actions_tiles(list(ndays = 30, actions = runs)), `[[`, "", 1))
  }
  expect_equal(tiles(c(rep("success", 299), "failure"))[["Succeeded"]], "99%")
  expect_equal(tiles(c("success", rep("failure", 299)))[["Succeeded"]], "1%")
  expect_equal(tiles(rep("success", 3))[["Succeeded"]], "100%")
  expect_equal(tiles(rep("failure", 3))[["Succeeded"]], "0%")
  # cancelled and skipped runs are not finished
  expect_equal(tiles(c("success", "cancelled", "skipped"))[["Succeeded"]], "100%")
  expect_equal(tiles("cancelled")[["Succeeded"]], "–")
})

test_that("runs without times, collected before rghcard 0.4.0, are counted as such", {
  runs <- data.frame(repo = "a", workflow = "w", conclusion = "success", minutes = c(30, 90, NA))
  tiles <- actions_tiles(list(ndays = 30, actions = runs))
  expect_equal(tiles[[4]], list("Run time", "2 h", "of 2 timed runs"))
  runs$minutes <- NA_real_
  tiles <- actions_tiles(list(ndays = 30, actions = runs))
  expect_equal(tiles[[4]], list("Run time", "–", "no timed runs"))
  # a run takes the time from its start to its end
  stats <- get_example_stats()
  d <- card_data(stats, 30)
  run <- d$actions[!is.na(d$actions$minutes), ][1, ]
  expect_equal(run$minutes, as.numeric(difftime(as.POSIXct(run$finished, "UTC", format = "%Y-%m-%dT%H:%M:%SZ"),
                                                as.POSIXct(run$started, "UTC", format = "%Y-%m-%dT%H:%M:%SZ"),
                                                units = "mins")))
})

test_that("the code card shows the code, the languages, the stars, the forks and the watchers", {
  svg <- plot_code_card(get_example_stats(), file = NULL)
  texts <- card_texts(svg)
  for (text in c("GitHub code of example-user", "3 Dec 2026", "Code", "1.1 MB",
                 "in 8 repositories", "Languages", "10", "mostly R", "Stars", "101",
                 "+38 in 12 months", "Forks", "19", "Watchers", "18", "Languages by code size",
                 "R: 731 KB of code (63.6%)", "of code", "Stars", "total at the end of each month",
                 "Dec 2025: 66 stars", "Nov 2026: 101 stars", "Largest repositories",
                 "tidysurvey: 440 KB of code",
                 "Code as GitHub's language bars count it: without documentation, vendored or generated files.")) {
    expect_true(text %in% texts, info = text)
  }
  # the total in the middle of the ring, as a size
  expect_equal(sum(texts == "1.1 MB"), 2)
  svg <- plot_code_card(get_example_stats(), file = NULL, panels = c("top_forked", "top_watched"))
  expect_match(svg, ">Most forked repositories</text>", fixed = TRUE)
  expect_match(svg, ">Most watched repositories</text>", fixed = TRUE)
})

test_that("the stars of each month count those given up to its end", {
  stats <- get_example_stats()
  stats$stars <- data.frame(repo = "plotkit",
                            starred = c("2024-05-01T10:00:00Z", "2025-12-31T23:59:59Z",
                                        "2026-01-01T00:00:00Z", "2026-11-30T12:00:00Z",
                                        "2026-12-02T12:00:00Z"))
  months <- star_months(card_data(stats, 30))
  expect_equal(format(months$date[c(1, 2, 12)], "%Y-%m"), c("2025-12", "2026-01", "2026-11"))
  expect_equal(months$value[c(1, 2, 11, 12)], c(2, 3, 3, 4))
})

test_that("an empty history draws each new card without charts", {
  dir <- tempfile()
  dir.create(dir)
  stats <- read_stats(dir)
  for (card in c("activity", "visitors", "actions", "code")) {
    svg <- get(paste0("plot_", card, "_card"))(stats, file = NULL)
    expect_match(svg, "No data yet|Nothing yet", info = card)
  }
  unlink(dir, recursive = TRUE)
})

test_that("a history of rghcard 0.3.0, without the new tables and columns, draws every card", {
  example <- system.file("extdata", "example", package = "rghcard")
  old <- tempfile()
  dir.create(old)
  new_tables <- c("traffic", "referrers", "pages", "languages", "stars", "profile",
                  "contribution_types")
  file.copy(file.path(example, setdiff(list.files(example), paste0(new_tables, ".csv"))), old)
  drop <- list(repos = "watchers", actions = c("started", "finished"))
  for (name in names(drop)) {
    table <- utils::read.csv(file.path(old, paste0(name, ".csv")), colClasses = "character")
    utils::write.csv(table[setdiff(names(table), drop[[name]])], file.path(old, paste0(name, ".csv")),
                     row.names = FALSE)
  }
  stats <- read_stats(old)
  expect_true(all(is.na(stats$repos$watchers)))
  expect_true(all(is.na(stats$actions$finished)))
  expect_equal(nrow(stats$languages), 0)
  for (card in c("stats", "contributions", "activity", "visitors", "actions", "code")) {
    expect_no_error(get(paste0("plot_", card, "_card"))(stats, file = NULL))
  }
  # what is missing shows as such, not as a zero
  texts <- card_texts(plot_actions_card(stats, file = NULL))
  expect_true("no timed runs" %in% texts)
  texts <- card_texts(plot_code_card(stats, file = NULL))
  expect_equal(texts[which(texts == "Watchers") + 1], "–")
  expect_equal(texts[which(texts == "Code") + 1], "–")
  texts <- card_texts(plot_activity_card(stats, file = NULL))
  expect_equal(texts[which(texts == "Followers") + 1:2], c("–", "on GitHub"))
  unlink(old, recursive = TRUE)
})

test_that("each new card is a valid SVG and PNG, with escaped names", {
  stats <- get_example_stats()
  stats$referrers$referrer[stats$referrers$referrer == "google.com"] <- "a<b>&c"
  expect_match(plot_visitors_card(stats, file = NULL), "a&lt;b&gt;&amp;c", fixed = TRUE)
  for (card in c("activity", "visitors", "actions", "code")) {
    png_file <- tempfile(fileext = ".png")
    # rsvg parses the SVG to draw it
    get(paste0("plot_", card, "_card"))(stats, png_file, width = 450)
    expect_equal(readBin(png_file, "raw", 8),
                 as.raw(c(0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a)), info = card)
    unlink(png_file)
  }
})
