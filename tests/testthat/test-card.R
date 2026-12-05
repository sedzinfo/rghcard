test_that("the card of the example shows the user, the key figures and the charts", {
  svg <- plot_stats_card(get_example_stats(), file = NULL)
  for (text in c("example-user", "Repositories", "Page views", "Clones", "Release downloads",
                 "Actions runs", "Most viewed repositories", "Clones include automated ones",
                 "3 Nov – 2 Dec 2026", "#0d1117")) {
    expect_match(svg, text, fixed = TRUE)
  }
  expect_match(plot_stats_card(get_example_stats(), file = NULL, theme = "light"), "#ffffff",
               fixed = TRUE)
})

test_that("`days` sets the period of the traffic", {
  svg <- plot_stats_card(get_example_stats(), file = NULL, days = 7)
  expect_match(svg, "26 Nov – 2 Dec 2026", fixed = TRUE)
  expect_match(svg, "per day, last 7 days", fixed = TRUE)
})

test_that("without traffic the card shows the public charts", {
  stats <- get_example_stats()
  stats$views <- stats$views[0, ]
  stats$clones <- stats$clones[0, ]
  svg <- plot_stats_card(stats, file = NULL)
  for (text in c("Forks", "GitHub Actions runs", "Most starred repositories", "Languages")) {
    expect_match(svg, text, fixed = TRUE)
  }
  expect_no_match(svg, "Page views", fixed = TRUE)
  expect_no_match(svg, "automated", fixed = TRUE)
})

test_that("chosen charts are drawn, and unknown ones refused", {
  svg <- plot_stats_card(get_example_stats(), file = NULL, panels = c("top_cloned", "languages"))
  expect_match(svg, "Most cloned repositories", fixed = TRUE)
  expect_no_match(svg, "Most viewed", fixed = TRUE)
  expect_error(plot_stats_card(get_example_stats(), file = NULL, panels = "pie"), "one to three")
  expect_error(plot_stats_card(get_example_stats(), file = NULL, days = 0), "days")
  expect_error(plot_stats_card(get_example_stats(), file = tempfile(fileext = ".jpg")),
               ".png or .svg")
})

test_that("repositories missing from the last collection are left out", {
  stats <- get_example_stats()
  stats$repos <- stats$repos[stats$repos$repo != "tidysurvey", ]
  expect_no_match(plot_stats_card(stats, file = NULL), "tidysurvey", fixed = TRUE)
})

test_that("names are escaped, and the card is a valid SVG and PNG", {
  stats <- get_example_stats()
  for (name in c("repos", "views", "clones")) {
    stats[[name]]$repo[stats[[name]]$repo == "tidysurvey"] <- "tidy<survey>&co"
  }
  svg <- plot_stats_card(stats, file = NULL)
  expect_match(svg, "tidy&lt;survey&gt;&amp;co", fixed = TRUE)
  svg_file <- tempfile(fileext = ".svg")
  png_file <- tempfile(fileext = ".png")
  plot_stats_card(stats, svg_file)
  plot_stats_card(stats, png_file, width = 450)   # rsvg parses the SVG to draw it
  expect_true(startsWith(readLines(svg_file, n = 1), "<svg"))
  expect_equal(readBin(png_file, "raw", 8), as.raw(c(0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a)))
})

test_that("an empty history draws a card without charts", {
  dir <- tempfile()
  dir.create(dir)
  svg <- plot_stats_card(read_stats(dir), file = NULL)
  expect_match(svg, "No data yet", fixed = TRUE)
  unlink(dir, recursive = TRUE)
})

test_that("the card ends on the last full day, before the day of the collection", {
  stats <- get_example_stats()
  d <- card_data(stats, 30)
  expect_equal(d$end, as.Date("2026-12-02"))
  expect_equal(d$ndays, 30)
  expect_true(any(startsWith(stats$actions$created, "2026-12-03")))   # a run on that morning
  expect_false(any(d$actions$date == "2026-12-03"))
  # the traffic of the day of the collection, where GitHub gives it, is left out too
  stats$views <- rbind(stats$views, data.frame(repo = "plotkit", date = "2026-12-03", count = 1,
                                               uniques = 1))
  expect_equal(card_data(stats, 30)$end, as.Date("2026-12-02"))
  # without traffic, the runs end on the same day
  stats$views <- stats$views[0, ]
  stats$clones <- stats$clones[0, ]
  expect_equal(card_data(stats, 30)$end, as.Date("2026-12-02"))
})

test_that("bars have tooltips, and the card has no ids to clash with another one", {
  svg <- plot_stats_card(get_example_stats(), file = NULL)
  expect_match(svg, "<title>2 Dec 2026: [0-9]+ page views?</title>")
  expect_match(svg, "<title>tidysurvey: [0-9,]+ page views</title>")
  expect_match(svg, 'aria-label="GitHub statistics of example-user"', fixed = TRUE)
  expect_no_match(svg, ' id="', fixed = TRUE)
  expect_equal(tip_text("R", 1, c("repository", "repositories")), "R: 1 repository")
  expect_equal(tip_text("x", 1284, c("star", "stars")), "x: 1,284 stars")
})

test_that("the axis of a column chart counts in whole numbers", {
  axis <- function(values) {
    data <- data.frame(date = as.Date("2026-12-01") + seq_along(values) - 1, value = values)
    svg <- columns_svg(data, 24, 260, card_colors("dark"), c("star", "stars"))
    found <- regmatches(svg, gregexpr('font-size="10"[^>]*text-anchor="end">[0-9,]+<', svg))[[1]]
    sub('.*>([0-9,]+)<$', "\\1", found)
  }
  # pretty() steps by a half up to 2, which whole-number labels would write as 0, 1, 1, 1, 2
  expect_equal(axis(c(2, 2, 2)), c("0", "1", "2"))
  expect_equal(axis(c(0, 1, 1)), c("0", "1"))
  expect_equal(axis(c(1, 3, 4)), c("0", "1", "2", "3", "4"))
  expect_equal(axis(c(5, 60, 12)), c("0", "20", "40", "60"))
})

test_that("a day at either end with the traffic of few repositories is left out", {
  day <- function(date, repos) data.frame(repo = repos, date = date)
  rows <- rbind(day("2026-11-18", "a"), day("2026-11-19", c("a", "b", "c")),
                day("2026-11-20", c("a", "b", "c")), day("2026-11-21", "b"))
  expect_equal(traffic_range(rows), as.Date(c("2026-11-19", "2026-11-20")))
  # two repositories, one a day behind: its extra day is left out
  rows <- rbind(day("2026-11-18", "a"), day("2026-11-19", c("a", "b")))
  expect_equal(traffic_range(rows), as.Date(c("2026-11-19", "2026-11-19")))
  # one repository: every day is kept
  expect_equal(traffic_range(day(c("2026-11-18", "2026-11-19"), "a")),
               as.Date(c("2026-11-18", "2026-11-19")))
  # on the card: one repository a day behind the others does not add a quiet first day
  stats <- get_example_stats()
  stats$views <- rbind(data.frame(repo = "plotkit", date = "2026-11-02", count = 2, uniques = 1),
                       stats$views)
  expect_match(plot_stats_card(stats, file = NULL, days = 60), "3 Nov – 2 Dec 2026", fixed = TRUE)
})

test_that("the contributions card shows the contributions, the streaks and the languages", {
  svg <- plot_contributions_card(get_example_stats(), file = NULL)
  for (text in c("GitHub contributions", "14 Mar 2019 \u2013 3 Dec 2026", "since Mar 2019",
                 "Last 12 months", "public repositories", "Current streak", "23 days",
                 "since 10 Nov", "Longest streak", "41 days", "7 Apr \u2013 17 May 2025",
                 "per month, Dec 2025 \u2013 Nov 2026", "Languages by commits",
                 "Languages by repositories", "<title>Nov 2026: ")) {
    expect_match(svg, text, fixed = TRUE)
  }
  expect_no_match(svg, "Clones include", fixed = TRUE)
  # the 12 months are full ones, before the month of the collection
  d <- card_data(get_example_stats(), 30)
  expect_equal(format(d$months$date, "%Y-%m"), format(seq(as.Date("2025-12-01"), by = "month",
                                                          length.out = 12), "%Y-%m"))
  contrib <- get_example_stats()$contributions
  expect_equal(sum(d$months$value),
               sum(contrib$count[contrib$date >= "2025-12-01" & contrib$date < "2026-12-01"]))
})

test_that("streaks run on until the day before the collection", {
  day <- as.Date("2026-12-01") + 0:7
  contrib <- data.frame(date = format(day), count = c(1, 2, 1, 0, 3, 1, 1, 0))
  s <- streaks(contrib, as.Date("2026-12-08"))       # no contribution yet on the 8th
  expect_equal(s$current$length, 3)
  expect_equal(s$current$start, as.Date("2026-12-05"))
  expect_equal(s$longest$start, as.Date("2026-12-05"))   # of two equal streaks, the latest
  expect_equal(streaks(contrib, as.Date("2026-12-09"))$current$length, 0)
  expect_equal(streaks(contrib[0, ], as.Date("2026-12-09"))$longest$length, 0)
})

test_that("a card without contributions says so", {
  stats <- get_example_stats()
  stats$contributions <- stats$contributions[0, ]
  stats$commits <- stats$commits[0, ]
  svg <- plot_contributions_card(stats, file = NULL)
  for (text in c("none running", "none yet", "Nothing in these months", "No data yet")) {
    expect_match(svg, text, fixed = TRUE)
  }
})

test_that("the languages are rings in GitHub's colours, with a legend of their shares", {
  svg <- plot_contributions_card(get_example_stats(), file = NULL)
  expect_match(svg, 'fill="#198CE7"', fixed = TRUE)                 # R, in GitHub's blue
  expect_match(svg, "<title>R: 4 repositories (50%)</title>", fixed = TRUE)
  expect_match(svg, "<title>Shell: 71 commits (2.9%)</title>", fixed = TRUE)
  expect_match(svg, ">12.5%</text>", fixed = TRUE)                  # a share in the legend
  expect_match(svg, ">repositories</text>", fixed = TRUE)           # under the total, in the middle
})

test_that("a ring keeps five languages, and the rest as Other, last", {
  expect_equal(group_top(letters[1:6], 6:1, other = TRUE)$label, letters[1:6])   # six: all of them
  top <- group_top(letters[1:7], 7:1, other = TRUE)
  expect_equal(top$label, c(letters[1:5], "Other"))
  expect_equal(top$value, c(7:3, 3))
  expect_equal(group_top(letters[1:7], 7:1)$label, letters[1:5])                 # bars: five
  dark <- card_colors("dark")
  svg <- ring_svg(top, 24, 262, dark, c("commit", "commits"))
  expect_match(svg, "<title>Other: 3 commits (10.7%)</title>", fixed = TRUE)
  expect_match(svg, ">28</text>", fixed = TRUE)                                  # the total
  expect_equal(lengths(regmatches(svg, gregexpr("<path ", svg))), 6)
  expect_match(ring_svg(top[1, ], 24, 262, dark, c("commit", "commits")), "<circle", fixed = TRUE)
  expect_match(ring_svg(top[0, ], 24, 262, dark, c("commit", "commits")), "No data yet",
               fixed = TRUE)
})

test_that("a colour that would fade into the card is made to stand out, and no more", {
  dark <- card_colors("dark")
  light <- card_colors("light")
  expect_equal(language_colors("R", dark), "#198CE7")                  # as GitHub has it
  expect_equal(language_colors(c("Other", "No such language"), dark), rep(dark$muted, 2))
  powershell <- language_colors("PowerShell", dark)                    # #012456, nearly black
  expect_gte(contrast_ratio(powershell, dark$surface), 2)
  expect_lt(contrast_ratio(powershell, dark$surface), 2.3)
  javascript <- language_colors("JavaScript", light)                   # #F1E05A, on white
  expect_gte(contrast_ratio(javascript, light$surface), 2)
  expect_equal(contrast_ratio("#000000", "#ffffff"), 21)
})
