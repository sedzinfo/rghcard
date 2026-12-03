#' Draw a GitHub statistics card
#'
#' Draws the statistics that [collect_stats()] collects as a card for a GitHub profile: a row of
#' key figures and up to three charts, as a PNG or an SVG file, in a dark or a light mode.
#'
#' The key figures are the repositories and their stars; the page views and clones of the last
#' `days` days, or the forks when there is no traffic; the downloads of release files; and the
#' GitHub Actions runs of the last `days` days. Each chart is one of:
#'
#' * `"views"`, `"clones"`, `"actions"`: page views, clones or GitHub Actions runs per day, with
#'   the busiest day labelled.
#' * `"top_viewed"`, `"top_cloned"`: the five repositories with the most page views or clones.
#' * `"top_starred"`: the five repositories with the most stars.
#' * `"languages"`: the number of repositories per main language, five languages at most.
#' * `"contributions"`, `"commit_languages"`: the charts of [contributions_card()].
#'
#' Clones include automated ones (GitHub Actions runs, package builders, app deployments), and
#' a card with traffic says so under the charts. Repositories that were not in the last
#' collection (deleted, made private) are left out.
#'
#' @param stats The statistics: what [collect_stats()] or [read_stats()] return, or the folder of
#'   the history.
#' @param file The card: a `.png` or an `.svg` file. `NULL` returns the SVG code instead.
#' @param theme `"dark"` or `"light"`: the colours of GitHub's dark or light mode.
#' @param days Count the traffic and runs of the last `days` days, up to the last full day
#'   collected: the day before the collection, which GitHub was still counting.
#' @param panels One to three charts, from `"views"`, `"clones"`, `"actions"`, `"top_viewed"`,
#'   `"top_cloned"`, `"top_starred"`, `"languages"`, `"contributions"` and `"commit_languages"`.
#'   By default `c("views", "clones", "top_viewed")` with traffic, `c("actions", "top_starred",
#'   "languages")` without.
#' @param title The title, by default the user name.
#' @param width Width of the card in pixels. A PNG has twice as many, to stay sharp on
#'   high-resolution screens.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [contributions_card()] draws the contributions, and [use_rghcard_action()] refreshes
#'   both cards on your profile every week.
#' @export
#' @examples
#' stats_card(example_stats(), tempfile(fileext = ".png"))
#' stats_card(example_stats(), tempfile(fileext = ".svg"), theme = "light",
#'            panels = c("views", "top_starred", "languages"))
stats_card <- function(stats = "rghcard-data", file = "rghcard-stats.png",
                       theme = c("dark", "light"), days = 30, panels = NULL, title = NULL,
                       width = 900) {
  draw_card("stats", stats, file, match.arg(theme), days, panels, title, width)
}

#' Draw a GitHub contributions card
#'
#' Draws the contributions that [collect_stats()] collects, the numbers of the contribution graph
#' of a GitHub profile, as a card: a row of key figures and up to three charts, as a PNG or an
#' SVG file, in a dark or a light mode.
#'
#' The key figures are the contributions since the user joined GitHub and in the 12 full months
#' before the collection, the commits, and the current and the longest streak of days with
#' contributions. A streak still runs on the day of the collection when that day has no
#' contribution yet. By default the charts are:
#'
#' * `"contributions"`: the contributions per month in the 12 full months before the
#'   collection, with the busiest month labelled.
#' * `"commit_languages"`: the commits per main language of their repositories, five languages
#'   at most.
#' * `"languages"`: the repositories per main language, five languages at most.
#'
#' Contributions are what the contribution graph of a GitHub profile counts, in UTC days:
#' commits, issues, pull requests, reviews, discussions, and new and forked repositories, with
#' the private ones as bare numbers when the profile shows them. The commits and their languages
#' are those in public repositories, unless [collect_stats()] was asked for the private ones.
#'
#' @inheritParams stats_card
#' @param panels One to three charts: `"contributions"`, `"commit_languages"` and `"languages"`,
#'   or those of [stats_card()]. By default `c("contributions", "commit_languages",
#'   "languages")`.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [stats_card()] draws the repositories and their traffic, and [use_rghcard_action()]
#'   refreshes both cards on your profile every week.
#' @export
#' @examples
#' contributions_card(example_stats(), tempfile(fileext = ".png"))
#' contributions_card(example_stats(), tempfile(fileext = ".svg"), theme = "light")
contributions_card <- function(stats = "rghcard-data", file = "rghcard-contributions.png",
                               theme = c("dark", "light"), panels = NULL, title = NULL,
                               width = 900) {
  draw_card("contributions", stats, file, match.arg(theme), 30, panels, title, width)
}

# checks the arguments of a card, draws it and writes it to `file`
draw_card <- function(kind, stats, file, theme, days, panels, title, width) {
  if (is.character(stats)) stats <- read_stats(stats)
  if (!inherits(stats, "rghcard_stats")) {
    stop("`stats` must come from collect_stats() or read_stats(), or be the folder of the history.",
         call. = FALSE)
  }
  if (!is.null(panels) && (!length(panels) || length(panels) > 3 || !all(panels %in% panel_kinds))) {
    stop("`panels` must be one to three of: ", paste(panel_kinds, collapse = ", "), ".",
         call. = FALSE)
  }
  if (!is.numeric(days) || length(days) != 1 || days < 1) {
    stop("`days` must be a number of days, 1 or more.", call. = FALSE)
  }
  svg <- card_svg(kind, stats, theme, round(days), panels, title, width)
  if (is.null(file)) return(svg)
  if (!dir.exists(dirname(file))) dir.create(dirname(file), recursive = TRUE)
  if (grepl("\\.svg$", file, ignore.case = TRUE)) {
    writeLines(enc2utf8(svg), file, useBytes = TRUE)
  } else if (grepl("\\.png$", file, ignore.case = TRUE)) {
    rsvg::rsvg_png(charToRaw(enc2utf8(svg)), file, width = 2 * width)
  } else {
    stop("`file` must end in .png or .svg.", call. = FALSE)
  }
  invisible(file)
}

panel_kinds <- c("views", "clones", "actions", "top_viewed", "top_cloned", "top_starred",
                 "languages", "contributions", "commit_languages")

card_font <- "-apple-system, BlinkMacSystemFont, 'Segoe UI', 'Noto Sans', Helvetica, Arial, sans-serif"

# GitHub's surfaces, borders and inks; the bars take slot 1 (blue) of a palette checked for
# contrast and colour vision deficiency against each surface
card_colors <- function(theme) {
  switch(theme,
         dark = list(surface = "#0d1117", border = "#3d444d", grid = "#21262d", axis = "#3d444d",
                     text = "#e6edf3", muted = "#9198a1", series = "#338ced"),
         light = list(surface = "#ffffff", border = "#d1d9e0", grid = "#eff2f5", axis = "#d1d9e0",
                      text = "#1f2328", muted = "#59636e", series = "#257de0"))
}

# the numbers on the cards: the repositories of the last collection, the traffic and runs of the
# last `days` days up to the last full day collected, and the contributions
card_data <- function(stats, days) {
  repos <- stats$repos
  latest <- repos[repos$date == suppressWarnings(max(repos$date)), , drop = FALSE]
  keep <- function(df) df[df$repo %in% latest$repo, , drop = FALSE]
  views <- keep(stats$views)
  clones <- keep(stats$clones)
  actions <- keep(stats$actions)
  actions$date <- substr(actions$created, 1, 10)
  updated <- attr(stats, "updated")
  if (!length(updated) || is.na(updated)) updated <- as.Date(Sys.time(), tz = "UTC")
  # the card ends on the last full day: GitHub is still counting the day of the collection
  last_full <- updated - 1
  traffic <- nrow(views) > 0 || nrow(clones) > 0
  if (traffic) {
    range <- traffic_range(rbind(views[c("repo", "date")], clones[c("repo", "date")]))
    end <- min(range[2], last_full)
    first <- range[1]
  } else {
    end <- last_full
    first <- if (nrow(actions)) min(as.Date(actions$date), na.rm = TRUE) else end
  }
  start <- min(max(end - days + 1, first), end)
  in_window <- function(df) {
    d <- as.Date(df$date)
    df[which(d >= start & d <= end), , drop = FALSE]
  }
  releases <- keep(stats$releases)
  releases <- releases[releases$fetched == suppressWarnings(max(releases$fetched)), , drop = FALSE]
  c(list(latest = latest, views = in_window(views), clones = in_window(clones),
         actions = in_window(actions), has_actions = nrow(actions) > 0, releases = releases,
         traffic = traffic, start = start, end = end, ndays = as.integer(end - start) + 1,
         updated = updated),
    contribution_data(stats, updated))
}

# the contributions up to the collection, per month in the 12 full months before it, their
# streaks, and the commits
contribution_data <- function(stats, updated) {
  contrib <- stats$contributions
  contrib <- contrib[which(as.Date(contrib$date) <= updated), , drop = FALSE]
  this_month <- as.Date(format(updated, "%Y-%m-01"))
  months <- rev(seq(this_month, by = "-1 month", length.out = 13)[-1])
  month_of <- substr(contrib$date, 1, 7)
  per_month <- vapply(format(months, "%Y-%m"), function(m) sum(contrib$count[month_of == m]), 0,
                      USE.NAMES = FALSE)
  joined <- attr(stats, "joined")
  if (!length(joined) || is.na(joined)) {
    joined <- if (nrow(contrib)) min(as.Date(contrib$date)) else as.Date(NA)
  }
  list(contributions = contrib, months = data.frame(date = months, value = per_month),
       streaks = streaks(contrib, updated), joined = joined, commits = stats$commits)
}

# the current and the longest streak of days with contributions: first day, last day and
# length. The current one still runs when the day of the collection has none yet
streaks <- function(contrib, today) {
  none <- list(start = as.Date(NA), end = as.Date(NA), length = 0)
  active <- sort(unique(as.Date(contrib$date[which(contrib$count > 0)])))
  if (!length(active)) return(list(current = none, longest = none))
  days <- seq(min(active), max(today, max(active)), by = "day")
  runs <- rle(days %in% active)
  last <- cumsum(runs$lengths)
  runs <- data.frame(start = days[last - runs$lengths + 1], end = days[last],
                     length = runs$lengths)[runs$values, , drop = FALSE]
  longest <- runs[max(which(runs$length == max(runs$length))), ]   # the latest of equal ones
  current <- runs[nrow(runs), ]
  list(current = if (current$end >= today - 1) as.list(current) else none,
       longest = as.list(longest))
}

# the first and last day of the traffic that most repositories cover. GitHub gives the 14 days
# up to the last day it has counted for each repository, which for some is a day earlier than for
# the rest: the first day of the first collection then has the traffic of those few only, and the
# last day of a collection can lack theirs. A day at either end with the traffic of at most half
# as many repositories as the day next to it is left out, rather than drawn as a quiet day.
traffic_range <- function(rows) {
  days <- sort(unique(rows$date))
  coverage <- vapply(days, function(d) length(unique(rows$repo[rows$date == d])), 0)
  first <- 1
  last <- length(days)
  while (first < last && coverage[first] <= coverage[first + 1] / 2) first <- first + 1
  while (last > first && coverage[last] <= coverage[last - 1] / 2) last <- last - 1
  as.Date(days[c(first, last)])
}

period_text <- function(n) if (n == 1) "last day" else paste("last", n, "days")

card_tiles <- function(d) {
  period <- period_text(d$ndays)
  tiles <- list(
    list("Repositories", fmt_compact(nrow(d$latest)),
         if (any(d$latest$private)) "public and private" else "public"),
    list("Stars", fmt_compact(sum(d$latest$stars)), "total")
  )
  if (d$traffic) {
    tiles <- c(tiles, list(list("Page views", fmt_compact(sum(d$views$count)), period),
                           list("Clones", fmt_compact(sum(d$clones$count)), period)))
  } else {
    tiles <- c(tiles, list(list("Forks", fmt_compact(sum(d$latest$forks)), "total")))
  }
  if (nrow(d$releases)) {
    tiles <- c(tiles, list(list("Release downloads", fmt_compact(sum(d$releases$downloads)),
                                "all time")))
  }
  if (d$has_actions) {
    tiles <- c(tiles, list(list("Actions runs", fmt_compact(nrow(d$actions)), period)))
  }
  tiles
}

# the key figures of the contributions card
contribution_tiles <- function(d) {
  s <- d$streaks
  year <- format(d$updated, "%Y")
  # 25 Sep, with the year when it is not the year of the collection
  day_text <- function(x) if (format(x, "%Y") == year) fmt_day(x) else paste(fmt_day(x), format(x, "%Y"))
  days_text <- function(n) paste(formatC(n, format = "d", big.mark = ","), if (n == 1) "day" else "days")
  longest <- if (!s$longest$length) {
    "none yet"
  } else if (s$longest$start == s$longest$end) {
    day_text(s$longest$end)
  } else if (format(s$longest$start, "%Y") == year && format(s$longest$end, "%Y") == year) {
    paste0(fmt_day(s$longest$start), " \u2013 ", fmt_day(s$longest$end))
  } else {
    fmt_range(s$longest$start, s$longest$end)   # 7 Apr - 17 May 2025
  }
  list(
    list("Contributions", fmt_compact(sum(d$contributions$count)),
         if (is.na(d$joined)) "all time" else paste("since", fmt_month(d$joined))),
    list("Last 12 months", fmt_compact(sum(d$months$value)), "contributions"),
    list("Commits", fmt_compact(sum(d$commits$commits)),
         if (isTRUE(any(d$commits$private))) "public and private" else "public repositories"),
    list("Current streak", days_text(s$current$length),
         if (s$current$length) paste("since", day_text(s$current$start)) else "none running"),
    list("Longest streak", days_text(s$longest$length), longest)
  )
}

# one value per day from `start` to `end`, 0 on days without rows
daily <- function(df, start, end, value = NULL) {
  days <- seq(start, end, by = "day")
  v <- if (is.null(value)) rep(1, nrow(df)) else df[[value]]
  total <- as.numeric(tapply(v, factor(df$date, levels = format(days)), sum))
  total[is.na(total)] <- 0
  data.frame(date = days, value = total)
}

# the `n` largest totals per group, largest first
group_top <- function(group, value, n = 5) {
  if (!length(group)) return(data.frame(label = character(), value = numeric()))
  total <- tapply(value, group, sum)
  total <- total[!is.na(total) & total > 0]
  total <- total[order(-total, names(total))]
  utils::head(data.frame(label = names(total), value = as.numeric(total)), n)
}

# each chart: its form, title, subtitle, data, and the unit of its values (one, several) for
# the tooltips
panel_data <- function(kind, d) {
  period <- period_text(d$ndays)
  switch(kind,
         views = list(type = "columns", title = "Page views", subtitle = paste("per day,", period),
                      data = daily(d$views, d$start, d$end, "count"),
                      unit = c("page view", "page views")),
         clones = list(type = "columns", title = "Clones", subtitle = paste("per day,", period),
                       data = daily(d$clones, d$start, d$end, "count"), unit = c("clone", "clones")),
         actions = list(type = "columns", title = "GitHub Actions runs",
                        subtitle = paste("per day,", period),
                        data = daily(d$actions, d$start, d$end), unit = c("run", "runs")),
         top_viewed = list(type = "bars", title = "Most viewed repositories",
                           subtitle = paste("page views,", period),
                           data = group_top(d$views$repo, d$views$count),
                           unit = c("page view", "page views")),
         top_cloned = list(type = "bars", title = "Most cloned repositories",
                           subtitle = paste("clones,", period),
                           data = group_top(d$clones$repo, d$clones$count),
                           unit = c("clone", "clones")),
         top_starred = list(type = "bars", title = "Most starred repositories", subtitle = "stars",
                            data = group_top(d$latest$repo, d$latest$stars),
                            unit = c("star", "stars")),
         languages = list(type = "bars", title = "Languages by repositories",
                          subtitle = "repositories per main language",
                          data = group_top(d$latest$language, rep(1, nrow(d$latest))),
                          unit = c("repository", "repositories")),
         contributions = list(type = "columns", by = "month", title = "Contributions",
                              subtitle = paste0("per month, ", fmt_month(d$months$date[1]),
                                                " \u2013 ", fmt_month(d$months$date[12])),
                              data = d$months, unit = c("contribution", "contributions")),
         commit_languages = list(type = "bars", title = "Languages by commits",
                                 subtitle = "commits per repository language",
                                 data = group_top(d$commits$language, d$commits$commits),
                                 unit = c("commit", "commits")))
}

# the text of a tooltip: "3 Dec 2026: 45 page views"
tip_text <- function(label, value, unit) {
  paste0(label, ": ", formatC(value, format = "d", big.mark = ","), " ",
         if (value == 1) unit[1] else unit[2])
}

# the card of `kind`, "stats" or "contributions", as SVG code
card_svg <- function(kind, stats, theme, days, panels, title, width) {
  col <- card_colors(theme)
  d <- card_data(stats, days)
  contributions <- kind == "contributions"
  if (is.null(panels)) {
    panels <- if (contributions) {
      c("contributions", "commit_languages", "languages")
    } else if (d$traffic) {
      c("views", "clones", "top_viewed")
    } else {
      c("actions", "top_starred", "languages")
    }
  }
  user <- attr(stats, "user")
  if (!length(user) || is.na(user)) user <- "GitHub"
  heading <- if (contributions) "GitHub contributions" else "GitHub statistics"
  # the days the numbers cover, and a note under the charts
  range <- if (!contributions) {
    fmt_range(d$start, d$end)
  } else if (!is.na(d$joined)) {
    fmt_range(d$joined, d$updated)
  } else {
    ""
  }
  note <- if (contributions) {
    "Contributions as the contribution graph of the GitHub profile counts them."
  } else if (d$traffic) {
    "Clones include automated ones: GitHub Actions runs, package builders, app deployments."
  }
  W <- 900
  H <- 490
  pad <- 24
  tiles <- if (contributions) contribution_tiles(d) else card_tiles(d)
  summary <- paste(vapply(tiles, function(t) paste0(t[[1]], ": ", t[[2]], " (", t[[3]], ")"), ""),
                   collapse = ", ")
  # named by aria-label and described by <desc>, without ids, which would clash between two cards
  # drawn inline on one page
  label <- paste(heading, "of", user)
  svg <- c(
    sprintf(paste0('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" ',
                   'viewBox="0 0 %d %d" role="img" aria-label="%s" font-family="%s">'),
            width, round(width * H / W), W, H, esc(label), card_font),
    sprintf("<title>%s</title>", esc(label)),
    sprintf("<desc>%s</desc>", esc(paste0(summary, if (nzchar(range)) ", ", range, "."))),
    sprintf('<rect x="0.5" y="0.5" width="%d" height="%d" rx="6" fill="%s" stroke="%s"/>',
            W - 1, H - 1, col$surface, col$border)
  )
  # title and the days the numbers cover
  if (is.null(title)) {
    svg <- c(svg, sprintf(paste0('<text x="%d" y="46" font-size="20" fill="%s"><tspan font-weight="600">',
                                 '%s</tspan><tspan dx="7" fill="%s">\u00b7 %s</tspan></text>'),
                          pad, col$text, esc(user), col$muted, heading))
  } else {
    svg <- c(svg, text_el(pad, 46, title, 20, col$text, 600))
  }
  svg <- c(svg, text_el(W - pad, 46, range, 12, col$muted, anchor = "end"))
  # key figures: label, value and what it covers, divided by hairlines
  tile_w <- (W - 2 * pad) / length(tiles)
  for (i in seq_along(tiles)) {
    x <- pad + (i - 1) * tile_w
    tx <- if (i == 1) x else x + 16
    if (i > 1) {
      svg <- c(svg, sprintf('<line x1="%.1f" y1="76" x2="%.1f" y2="146" stroke="%s" stroke-width="1"/>',
                            x, x, col$border))
    }
    svg <- c(svg, text_el(tx, 92, tiles[[i]][[1]], 12, col$muted),
             text_el(tx, 124, tiles[[i]][[2]], 26, col$text, 600),
             text_el(tx, 143, tiles[[i]][[3]], 11, col$muted))
  }
  # the charts
  gap <- 32
  panel_w <- (W - 2 * pad - gap * (length(panels) - 1)) / length(panels)
  for (i in seq_along(panels)) {
    x <- pad + (i - 1) * (panel_w + gap)
    p <- panel_data(panels[i], d)
    svg <- c(svg, text_el(x, 190, p$title, 13, col$text, 600),
             text_el(x, 207, p$subtitle, 11, col$muted),
             if (p$type == "columns") {
               columns_svg(p$data, x, panel_w, col, p$unit, if (is.null(p$by)) "day" else p$by)
             } else {
               bars_svg(p$data, x, panel_w, col, p$unit)
             })
  }
  if (!is.null(note)) svg <- c(svg, text_el(pad, H - 18, note, 11, col$muted))
  svg <- c(svg, text_el(W - pad, H - 18, paste("rghcard \u00b7 updated", fmt_day(d$updated),
                                               format(d$updated, "%Y")), 11, col$muted,
                        anchor = "end"),
           "</svg>")
  paste(svg, collapse = "\n")
}

text_el <- function(x, y, label, size, fill, weight = 400, anchor = "start") {
  sprintf('<text x="%.1f" y="%.1f" font-size="%s" font-weight="%d" fill="%s" text-anchor="%s">%s</text>',
          x, y, size, weight, fill, anchor, esc(label))
}

# columns per day or month: hairline grid, rounded tops, square at the baseline, the busiest day
# or month labelled; each column has its day or month and value as a tooltip, where the SVG is
# shown itself (not as a PNG)
columns_svg <- function(data, x, w, col, unit, by = "day") {
  top_y <- 232
  base_y <- 420
  v <- data$value
  axis_label <- if (by == "month") fmt_month else fmt_day
  tip_label <- if (by == "month") fmt_month else function(d) paste(fmt_day(d), format(d, "%Y"))
  if (!length(v) || max(v) <= 0) {
    return(text_el(x + w / 2, 330, if (by == "month") "Nothing in these months" else "Nothing on these days",
                   12, col$muted, anchor = "middle"))
  }
  ticks <- pretty(c(0, max(v)), n = 3)
  ticks <- ticks[ticks >= 0]
  top <- max(ticks)
  labels <- fmt_axis(ticks)
  x0 <- x + max(text_width(labels, 10)) + 6
  x1 <- x + w
  y_of <- function(value) base_y - value / top * (base_y - top_y)
  out <- character()
  for (j in seq_along(ticks)) {
    out <- c(out, sprintf('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="1"/>',
                          x0, y_of(ticks[j]), x1, y_of(ticks[j]),
                          if (ticks[j] == 0) col$axis else col$grid),
             text_el(x0 - 6, y_of(ticks[j]) + 3.5, labels[j], 10, col$muted, anchor = "end"))
  }
  n <- length(v)
  slot <- (x1 - x0) / n
  bar_w <- max(1, min(24, slot - 2))   # thin bars with a 2 px gap between neighbours
  for (i in which(v > 0)) {
    out <- c(out, column_path(x0 + (i - 1) * slot + (slot - bar_w) / 2, y_of(v[i]), bar_w,
                              base_y - y_of(v[i]), col$series,
                              tip_text(tip_label(data$date[i]), v[i], unit)))
  }
  peak <- which.max(v)
  cx <- min(max(x0 + (peak - 0.5) * slot, x0 + 12), x1 - 12)
  out <- c(out, text_el(cx, y_of(v[peak]) - 6, fmt_compact(v[peak]), 11, col$text, anchor = "middle"),
           text_el(x0, base_y + 16, axis_label(data$date[1]), 10, col$muted),
           text_el(x1, base_y + 16, axis_label(data$date[n]), 10, col$muted, anchor = "end"))
  paste(out, collapse = "\n")
}

# ranked bars: the name over the bar, the value at its tip
bars_svg <- function(data, x, w, col, unit) {
  if (!nrow(data)) return(text_el(x + w / 2, 330, "No data yet", 12, col$muted, anchor = "middle"))
  values <- fmt_compact(data$value)
  max_len <- w - max(text_width(values, 11)) - 8
  out <- character()
  for (i in seq_len(nrow(data))) {
    y <- 226 + (i - 1) * 40
    len <- max(2, data$value[i] / max(data$value) * max_len)
    out <- c(out, text_el(x, y + 12, fit_text(data$label[i], 12, w), 12, col$text),
             bar_path(x, y + 19, len, 10, col$series, tip_text(data$label[i], data$value[i], unit)),
             text_el(x + len + 6, y + 28, values[i], 11, col$muted))
  }
  paste(out, collapse = "\n")
}

# a column with a 4 px rounded top and a square foot
column_path <- function(x, y, w, h, fill, tip) {
  r <- min(4, w / 2, h)
  sprintf('<path d="M%.2f,%.2f V%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f H%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f V%.2f Z" fill="%s"><title>%s</title></path>',
          x, y + h, y + r, r, r, x + r, y, x + w - r, r, r, x + w, y + r, y + h, fill, esc(tip))
}

# a bar with a 4 px rounded end and a square start
bar_path <- function(x, y, len, h, fill, tip) {
  r <- min(4, h / 2, len)
  sprintf('<path d="M%.2f,%.2f H%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f V%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f H%.2f Z" fill="%s"><title>%s</title></path>',
          x, y, x + len - r, r, r, x + len, y + r, y + h - r, r, r, x + len - r, y + h, x, fill,
          esc(tip))
}
