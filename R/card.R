##########################################################################################
# STATISTICS CARD
##########################################################################################
#' @title Draw a GitHub statistics card
#' @description Draws the statistics that [collect_stats()] collects as a card for a GitHub profile: a row of
#' key figures and up to three charts, as a PNG or an SVG file, in a dark or a light mode.
#' @details The key figures are the repositories and their stars; the page views and clones of the last
#' `days` days, or the forks when there is no traffic; the downloads of release files; and the
#' GitHub Actions runs of the last `days` days. Each chart is one of:
#'
#' * `"views"`, `"clones"`, `"actions"`: page views, clones or GitHub Actions runs per day, with
#'   the busiest day labeled.
#' * `"top_viewed"`, `"top_cloned"`: the five repositories with the most page views or clones.
#' * `"top_starred"`: the five repositories with the most stars.
#' * `"languages"`: the number of repositories per main language, as a ring with a legend: five
#'   languages at most, and the rest together as "Other", each in the color that GitHub gives
#'   the language.
#'
#' Each card also takes the charts of the others: [plot_contributions_card()],
#' [plot_activity_card()], [plot_visitors_card()], [plot_actions_card()] and [plot_code_card()]
#' list theirs.
#'
#' Clones include automated ones (GitHub Actions runs, package builders, app deployments), and
#' a card with traffic says so under the charts. Repositories that were not in the last
#' collection (deleted, made private) are left out.
#' @param stats The statistics: what [collect_stats()] or [read_stats()] return, or the folder of
#'   the history.
#' @param file The card: a `.png` or an `.svg` file. `NULL` returns the SVG code instead.
#' @param theme `"dark"` or `"light"`: the colors of GitHub's dark or light mode.
#' @param days Count the traffic and runs of the last `days` days, up to the last full day
#'   collected: the day before the collection, which GitHub was still counting.
#' @param panels One to three charts: `"views"`, `"clones"`, `"actions"`, `"top_viewed"`,
#'   `"top_cloned"`, `"top_starred"` and `"languages"`, or those of the other cards. By default
#'   `c("views", "clones", "top_viewed")` with traffic, `c("actions", "top_starred",
#'   "languages")` without.
#' @param title The title, by default the user name.
#' @param width Width of the card in pixels. A PNG has twice as many, to stay sharp on
#'   high-resolution screens.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [view_card()] shows the card in the Viewer or the Plots pane,
#'   [plot_contributions_card()], [plot_activity_card()], [plot_visitors_card()],
#'   [plot_actions_card()] and [plot_code_card()] draw the other cards, and
#'   [use_rghcard_action()] refreshes them on your profile.
#' @export
#' @examples
#' stats <- get_example_stats()
#' view_card(card = plot_stats_card(stats = stats, file = NULL), where = "plots")
#' card <- plot_stats_card(stats = stats, file = NULL, theme = "light",
#'                         panels = c("views", "top_starred", "languages"))
#' view_card(card = card, where = "plots")
#'
#' \dontrun{
#' # the card saved as an SVG or a PNG file
#' plot_stats_card(stats = stats, file = "rghcard-stats.svg")
#' plot_stats_card(stats = stats, file = "rghcard-stats.png")
#' }
plot_stats_card <- function(stats = "rghcard-data", file = "rghcard-stats.png",
                            theme = c("dark", "light"), days = 30, panels = NULL, title = NULL,
                            width = 900) {
  draw_card("stats", stats, file, match.arg(theme), days, panels, title, width)
}
##########################################################################################
# CONTRIBUTIONS CARD
##########################################################################################
#' @title Draw a GitHub contributions card
#' @description Draws the contributions that [collect_stats()] collects, the numbers of the contribution graph
#' of a GitHub profile, as a card: a row of key figures and up to three charts, as a PNG or an
#' SVG file, in a dark or a light mode.
#' @details The key figures are the contributions since the user joined GitHub and in the 12 full months
#' before the collection, the commits, and the current and the longest streak of days with
#' contributions. A streak still runs on the day of the collection when that day has no
#' contribution yet. By default the charts are:
#'
#' * `"contributions"`: the contributions per month in the 12 full months before the
#'   collection, with the busiest month labeled.
#' * `"commit_languages"`: the commits per main language of their repositories, as a ring with a
#'   legend: five languages at most, and the rest together as "Other", each in the color that
#'   GitHub gives the language.
#' * `"languages"`: the repositories per main language, as the same kind of ring.
#'
#' Contributions are what the contribution graph of a GitHub profile counts, in UTC days:
#' commits, issues, pull requests, reviews, discussions, and new and forked repositories, with
#' the private ones as bare numbers when the profile shows them. The commits and their languages
#' are those in public repositories, unless [collect_stats()] was asked for the private ones.
#' @inheritParams plot_stats_card
#' @param panels One to three charts: `"contributions"`, `"commit_languages"` and `"languages"`,
#'   or those of the other cards. By default `c("contributions", "commit_languages",
#'   "languages")`.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [view_card()] shows the card in the Viewer or the Plots pane, [plot_stats_card()]
#'   draws the repositories and their traffic, [plot_activity_card()] the kinds of
#'   contributions, and [use_rghcard_action()] refreshes the cards on your profile.
#' @export
#' @examples
#' stats <- get_example_stats()
#' view_card(card = plot_contributions_card(stats = stats, file = NULL), where = "plots")
#' card <- plot_contributions_card(stats = stats, file = NULL, theme = "light")
#' view_card(card = card, where = "plots")
#'
#' \dontrun{
#' # the card saved as an SVG or a PNG file
#' plot_contributions_card(stats = stats, file = "rghcard-contributions.svg")
#' plot_contributions_card(stats = stats, file = "rghcard-contributions.png")
#' }
plot_contributions_card <- function(stats = "rghcard-data", file = "rghcard-contributions.png",
                                    theme = c("dark", "light"), panels = NULL, title = NULL,
                                    width = 900) {
  draw_card("contributions", stats, file, match.arg(theme), 30, panels, title, width)
}
##########################################################################################
# ACTIVITY CARD
##########################################################################################
#' @title Draw a GitHub activity card
#' @description Draws how a GitHub user contributes, from what [collect_stats()] collects: their
#' pull requests, issues, reviews and new repositories, the days of the week they work on, and
#' the repositories they commit to most, as a card for a GitHub profile, a PNG or an SVG file, in
#' a dark or a light mode.
#' @details The key figures are the pull requests, issues, reviews and repositories that the user
#' created since they joined GitHub, as their contribution graph counts them, and their
#' followers. By default the charts are:
#'
#' * `"contribution_types"`: the contributions since the user joined GitHub by type, as a ring
#'   with a legend: commits, pull requests, issues, reviews, new repositories, and the private
#'   contributions that the profile shows as bare numbers. Each type has a color of its own.
#' * `"weekdays"`: the contributions of each day of the week in the 12 full months before the
#'   collection, as columns.
#' * `"top_committed"`: the five repositories with the most commits of the user since they joined
#'   GitHub, their own or those of others, whose names then start with their owner.
#'
#' The days are UTC days, as GitHub counts them. The contributions of each type come from the
#' same token as the contributions, so they are what the contributions card counts.
#' @inheritParams plot_stats_card
#' @param panels One to three charts: `"contribution_types"`, `"weekdays"` and `"top_committed"`,
#'   or those of the other cards. By default all three, in that order.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [view_card()] shows the card in the Viewer or the Plots pane,
#'   [plot_contributions_card()] draws the contributions themselves, and [use_rghcard_action()]
#'   refreshes the cards on your profile.
#' @export
#' @examples
#' stats <- get_example_stats()
#' view_card(card = plot_activity_card(stats = stats, file = NULL), where = "plots")
#' card <- plot_activity_card(stats = stats, file = NULL, theme = "light")
#' view_card(card = card, where = "plots")
#'
#' \dontrun{
#' # the card saved as an SVG or a PNG file
#' plot_activity_card(stats = stats, file = "rghcard-activity.svg")
#' plot_activity_card(stats = stats, file = "rghcard-activity.png")
#' }
plot_activity_card <- function(stats = "rghcard-data", file = "rghcard-activity.png",
                               theme = c("dark", "light"), panels = NULL, title = NULL,
                               width = 900) {
  draw_card("activity", stats, file, match.arg(theme), 30, panels, title, width)
}
##########################################################################################
# VISITORS CARD
##########################################################################################
#' @title Draw a GitHub visitors card
#' @description Draws who visits the repositories of a GitHub user and where they come from, from
#' what [collect_stats()] collects: their unique visitors and cloners, the sites that sent them
#' and the pages they viewed, in the last 14 days, as a card for a GitHub profile, a PNG or an SVG
#' file, in a dark or a light mode.
#' @details GitHub gives the sites that send visitors to a repository, and its most viewed pages,
#' only for its last 14 days as a whole, so this card covers those 14 days. The key figures are
#' the unique visitors and cloners, the page views, the sites that sent visitors and the
#' repositories that had any. GitHub counts the visitors of each repository on its own: someone
#' who visits two repositories counts twice. By default the charts are:
#'
#' * `"visitors"`: the unique visitors of each day, as columns.
#' * `"referrers"`: the five sites that sent the most page views, such as search engines, GitHub
#'   itself and the sites that link to the repositories.
#' * `"top_pages"`: the five most viewed pages of the repositories, each named by its path, without
#'   the user name.
#'
#' Like the page views of [plot_stats_card()], the visitors need a token of the user: without one
#' the card has no numbers. The names of the visitors are never collected: GitHub does not give
#' them.
#' @inheritParams plot_stats_card
#' @param panels One to three charts: `"visitors"`, `"referrers"` and `"top_pages"`, or those of
#'   the other cards. By default all three, in that order.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [view_card()] shows the card in the Viewer or the Plots pane, [plot_stats_card()]
#'   draws the page views and clones themselves, and [use_rghcard_action()] refreshes the cards on
#'   your profile.
#' @export
#' @examples
#' stats <- get_example_stats()
#' view_card(card = plot_visitors_card(stats = stats, file = NULL), where = "plots")
#' card <- plot_visitors_card(stats = stats, file = NULL, theme = "light")
#' view_card(card = card, where = "plots")
#'
#' \dontrun{
#' # the card saved as an SVG or a PNG file
#' plot_visitors_card(stats = stats, file = "rghcard-visitors.svg")
#' plot_visitors_card(stats = stats, file = "rghcard-visitors.png")
#' }
plot_visitors_card <- function(stats = "rghcard-data", file = "rghcard-visitors.png",
                               theme = c("dark", "light"), panels = NULL, title = NULL,
                               width = 900) {
  draw_card("visitors", stats, file, match.arg(theme), 14, panels, title, width)
}
##########################################################################################
# ACTIONS CARD
##########################################################################################
#' @title Draw a GitHub Actions card
#' @description Draws the GitHub Actions runs of the repositories of a user, from what
#' [collect_stats()] collects: how many ran, how many succeeded and failed, how long they took
#' and which workflows ran most, in the last `days` days, as a card for a GitHub profile, a PNG
#' or an SVG file, in a dark or a light mode.
#' @details The key figures are the runs, the share of the finished runs that succeeded, the runs
#' that failed, the time the runs took and the workflows that ran. A run takes the time from its
#' start to its end, as a clock measures it: not the minutes that GitHub bills, which add up the
#' jobs of a run that run side by side, and are free in public repositories. Runs collected
#' before rghcard 0.4.0 have no times. By default the charts are:
#'
#' * `"actions"`: the runs of each day, as columns, as on [plot_stats_card()].
#' * `"top_workflows"`: the five workflows with the most runs, those of the same name in several
#'   repositories together.
#' * `"run_time"`: the five repositories whose runs took the longest.
#'
#' `"top_failed"`, the five workflows with the most failed runs, can take the place of one.
#' @inheritParams plot_stats_card
#' @param days Count the runs of the last `days` days, up to the last full day collected: the day
#'   before the collection.
#' @param panels One to three charts: `"actions"`, `"top_workflows"`, `"run_time"` and
#'   `"top_failed"`, or those of the other cards. By default `c("actions", "top_workflows",
#'   "run_time")`.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [view_card()] shows the card in the Viewer or the Plots pane, [plot_stats_card()]
#'   counts the runs among the other statistics, and [use_rghcard_action()] refreshes the cards on
#'   your profile.
#' @export
#' @examples
#' stats <- get_example_stats()
#' view_card(card = plot_actions_card(stats = stats, file = NULL), where = "plots")
#' card <- plot_actions_card(stats = stats, file = NULL, theme = "light", days = 14,
#'                           panels = c("actions", "top_failed", "run_time"))
#' view_card(card = card, where = "plots")
#'
#' \dontrun{
#' # the card saved as an SVG or a PNG file
#' plot_actions_card(stats = stats, file = "rghcard-actions.svg")
#' plot_actions_card(stats = stats, file = "rghcard-actions.png")
#' }
plot_actions_card <- function(stats = "rghcard-data", file = "rghcard-actions.png",
                              theme = c("dark", "light"), days = 30, panels = NULL, title = NULL,
                              width = 900) {
  draw_card("actions", stats, file, match.arg(theme), days, panels, title, width)
}
##########################################################################################
# CODE CARD
##########################################################################################
#' @title Draw a GitHub code card
#' @description Draws the code of the repositories of a user, from what [collect_stats()]
#' collects: its size in each language, the largest repositories, the stars over the last 12
#' months, and the forks and watchers, as a card for a GitHub profile, a PNG or an SVG file, in a
#' dark or a light mode.
#' @details The key figures are the bytes of code in the repositories, the number of languages,
#' the stars, with those given in the last 12 months, the forks and the watchers. GitHub counts
#' the bytes of each language as in the language bar of a repository: without documentation,
#' vendored and generated files. By default the charts are:
#'
#' * `"code_languages"`: the bytes of code per language, as a ring with a legend: five
#'   languages at most, and the rest together as "Other", each in the color that GitHub gives
#'   the language. The rings of the other cards count repositories or commits instead.
#' * `"stars_history"`: the stars at the end of each of the 12 full months before the
#'   collection, as columns. A star taken back is gone from every month: GitHub keeps only those
#'   still given.
#' * `"largest"`: the five repositories with the most code.
#'
#' `"top_forked"` and `"top_watched"`, the five repositories with the most forks or watchers,
#' can take the place of one.
#' @inheritParams plot_stats_card
#' @param panels One to three charts: `"code_languages"`, `"stars_history"`, `"largest"`,
#'   `"top_forked"` and `"top_watched"`, or those of the other cards. By default
#'   `c("code_languages", "stars_history", "largest")`.
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @seealso [view_card()] shows the card in the Viewer or the Plots pane, [plot_stats_card()]
#'   draws the stars among the other statistics, and [use_rghcard_action()] refreshes the cards on
#'   your profile.
#' @export
#' @examples
#' stats <- get_example_stats()
#' view_card(card = plot_code_card(stats = stats, file = NULL), where = "plots")
#' card <- plot_code_card(stats = stats, file = NULL, theme = "light",
#'                        panels = c("code_languages", "top_forked", "top_watched"))
#' view_card(card = card, where = "plots")
#'
#' \dontrun{
#' # the card saved as an SVG or a PNG file
#' plot_code_card(stats = stats, file = "rghcard-code.svg")
#' plot_code_card(stats = stats, file = "rghcard-code.png")
#' }
plot_code_card <- function(stats = "rghcard-data", file = "rghcard-code.png",
                           theme = c("dark", "light"), panels = NULL, title = NULL, width = 900) {
  draw_card("code", stats, file, match.arg(theme), 30, panels, title, width)
}
##########################################################################################
# DRAW A CARD
##########################################################################################
#' @title Check the arguments of a card, draw it and write it
#' @description The work of each card function, such as [plot_stats_card()]: checks its arguments,
#' draws the card with [card_svg()] and writes it to `file`, as a PNG through rsvg or as the SVG
#' code itself.
#' @param kind The card: `"stats"`, `"contributions"`, `"activity"`, `"visitors"`, `"actions"` or
#'   `"code"`.
#' @inheritParams plot_stats_card
#' @return The file, invisibly, or the SVG code when `file` is `NULL`.
#' @keywords internal
#' @examples
#' svg <- rghcard:::draw_card(kind = "stats", stats = get_example_stats(), file = NULL,
#'                            theme = "dark", days = 30, panels = NULL, title = NULL,
#'                            width = 900)
#' view_card(card = svg, where = "plots")
#'
#' \dontrun{
#' # the card saved as a PNG file
#' rghcard:::draw_card(kind = "stats", stats = get_example_stats(), file = "rghcard-stats.png",
#'                     theme = "dark", days = 30, panels = NULL, title = NULL, width = 900)
#' }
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
##########################################################################################
# PANEL KINDS
##########################################################################################
#' @title The charts that a card can show
#' @description The values of `panels` in the card functions, such as [plot_stats_card()]; any card
#' can show any of them. [panel_data()] makes each chart.
#' @noRd
panel_kinds <- c("views", "clones", "actions", "top_viewed", "top_cloned", "top_starred",
                 "languages", "contributions", "commit_languages", "contribution_types",
                 "weekdays", "top_committed", "visitors", "referrers", "top_pages",
                 "top_workflows", "run_time", "top_failed", "code_languages", "stars_history",
                 "largest", "top_forked", "top_watched")
##########################################################################################
# CARD FONT
##########################################################################################
#' @title The fonts of the cards
#' @description The fonts of GitHub's own pages, the first that the machine has: on Linux, as on
#' the machines of GitHub Actions, Noto Sans.
#' @noRd
card_font <- "-apple-system, BlinkMacSystemFont, 'Segoe UI', 'Noto Sans', Helvetica, Arial, sans-serif"
##########################################################################################
# CARD COLORS
##########################################################################################
#' @title The colors of a card
#' @description GitHub's surfaces, borders and inks, in its dark or light mode. The columns and bars
#' take slot 1, the blue, of a palette checked for contrast and color vision deficiency against
#' each surface; the types of contributions take its first five slots, from [type_colors()]; the
#' rings of languages take the colors of the languages, from [language_colors()].
#' @param theme `"dark"` or `"light"`.
#' @return A list of colors: `surface`, `border`, `grid`, `axis`, `text`, `muted`, `series` and
#'   `categorical`, five colors in a fixed order.
#' @keywords internal
#' @examples
#' rghcard:::card_colors(theme = "dark")
card_colors <- function(theme) {
  # blue, orange, aqua, yellow and magenta: neighbors stay apart for color vision deficiency
  switch(theme,
         dark = list(surface = "#0d1117", border = "#3d444d", grid = "#21262d", axis = "#3d444d",
                     text = "#e6edf3", muted = "#9198a1", series = "#338ced",
                     categorical = c("#338ced", "#e76624", "#00a888", "#d28e05", "#e24d8b")),
         light = list(surface = "#ffffff", border = "#d1d9e0", grid = "#eff2f5", axis = "#d1d9e0",
                      text = "#1f2328", muted = "#59636e", series = "#257de0",
                      categorical = c("#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac")))
}
##########################################################################################
# CONTRIBUTION TYPE COLORS
##########################################################################################
#' @title The colors of the types of contributions
#' @description Each type of contribution has a color of its own, in a fixed order, so that it
#' keeps its color whichever types a user has: commits blue, pull requests orange, issues aqua,
#' reviews yellow and new repositories ("New repos") magenta, the first five slots of the palette of
#' [card_colors()]. Private contributions, whose types GitHub does not give, are gray.
#' @param types The names of the types, as the ring of the activity card shows them.
#' @inheritParams columns_svg
#' @return A color for each type, as `"#RRGGBB"`.
#' @keywords internal
#' @examples
#' rghcard:::type_colors(types = c("Commits", "Issues", "Private"),
#'                       col = rghcard:::card_colors(theme = "dark"))
type_colors <- function(types, col) {
  slots <- c("Commits", "Pull requests", "Issues", "Reviews", "New repos")
  fill <- col$categorical[match(types, slots)]
  fill[is.na(fill)] <- col$muted
  fill
}
##########################################################################################
# LANGUAGE COLORS
##########################################################################################
#' @title The colors of languages
#' @description GitHub's color of each language: the one that GitHub Linguist gives it and that
#' GitHub shows in the language bar of a repository, so that a language has the same color in
#' every ring and on every card. `"Other"`, and a language without a color, are gray.
#' [visible_color()] makes a color that would fade into the surface of the card stand out.
#' @param languages The names of the languages, as GitHub gives them.
#' @inheritParams columns_svg
#' @return A color for each language, as `"#RRGGBB"`.
#' @keywords internal
#' @examples
#' rghcard:::language_colors(languages = c("R", "Python", "PowerShell", "Other"),
#'                           col = rghcard:::card_colors(theme = "dark"))
#' rghcard:::language_colors(languages = c("JavaScript", "Shell"),
#'                           col = rghcard:::card_colors(theme = "light"))
language_colors <- function(languages, col) {
  known <- utils::read.csv(system.file("extdata", "language-colors.csv", package = "rghcard"))
  color <- known$color[match(languages, known$language)]
  vapply(color, function(hex) if (is.na(hex)) col$muted else visible_color(hex, col$surface), "",
         USE.NAMES = FALSE)
}
##########################################################################################
# VISIBLE COLOR
##########################################################################################
#' @title A color that stands out from the surface
#' @description Makes a color lighter on a dark surface, or darker on a light one, until its
#' contrast with the surface, as [contrast_ratio()] measures it, reaches `ratio`: by default 2:1,
#' enough to see a part of a ring whose name and share the legend gives in words. It steps the
#' lightness of the color in OKLab, a color space whose lightness follows the eye, and keeps its
#' hue.
#' @param hex The color, as `"#RRGGBB"`.
#' @param surface The color of the surface.
#' @param ratio The contrast to reach.
#' @return The color, as `"#RRGGBB"`: `hex` itself when it stands out enough already.
#' @keywords internal
#' @examples
#' # PowerShell on GitHub's dark mode: lighter
#' rghcard:::visible_color(hex = "#012456", surface = "#0d1117")
#' # JavaScript on its light mode: darker
#' rghcard:::visible_color(hex = "#F1E05A", surface = "#ffffff")
#' # R: as it is
#' rghcard:::visible_color(hex = "#198CE7", surface = "#0d1117")
visible_color <- function(hex, surface, ratio = 2) {
  if (contrast_ratio(hex, surface) >= ratio) return(hex)
  # linear RGB to OKLab, and back (Ottosson, 2020)
  m1 <- matrix(c(0.4122214708, 0.5363325363, 0.0514459929,
                 0.2119034982, 0.6806995451, 0.1073969566,
                 0.0883024619, 0.2817188376, 0.6299787005), 3, byrow = TRUE)
  m2 <- matrix(c(0.2104542553, 0.7936177850, -0.0040720468,
                 1.9779984951, -2.4285922050, 0.4505937099,
                 0.0259040371, 0.7827717662, -0.8086757660), 3, byrow = TRUE)
  lab <- m2 %*% (m1 %*% linear_rgb(hex))^(1 / 3)
  to_hex <- function(lab) {
    rgb <- pmin(pmax(solve(m1, solve(m2, lab)^3), 0), 1)
    rgb <- ifelse(rgb <= 0.0031308, 12.92 * rgb, 1.055 * rgb^(1 / 2.4) - 0.055)
    sprintf("#%02X%02X%02X", round(255 * rgb[1]), round(255 * rgb[2]), round(255 * rgb[3]))
  }
  # lighter on a dark surface, darker on a light one
  step <- if (contrast_ratio(surface, "#000000") < contrast_ratio(surface, "#ffffff")) 0.01 else -0.01
  for (i in seq_len(100)) {
    lab[1] <- lab[1] + step
    out <- to_hex(lab)
    if (contrast_ratio(out, surface) >= ratio) break
  }
  out
}
##########################################################################################
# CONTRAST RATIO
##########################################################################################
#' @title The contrast of two colors
#' @description The contrast ratio of two colors, as WCAG 2 measures it: from 1:1, for the same
#' color, to 21:1, for black on white.
#' @param a,b The colors, as `"#RRGGBB"`.
#' @return The ratio, a number from 1 to 21.
#' @keywords internal
#' @examples
#' rghcard:::contrast_ratio(a = "#198CE7", b = "#0d1117")   # R on GitHub's dark mode
contrast_ratio <- function(a, b) {
  y <- vapply(c(a, b), function(hex) sum(c(0.2126, 0.7152, 0.0722) * linear_rgb(hex)), 0)
  (max(y) + 0.05) / (min(y) + 0.05)
}
##########################################################################################
# LINEAR RGB
##########################################################################################
#' @title The linear RGB of a color
#' @description The red, green and blue of a color, from 0 to 1, without the gamma of sRGB: in
#' proportion to the light that each gives, which [contrast_ratio()] and [visible_color()] need.
#' @param hex A color, as `"#RRGGBB"`.
#' @return Three numbers from 0 to 1.
#' @keywords internal
#' @examples
#' rghcard:::linear_rgb(hex = "#198CE7")
linear_rgb <- function(hex) {
  rgb <- strtoi(substring(hex, c(2, 4, 6), c(3, 5, 7)), 16L) / 255
  ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
}
##########################################################################################
# CARD DATA
##########################################################################################
#' @title The numbers of the cards
#' @description Picks the numbers that the cards show from the statistics: the repositories of
#' the last collection, the traffic and the runs of the last `days` days up to the last full day
#' collected, the downloads of the last collection, and, from [contribution_data()], the
#' contributions.
#' @param stats Statistics, an `rghcard_stats` object.
#' @param days The days of the traffic and the runs.
#' @return A list: `user`, `latest` (the repositories of the last collection), `views`, `clones`
#'   and `actions` (their rows in the days of the card; the runs with the `minutes` they took),
#'   `has_actions`, `releases`, `traffic` (whether there is any), `totals`, `referrers` and
#'   `pages` (the 14 days of GitHub's traffic at the last collection that read it), `languages`,
#'   `stars`, `profile` (the followers at the last collection), `types` (the contributions by
#'   type), `start`, `end` and `ndays` (the days of the card), `updated` (the day of the
#'   collection), and the elements that [contribution_data()] returns.
#' @keywords internal
#' @examples
#' d <- rghcard:::card_data(stats = get_example_stats(), days = 30)
#' c(d$start, d$end)
#' head(d$views)
card_data <- function(stats, days) {
  # a history of an older version lacks some tables and columns: they are empty
  for (name in names(history_tables)) {
    stats[[name]] <- if (is.null(stats[[name]])) empty_table(name) else set_types(stats[[name]], name)
  }
  repos <- stats$repos
  latest <- repos[repos$date == suppressWarnings(max(repos$date)), , drop = FALSE]
  keep <- function(df) df[df$repo %in% latest$repo, , drop = FALSE]
  views <- keep(stats$views)
  clones <- keep(stats$clones)
  actions <- keep(stats$actions)
  actions$date <- substr(actions$created, 1, 10)
  time <- function(x) as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  actions$minutes <- as.numeric(difftime(time(actions$finished), time(actions$started),
                                         units = "mins"))
  # the 14 days of GitHub at the last collection that read the traffic: the sites and the pages
  # of a collection before it would count some days twice
  last_read <- suppressWarnings(max(stats$traffic$fetched))
  at_last_read <- function(df) keep(df[df$fetched %in% last_read, , drop = FALSE])
  profile <- stats$profile[stats$profile$date == suppressWarnings(max(stats$profile$date)), ,
                           drop = FALSE]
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
  user <- attr(stats, "user")
  c(list(user = if (!length(user) || is.na(user)) "" else user, latest = latest,
         views = in_window(views), clones = in_window(clones), actions = in_window(actions),
         has_actions = nrow(actions) > 0, releases = releases, traffic = traffic,
         totals = at_last_read(stats$traffic), referrers = at_last_read(stats$referrers),
         pages = at_last_read(stats$pages), languages = keep(stats$languages),
         stars = keep(stats$stars), profile = profile, types = stats$contribution_types,
         start = start, end = end, ndays = as.integer(end - start) + 1, updated = updated),
    contribution_data(stats, updated))
}
##########################################################################################
# CONTRIBUTION DATA
##########################################################################################
#' @title The numbers of the contributions card
#' @description The contributions up to the day of the collection, their totals in each of the 12
#' full months before it, their streaks, and the commits.
#' @inheritParams card_data
#' @param updated The day of the collection.
#' @return A list: `contributions`, `months` (a data frame of `date`, the first day of each month,
#'   and `value`), `streaks` (from [streaks()]), `joined` and `commits`.
#' @keywords internal
#' @examples
#' rghcard:::contribution_data(stats = get_example_stats(), updated = as.Date("2026-12-03"))$months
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
##########################################################################################
# STREAKS
##########################################################################################
#' @title The current and the longest streak
#' @description A streak is a run of days in a row with at least one contribution. The current
#' streak is the one that reaches the day of the collection; it still runs when that day has no
#' contribution yet, since the day is not over. Of two equally long streaks, the longest is the
#' more recent.
#' @param contrib The contributions, a data frame of `date` and `count`.
#' @param today The day of the collection.
#' @return A list of two streaks, `current` and `longest`, each a list of its first day `start`,
#'   its last day `end` and its `length` in days: `NA`, `NA` and 0 when there is none.
#' @keywords internal
#' @examples
#' contrib <- data.frame(date = c("2026-11-28", "2026-11-29", "2026-12-01", "2026-12-02"),
#'                       count = c(3, 1, 2, 5))
#' str(rghcard:::streaks(contrib = contrib, today = as.Date("2026-12-03")))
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
##########################################################################################
# TRAFFIC RANGE
##########################################################################################
#' @title The days of traffic that most repositories cover
#' @description GitHub gives the 14 days up to the last day it has counted for each repository,
#' which for some is a day earlier than for the rest: the first day of the first collection then
#' has the traffic of those few only, and the last day of a collection can lack theirs. A day at
#' either end with the traffic of at most half as many repositories as the day next to it is left
#' out, rather than drawn as a quiet day.
#' @param rows The rows of the traffic, a data frame with `repo` and `date`.
#' @return The first and the last day, dates.
#' @keywords internal
#' @examples
#' rows <- data.frame(repo = c("rwf", "snp", "rwf", "snp", "snp"),
#'                    date = c("2026-12-01", "2026-12-01", "2026-12-02", "2026-12-02",
#'                             "2026-12-03"))
#' # 3 December has the traffic of one repository of two, and is left out
#' rghcard:::traffic_range(rows = rows)
traffic_range <- function(rows) {
  days <- sort(unique(rows$date))
  coverage <- vapply(days, function(d) length(unique(rows$repo[rows$date == d])), 0)
  first <- 1
  last <- length(days)
  while (first < last && coverage[first] <= coverage[first + 1] / 2) first <- first + 1
  while (last > first && coverage[last] <= coverage[last - 1] / 2) last <- last - 1
  as.Date(days[c(first, last)])
}
##########################################################################################
# PERIOD TEXT
##########################################################################################
#' @title The days of a card in words
#' @description The words under the key figures and over the charts that cover the days of the
#' card.
#' @param n The number of days.
#' @return `"last day"`, or `"last n days"` with the number.
#' @keywords internal
#' @examples
#' rghcard:::period_text(n = 1)
#' rghcard:::period_text(n = 30)
period_text <- function(n) if (n == 1) "last day" else paste("last", n, "days")
##########################################################################################
# STATISTICS TILES
##########################################################################################
#' @title The key figures of the statistics card
#' @description The repositories and their stars; the page views and clones of the days of the
#' card, or the forks when there is no traffic; the downloads of release files, when there are
#' releases; and the GitHub Actions runs, when there are runs.
#' @param d The numbers of the card, from [card_data()].
#' @return A list of key figures, each a list of its name, its value and what it covers.
#' @keywords internal
#' @examples
#' str(rghcard:::card_tiles(d = rghcard:::card_data(stats = get_example_stats(), days = 30)))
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
##########################################################################################
# CONTRIBUTION TILES
##########################################################################################
#' @title The key figures of the contributions card
#' @description The contributions since the user joined GitHub and in the 12 full months before
#' the collection, the commits, and the current and the longest streak, with their days.
#' @inheritParams card_tiles
#' @return A list of key figures, each a list of its name, its value and what it covers.
#' @keywords internal
#' @examples
#' d <- rghcard:::card_data(stats = get_example_stats(), days = 30)
#' str(rghcard:::contribution_tiles(d = d))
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
##########################################################################################
# ACTIVITY TILES
##########################################################################################
#' @title The key figures of the activity card
#' @description The pull requests, issues, reviews and new repositories since the user joined
#' GitHub, and their followers, with the users they follow. A dash stands for a number that was
#' not collected, such as the types of contributions without a token.
#' @inheritParams card_tiles
#' @return A list of key figures, each a list of its name, its value and what it covers.
#' @keywords internal
#' @examples
#' str(rghcard:::activity_tiles(d = rghcard:::card_data(stats = get_example_stats(), days = 30)))
activity_tiles <- function(d) {
  since <- if (is.na(d$joined)) "all time" else paste("since", fmt_month(d$joined))
  total <- function(type) if (nrow(d$types)) sum(d$types[[type]], na.rm = TRUE) else NA
  following <- if (nrow(d$profile)) d$profile$following[1] else NA
  list(
    list("Pull requests", fmt_compact(total("pull_requests")), since),
    list("Issues", fmt_compact(total("issues")), since),
    list("Reviews", fmt_compact(total("reviews")), since),
    list("New repositories", fmt_compact(total("repositories")), since),
    list("Followers", fmt_compact(if (nrow(d$profile)) d$profile$followers[1] else NA),
         if (is.na(following)) "on GitHub" else paste("following", fmt_compact(following)))
  )
}
##########################################################################################
# VISITORS TILES
##########################################################################################
#' @title The key figures of the visitors card
#' @description The unique visitors and cloners, the page views, the sites that sent visitors, and
#' the repositories that had any, in GitHub's 14 days at the last collection that read the
#' traffic. The visitors and cloners of the repositories are added up: someone who visits two
#' counts twice. A dash stands for traffic that was not collected.
#' @inheritParams card_tiles
#' @return A list of key figures, each a list of its name, its value and what it covers.
#' @keywords internal
#' @examples
#' str(rghcard:::visitors_tiles(d = rghcard:::card_data(stats = get_example_stats(), days = 14)))
visitors_tiles <- function(d) {
  t <- d$totals
  total <- function(x) if (nrow(t)) sum(x, na.rm = TRUE) else NA
  visited <- total(t$views > 0)
  list(
    list("Visitors", fmt_compact(total(t$visitors)), "unique, last 14 days"),
    list("Page views", fmt_compact(total(t$views)), "last 14 days"),
    list("Cloners", fmt_compact(total(t$cloners)), "unique, last 14 days"),
    list("Referring sites", fmt_compact(if (nrow(t)) length(unique(d$referrers$referrer)) else NA),
         "last 14 days"),
    list("Visited", if (is.na(visited)) "\u2013" else paste(visited, "of", nrow(d$latest)),
         "repositories")
  )
}
##########################################################################################
# ACTIONS TILES
##########################################################################################
#' @title The key figures of the GitHub Actions card
#' @description The runs of the days of the card; the share of the finished runs that succeeded,
#' those that ended in success or failure; the failed runs; the time the runs took, from their
#' start to their end; and the workflows that ran, with their repositories. A run still going,
#' canceled or skipped is not finished. A share just under 100% shows as 99%, so that a failure
#' never hides, and one just over 0% as 1%, so that a success never does. Runs collected before
#' rghcard 0.4.0 have no times: the run time then counts the runs that have them, and says how
#' many.
#' @inheritParams card_tiles
#' @return A list of key figures, each a list of its name, its value and what it covers.
#' @keywords internal
#' @examples
#' str(rghcard:::actions_tiles(d = rghcard:::card_data(stats = get_example_stats(), days = 30)))
actions_tiles <- function(d) {
  period <- period_text(d$ndays)
  runs <- d$actions
  failed <- runs$conclusion %in% c("failure", "timed_out", "startup_failure")
  finished <- failed | runs$conclusion %in% "success"
  share <- 100 * sum(runs$conclusion %in% "success") / sum(finished)
  pct <- round(share)
  if (any(finished) && share > 0 && share < 100) pct <- min(max(pct, 1), 99)
  timed <- sum(!is.na(runs$minutes))
  repos <- length(unique(runs$repo))
  list(
    list("Runs", fmt_compact(nrow(runs)), period),
    list("Succeeded", if (any(finished)) paste0(pct, "%") else "\u2013",
         if (any(finished)) paste("of", fmt_compact(sum(finished)), "finished") else "no finished runs"),
    list("Failed", fmt_compact(sum(failed)), period),
    list("Run time", if (timed) fmt_duration(sum(runs$minutes, na.rm = TRUE)) else "\u2013",
         if (timed == nrow(runs)) period else if (!timed) "no timed runs"
         else paste("of", fmt_compact(timed), "timed runs")),
    list("Workflows", fmt_compact(nrow(unique(runs[c("repo", "workflow")]))),
         paste("in", repos, if (repos == 1) "repository" else "repositories"))
  )
}
##########################################################################################
# CODE TILES
##########################################################################################
#' @title The key figures of the code card
#' @description The bytes of code and the repositories that have any, the languages and the one
#' with the most code, the stars with those of the last 12 months, the forks, and the watchers.
#' A dash stands for a number that was not collected, such as the watchers of a history from
#' before rghcard 0.4.0.
#' @inheritParams card_tiles
#' @return A list of key figures, each a list of its name, its value and what it covers.
#' @keywords internal
#' @examples
#' str(rghcard:::code_tiles(d = rghcard:::card_data(stats = get_example_stats(), days = 30)))
code_tiles <- function(d) {
  code <- d$languages[d$languages$bytes > 0, , drop = FALSE]
  repos <- length(unique(code$repo))
  most <- group_top(code$language, code$bytes, n = 1)
  # the stars given in the 12 months before the collection
  recent <- sum(d$stars$count[as.Date(d$stars$date) > d$updated - 365])
  watchers <- d$latest$watchers
  list(
    list("Code", if (nrow(code)) fmt_bytes(sum(code$bytes)) else "\u2013",
         if (repos) paste("in", repos, if (repos == 1) "repository" else "repositories") else "none yet"),
    list("Languages", fmt_compact(if (nrow(code)) length(unique(code$language)) else NA),
         if (nrow(most)) paste("mostly", most$label) else "none yet"),
    list("Stars", fmt_compact(sum(d$latest$stars)),
         if (nrow(d$stars)) paste0("+", fmt_compact(recent), " in 12 months") else "total"),
    list("Forks", fmt_compact(sum(d$latest$forks)), "total"),
    list("Watchers", fmt_compact(if (all(is.na(watchers))) NA else sum(watchers, na.rm = TRUE)), "total")
  )
}
##########################################################################################
# DAILY VALUES
##########################################################################################
#' @title One value per day
#' @description Totals the rows of each day from `start` to `end`, with 0 on the days without rows.
#' @param df Rows with a `date`, as text.
#' @param start,end The first and the last day, dates.
#' @param value The column to total, or `NULL` to count the rows.
#' @return A data frame of `date` and `value`, one row per day.
#' @keywords internal
#' @examples
#' views <- data.frame(date = c("2026-12-01", "2026-12-03", "2026-12-03"), count = c(5, 2, 4))
#' rghcard:::daily(df = views, start = as.Date("2026-12-01"), end = as.Date("2026-12-04"),
#'                 value = "count")
#' rghcard:::daily(df = views, start = as.Date("2026-12-01"), end = as.Date("2026-12-04"))
daily <- function(df, start, end, value = NULL) {
  days <- seq(start, end, by = "day")
  v <- if (is.null(value)) rep(1, nrow(df)) else df[[value]]
  total <- as.numeric(tapply(v, factor(df$date, levels = format(days)), sum))
  total[is.na(total)] <- 0
  data.frame(date = days, value = total)
}
##########################################################################################
# LARGEST GROUPS
##########################################################################################
#' @title The largest totals per group
#' @description Totals `value` per group and keeps the `n` largest, largest first, and of equal ones
#' the first by name. Groups that are `NA`, or whose total is 0 or less, are left out. With
#' `other`, the rest are kept too, as one group, `"Other"`, last: a ring shows the whole.
#' @param group The group of each value, such as its repository or its language.
#' @param value The values.
#' @param n The number of groups to keep.
#' @param other Keep the rest as `"Other"`? One group more than `n` is kept as it is.
#' @return A data frame of `label` and `value`.
#' @keywords internal
#' @examples
#' rghcard:::group_top(group = c("R", "Python", "R", NA, "Shell"), value = c(1, 1, 1, 1, 1), n = 2)
#' rghcard:::group_top(group = c("R", "Python", "R", "Shell", "TeX"), value = c(1, 1, 1, 1, 1),
#'                     n = 2, other = TRUE)
group_top <- function(group, value, n = 5, other = FALSE) {
  if (!length(group)) return(data.frame(label = character(), value = numeric()))
  total <- tapply(value, group, sum)
  total <- total[!is.na(total) & total > 0]
  total <- total[order(-total, names(total))]
  top <- data.frame(label = names(total), value = as.numeric(total))
  if (!other || nrow(top) <= n + 1) return(utils::head(top, if (other) n + 1 else n))
  rbind(top[seq_len(n), ], data.frame(label = "Other", value = sum(top$value[-seq_len(n)])))
}
##########################################################################################
# PANEL DATA
##########################################################################################
#' @title A chart of a card
#' @description Each chart of the cards: its form, columns, bars or a ring, its title and subtitle,
#' its data, the unit of its values, for one and for several, for the tooltips, and how its values
#' read, when they are no plain counts.
#' @param kind The chart, one of the `panels` of the card functions, such as `"views"` or
#'   `"contribution_types"`.
#' @inheritParams card_tiles
#' @return A list: `type` (`"columns"`, `"bars"` or `"ring"`), `title`, `subtitle`, `data` (a data
#'   frame) and `unit`; `by`, what each column is, for columns not per day (`"month"`, or
#'   `"label"` for named ones); `fmt`, a function that writes the values, for those not counted,
#'   such as bytes; and `colors = "types"` for the ring of the types of contributions.
#' @keywords internal
#' @examples
#' d <- rghcard:::card_data(stats = get_example_stats(), days = 30)
#' str(rghcard:::panel_data(kind = "top_starred", d = d))
#' str(rghcard:::panel_data(kind = "weekdays", d = d))
panel_data <- function(kind, d) {
  period <- period_text(d$ndays)
  months <- paste0(fmt_month(d$months$date[1]), " \u2013 ", fmt_month(d$months$date[12]))
  since <- if (is.na(d$joined)) "all time" else paste("since", fmt_month(d$joined))
  failed <- d$actions[d$actions$conclusion %in% c("failure", "timed_out", "startup_failure"), ,
                      drop = FALSE]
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
         languages = list(type = "ring", title = "Languages by repositories",
                          subtitle = "repositories per main language",
                          data = group_top(d$latest$language, rep(1, nrow(d$latest)), other = TRUE),
                          unit = c("repository", "repositories")),
         contributions = list(type = "columns", by = "month", title = "Contributions",
                              subtitle = paste("per month,", months),
                              data = d$months, unit = c("contribution", "contributions")),
         commit_languages = list(type = "ring", title = "Languages by commits",
                                 subtitle = "commits per repository language",
                                 data = group_top(d$commits$language, d$commits$commits, other = TRUE),
                                 unit = c("commit", "commits")),
         contribution_types = list(type = "ring", title = "Contributions by type", subtitle = since,
                                   data = type_data(d$types), colors = "types",
                                   unit = c("contribution", "contributions")),
         weekdays = list(type = "columns", by = "label", title = "Contributions by weekday",
                         subtitle = paste("per weekday,", months), data = weekday_data(d),
                         unit = c("contribution", "contributions")),
         top_committed = list(type = "bars", title = "Most committed repositories",
                              subtitle = paste("commits,", since),
                              data = group_top(repo_label(d$commits, d$user), d$commits$commits),
                              unit = c("commit", "commits")),
         visitors = list(type = "columns", title = "Visitors",
                         subtitle = paste("unique per day,", period),
                         data = daily(d$views, d$start, d$end, "uniques"),
                         unit = c("visitor", "visitors")),
         referrers = list(type = "bars", title = "Referring sites",
                          subtitle = "page views, last 14 days",
                          data = group_top(d$referrers$referrer, d$referrers$count),
                          unit = c("page view", "page views")),
         top_pages = list(type = "bars", title = "Most viewed pages",
                          subtitle = "page views, last 14 days",
                          data = group_top(page_label(d$pages$path, d$user), d$pages$count),
                          unit = c("page view", "page views")),
         top_workflows = list(type = "bars", title = "Busiest workflows",
                              subtitle = paste("runs,", period),
                              data = group_top(d$actions$workflow, rep(1, nrow(d$actions))),
                              unit = c("run", "runs")),
         run_time = list(type = "bars", title = "Run time by repository",
                         subtitle = paste("start to end of the runs,", period),
                         data = group_top(d$actions$repo, ifelse(is.na(d$actions$minutes), 0,
                                                                 d$actions$minutes)),
                         unit = c("of runs", "of runs"), fmt = fmt_duration),
         top_failed = list(type = "bars", title = "Most failed workflows",
                           subtitle = paste("failed runs,", period),
                           data = group_top(failed$workflow, rep(1, nrow(failed))),
                           unit = c("failed run", "failed runs")),
         code_languages = list(type = "ring", title = "Languages by code size",
                               subtitle = "bytes of code per language",
                               data = group_top(d$languages$language, d$languages$bytes, other = TRUE),
                               unit = c("of code", "of code"), fmt = fmt_bytes),
         stars_history = list(type = "columns", by = "month", title = "Stars",
                              subtitle = "total at the end of each month", data = star_months(d),
                              unit = c("star", "stars")),
         largest = list(type = "bars", title = "Largest repositories", subtitle = "bytes of code",
                        data = group_top(d$languages$repo, d$languages$bytes),
                        unit = c("of code", "of code"), fmt = fmt_bytes),
         top_forked = list(type = "bars", title = "Most forked repositories", subtitle = "forks",
                           data = group_top(d$latest$repo, d$latest$forks),
                           unit = c("fork", "forks")),
         top_watched = list(type = "bars", title = "Most watched repositories", subtitle = "watchers",
                            data = group_top(d$latest$repo, ifelse(is.na(d$latest$watchers), 0,
                                                                   d$latest$watchers)),
                            unit = c("watcher", "watchers")))
}
##########################################################################################
# CONTRIBUTIONS BY TYPE
##########################################################################################
#' @title The contributions of each type
#' @description Adds up the contributions of each type over the years, in the fixed order of their
#' colors, from [type_colors()]; the types without any are left out.
#' @param types The contributions by type: the `contribution_types` table of the history.
#' @return A data frame of `label` and `value`.
#' @keywords internal
#' @examples
#' rghcard:::type_data(types = get_example_stats()$contribution_types)
type_data <- function(types) {
  columns <- c(Commits = "commits", "Pull requests" = "pull_requests", Issues = "issues",
               Reviews = "reviews", "New repos" = "repositories", Private = "private")
  value <- vapply(columns, function(column) sum(types[[column]], na.rm = TRUE), 0)
  data <- data.frame(label = names(columns), value = unname(value))
  data[data$value > 0, , drop = FALSE]
}
##########################################################################################
# CONTRIBUTIONS BY WEEKDAY
##########################################################################################
#' @title The contributions of each day of the week
#' @description Adds up the contributions of each day of the week, Monday first, in the 12 full
#' months of the contributions card. The days are those of GitHub, in UTC.
#' @inheritParams card_tiles
#' @return A data frame of `label`, the day as Mon to Sun, and `value`.
#' @keywords internal
#' @examples
#' rghcard:::weekday_data(d = rghcard:::card_data(stats = get_example_stats(), days = 30))
weekday_data <- function(d) {
  first <- d$months$date[1]
  after <- seq(d$months$date[12], by = "1 month", length.out = 2)[2]
  days <- d$contributions[as.Date(d$contributions$date) >= first &
                            as.Date(d$contributions$date) < after, , drop = FALSE]
  # %u numbers the days from Monday, whatever the language of the machine
  weekday <- as.integer(format(as.Date(days$date), "%u"))
  data.frame(label = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"),
             value = vapply(1:7, function(i) sum(days$count[weekday == i]), 0))
}
##########################################################################################
# STARS PER MONTH
##########################################################################################
#' @title The stars at the end of each month
#' @description Counts the stars given up to the end of each of the 12 full months of the
#' contributions card, from the stars of each day.
#' @inheritParams card_tiles
#' @return A data frame of `date`, the first day of each month, and `value`.
#' @keywords internal
#' @examples
#' rghcard:::star_months(d = rghcard:::card_data(stats = get_example_stats(), days = 30))
star_months <- function(d) {
  days <- as.Date(d$stars$date)
  ends <- seq(d$months$date[1], by = "1 month", length.out = 13)[-1]
  given <- vapply(ends, function(e) sum(d$stars$count[days < e]), 0)
  data.frame(date = d$months$date, value = given)
}
##########################################################################################
# REPOSITORY LABEL
##########################################################################################
#' @title The names of repositories, with their owner when it is not the user
#' @description A repository of the user is named alone, such as `rwf`; one of someone else with
#' its owner, such as `r-lib/gh`.
#' @param commits Rows with an `owner` and a `repo`, such as the `commits` table of the history.
#' @param user The user name.
#' @return A character vector.
#' @keywords internal
#' @examples
#' commits <- data.frame(owner = c("ann", "r-lib"), repo = c("pkg", "gh"))
#' rghcard:::repo_label(commits = commits, user = "ann")
repo_label <- function(commits, user) {
  ifelse(tolower(commits$owner) == tolower(user), commits$repo,
         paste0(commits$owner, "/", commits$repo))
}
##########################################################################################
# PAGE LABEL
##########################################################################################
#' @title The names of pages
#' @description A page of a repository by its path on GitHub without the user name, such as
#' `rwf/issues` for `/ann/rwf/issues`.
#' @param path The paths, as GitHub gives them.
#' @param user The user name.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::page_label(path = c("/ann/rwf", "/ann/rwf/blob/main/README.md"), user = "ann")
page_label <- function(path, user) {
  prefix <- paste0("/", tolower(user), "/")
  ifelse(startsWith(tolower(path), prefix), substring(path, nchar(prefix) + 1), sub("^/", "", path))
}
##########################################################################################
# TOOLTIP TEXT
##########################################################################################
#' @title The text of a tooltip
#' @description The label, and the value with its unit, such as "3 Dec 2026: 45 page views", or,
#' for values that are no plain counts, the value as `fmt` writes it, such as "rwf: 1.2 MB of
#' code".
#' @param label The day, month or name of a column or bar.
#' @param value Its value.
#' @param unit The unit, for one and for several, such as `c("page view", "page views")`.
#' @param fmt A function that writes the value, such as [fmt_bytes()], or `NULL` for a count.
#' @return A character string.
#' @keywords internal
#' @examples
#' rghcard:::tip_text(label = "3 Dec 2026", value = 45, unit = c("page view", "page views"))
#' rghcard:::tip_text(label = "rwf", value = 1, unit = c("star", "stars"))
#' rghcard:::tip_text(label = "rwf", value = 1258291, unit = c("of code", "of code"),
#'                    fmt = rghcard:::fmt_bytes)
tip_text <- function(label, value, unit, fmt = NULL) {
  if (!is.null(fmt)) return(paste0(label, ": ", fmt(value), " ", unit[2]))
  paste0(label, ": ", formatC(value, format = "d", big.mark = ","), " ",
         if (value == 1) unit[1] else unit[2])
}
##########################################################################################
# CARD SPEC
##########################################################################################
#' @title What each card shows
#' @description The heading of each card, its charts when `panels` does not choose them, its key
#' figures, the days its numbers cover, and the note under its charts.
#' @param kind The card: `"stats"`, `"contributions"`, `"activity"`, `"visitors"`, `"actions"` or
#'   `"code"`.
#' @inheritParams card_tiles
#' @return A list: `heading`, `panels`, `tiles` (from the tiles function of the card, such as
#'   [card_tiles()]), `range` (the days, as text) and `note` (`NULL` for none).
#' @keywords internal
#' @examples
#' spec <- rghcard:::card_spec(kind = "activity",
#'                             d = rghcard:::card_data(stats = get_example_stats(), days = 30))
#' spec[c("heading", "panels", "range", "note")]
card_spec <- function(kind, d) {
  since_joined <- if (is.na(d$joined)) "" else fmt_range(d$joined, d$updated)
  days <- fmt_range(d$start, d$end)
  graph <- "Contributions as the contribution graph of the GitHub profile counts them."
  switch(kind,
         stats = list(heading = "GitHub statistics",
                      panels = if (d$traffic) c("views", "clones", "top_viewed") else c("actions", "top_starred", "languages"),
                      tiles = card_tiles(d), range = days,
                      note = if (d$traffic) "Clones include automated ones: GitHub Actions runs, package builders, app deployments."),
         contributions = list(heading = "GitHub contributions",
                              panels = c("contributions", "commit_languages", "languages"),
                              tiles = contribution_tiles(d), range = since_joined, note = graph),
         activity = list(heading = "GitHub activity",
                         panels = c("contribution_types", "weekdays", "top_committed"),
                         tiles = activity_tiles(d), range = since_joined, note = graph),
         visitors = list(heading = "GitHub visitors", panels = c("visitors", "referrers", "top_pages"),
                         tiles = visitors_tiles(d), range = days,
                         note = "GitHub counts visitors per repository: a visitor of two counts twice."),
         actions = list(heading = "GitHub Actions", panels = c("actions", "top_workflows", "run_time"),
                        tiles = actions_tiles(d), range = days,
                        note = "Run time: from the start of each run to its end, not the minutes GitHub bills."),
         code = list(heading = "GitHub code", panels = c("code_languages", "stars_history", "largest"),
                     tiles = code_tiles(d), range = paste(fmt_day(d$updated), format(d$updated, "%Y")),
                     note = "Code as GitHub's language bars count it: without documentation, vendored or generated files."))
}
##########################################################################################
# CARD SVG
##########################################################################################
#' @title A card as SVG code
#' @description Draws the card of `kind`: the title and the days its numbers cover, a row of key
#' figures, up to three charts, and a note under them, as [card_spec()] says.
#' @inheritParams draw_card
#' @return The SVG code, a character string.
#' @keywords internal
#' @examples
#' svg <- rghcard:::card_svg(kind = "contributions", stats = get_example_stats(), theme = "dark",
#'                           days = 30, panels = NULL, title = NULL, width = 900)
#' cat(substr(svg, 1, 400))
#' view_card(card = svg, where = "plots")
card_svg <- function(kind, stats, theme, days, panels, title, width) {
  col <- card_colors(theme)
  d <- card_data(stats, days)
  spec <- card_spec(kind, d)
  if (is.null(panels)) panels <- spec$panels
  user <- attr(stats, "user")
  if (!length(user) || is.na(user)) user <- "GitHub"
  heading <- spec$heading
  range <- spec$range
  note <- spec$note
  W <- 900
  H <- 490
  pad <- 24
  tiles <- spec$tiles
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
    room <- tile_w - (tx - x) - 2   # up to the next hairline
    svg <- c(svg, text_el(tx, 92, fit_text(tiles[[i]][[1]], 12, room), 12, col$muted),
             text_el(tx, 124, fit_text(tiles[[i]][[2]], 26, room), 26, col$text, 600),
             text_el(tx, 143, fit_text(tiles[[i]][[3]], 11, room), 11, col$muted))
  }
  # the charts
  gap <- 32
  panel_w <- (W - 2 * pad - gap * (length(panels) - 1)) / length(panels)
  for (i in seq_along(panels)) {
    x <- pad + (i - 1) * (panel_w + gap)
    p <- panel_data(panels[i], d)
    svg <- c(svg, text_el(x, 190, p$title, 13, col$text, 600),
             text_el(x, 207, p$subtitle, 11, col$muted),
             switch(p$type,
                    columns = columns_svg(p$data, x, panel_w, col, p$unit,
                                          if (is.null(p$by)) "day" else p$by),
                    bars = bars_svg(p$data, x, panel_w, col, p$unit, p$fmt),
                    ring = ring_svg(p$data, x, panel_w, col, p$unit,
                                    if (identical(p$colors, "types")) type_colors(p$data$label, col),
                                    p$fmt)))
  }
  if (!is.null(note)) svg <- c(svg, text_el(pad, H - 18, note, 11, col$muted))
  svg <- c(svg, text_el(W - pad, H - 18, paste("rghcard \u00b7 updated", fmt_day(d$updated),
                                               format(d$updated, "%Y")), 11, col$muted,
                        anchor = "end"),
           "</svg>")
  paste(svg, collapse = "\n")
}
##########################################################################################
# TEXT ELEMENT
##########################################################################################
#' @title A text of SVG code
#' @description A `<text>` element at `x` and `y`, with its text escaped by [esc()].
#' @param x,y Where the text is anchored, in pixels.
#' @param label The text.
#' @param size The font size, in pixels.
#' @param fill The color.
#' @param weight The font weight: 400, or 600 for bold.
#' @param anchor `"start"`, `"middle"` or `"end"`: the part of the text that is at `x`.
#' @return A `<text>` element, as a character string.
#' @keywords internal
#' @examples
#' rghcard:::text_el(x = 24, y = 46, label = "R & Python", size = 20, fill = "#e6edf3",
#'                   weight = 600)
text_el <- function(x, y, label, size, fill, weight = 400, anchor = "start") {
  sprintf('<text x="%.1f" y="%.1f" font-size="%s" font-weight="%d" fill="%s" text-anchor="%s">%s</text>',
          x, y, size, weight, fill, anchor, esc(label))
}
##########################################################################################
# COLUMNS
##########################################################################################
#' @title Columns per day or month as SVG code
#' @description Draws a column chart: a hairline grid at whole numbers, columns with rounded tops
#' and square feet, 2 pixels apart, the busiest day or month labeled, and the first and the last
#' under the axis;
#' or, for named columns such as the days of the week, each name under its column.
#' Each column has its day or month and its value as a tooltip, where the SVG itself is shown, not
#' a PNG of it.
#' @param data A data frame of `date` and `value`, or of `label` and `value` for named columns.
#' @param x,w Where the chart starts, and its width, in pixels.
#' @param col The colors of the card, from [card_colors()].
#' @param unit The unit of the values, for one and for several, for the tooltips.
#' @param by `"day"`, `"month"` or `"label"`: what each column is.
#' @return SVG code, a character string.
#' @keywords internal
#' @examples
#' data <- data.frame(date = as.Date("2026-12-01") + 0:6, value = c(3, 0, 5, 2, 8, 1, 4))
#' svg <- rghcard:::columns_svg(data = data, x = 24, w = 260,
#'                              col = rghcard:::card_colors(theme = "light"),
#'                              unit = c("page view", "page views"))
#' cat(substr(svg, 1, 300))
#' # the chart in the Plots pane, in the part of a card that it takes
#' chart <- paste0('<svg xmlns="http://www.w3.org/2000/svg" width="308" height="240" ',
#'                 'viewBox="0 210 308 240" font-family="sans-serif">', svg, "</svg>")
#' view_card(card = chart, where = "plots")
#' days <- data.frame(label = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"),
#'                    value = c(52, 61, 58, 49, 40, 12, 9))
#' svg <- rghcard:::columns_svg(data = days, x = 24, w = 260,
#'                              col = rghcard:::card_colors(theme = "light"),
#'                              unit = c("contribution", "contributions"), by = "label")
#' chart <- paste0('<svg xmlns="http://www.w3.org/2000/svg" width="308" height="240" ',
#'                 'viewBox="0 210 308 240" font-family="sans-serif">', svg, "</svg>")
#' view_card(card = chart, where = "plots")
columns_svg <- function(data, x, w, col, unit, by = "day") {
  top_y <- 232
  base_y <- 420
  v <- data$value
  axis_label <- switch(by, month = fmt_month, day = fmt_day, label = identity)
  tip_label <- switch(by, month = fmt_month, day = function(d) paste(fmt_day(d), format(d, "%Y")),
                      label = identity)
  at <- if (by == "label") data$label else data$date
  if (!length(v) || max(v) <= 0) {
    return(text_el(x + w / 2, 330, switch(by, month = "Nothing in these months",
                                          day = "Nothing on these days", label = "Nothing yet"),
                   12, col$muted, anchor = "middle"))
  }
  # the values are counts, so whole numbers only: up to 2, pretty() would step by a half, and the
  # labels, written as whole numbers, would read 0, 1, 1, 1, 2
  ticks <- pretty(c(0, max(v)), n = 3)
  if (any(ticks != round(ticks))) ticks <- seq(0, ceiling(max(v)))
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
  bar_w <- max(1, min(24, slot - 2))   # thin bars with a 2 px gap between neighbors
  for (i in which(v > 0)) {
    out <- c(out, column_path(x0 + (i - 1) * slot + (slot - bar_w) / 2, y_of(v[i]), bar_w,
                              base_y - y_of(v[i]), col$series,
                              tip_text(tip_label(at[i]), v[i], unit)))
  }
  peak <- which.max(v)
  cx <- min(max(x0 + (peak - 0.5) * slot, x0 + 12), x1 - 12)
  out <- c(out, text_el(cx, y_of(v[peak]) - 6, fmt_compact(v[peak]), 11, col$text, anchor = "middle"))
  out <- if (by == "label") {
    c(out, text_el(x0 + (seq_len(n) - 0.5) * slot, base_y + 16, axis_label(at), 10, col$muted,
                   anchor = "middle"))
  } else {
    c(out, text_el(x0, base_y + 16, axis_label(at[1]), 10, col$muted),
      text_el(x1, base_y + 16, axis_label(at[n]), 10, col$muted, anchor = "end"))
  }
  paste(out, collapse = "\n")
}
##########################################################################################
# BARS
##########################################################################################
#' @title Ranked bars as SVG code
#' @description Draws a bar chart, the largest bar first: the name over each bar, cut short when it
#' is too long, and the value at its tip.
#' @param data A data frame of `label` and `value`, the largest first.
#' @inheritParams columns_svg
#' @param fmt A function that writes the values, such as [fmt_bytes()], or `NULL` for counts.
#' @return SVG code, a character string.
#' @keywords internal
#' @examples
#' data <- data.frame(label = c("rwf", "snp", "rghcard"), value = c(120, 45, 9))
#' svg <- rghcard:::bars_svg(data = data, x = 24, w = 260,
#'                           col = rghcard:::card_colors(theme = "light"),
#'                           unit = c("star", "stars"))
#' cat(substr(svg, 1, 300))
#' # the chart in the Plots pane, in the part of a card that it takes
#' chart <- paste0('<svg xmlns="http://www.w3.org/2000/svg" width="308" height="240" ',
#'                 'viewBox="0 210 308 240" font-family="sans-serif">', svg, "</svg>")
#' view_card(card = chart, where = "plots")
bars_svg <- function(data, x, w, col, unit, fmt = NULL) {
  if (!nrow(data)) return(text_el(x + w / 2, 330, "No data yet", 12, col$muted, anchor = "middle"))
  values <- if (is.null(fmt)) fmt_compact(data$value) else fmt(data$value)
  max_len <- w - max(text_width(values, 11)) - 8
  out <- character()
  for (i in seq_len(nrow(data))) {
    y <- 226 + (i - 1) * 40
    len <- max(2, data$value[i] / max(data$value) * max_len)
    out <- c(out, text_el(x, y + 12, fit_text(data$label[i], 12, w), 12, col$text),
             bar_path(x, y + 19, len, 10, col$series, tip_text(data$label[i], data$value[i], unit, fmt)),
             text_el(x + len + 6, y + 28, values[i], 11, col$muted))
  }
  paste(out, collapse = "\n")
}
##########################################################################################
# COLUMN PATH
##########################################################################################
#' @title A column as an SVG path
#' @description A column with a rounded top of 4 pixels, or less in a thin or short column, and a
#' square foot, with its tooltip.
#' @param x,y The top left corner, in pixels.
#' @param w,h The width and the height, in pixels.
#' @param fill The color.
#' @param tip The text of the tooltip.
#' @return A `<path>` element, as a character string.
#' @keywords internal
#' @examples
#' rghcard:::column_path(x = 40, y = 300, w = 12, h = 120, fill = "#338ced",
#'                       tip = "3 Dec 2026: 45 page views")
column_path <- function(x, y, w, h, fill, tip) {
  r <- min(4, w / 2, h)
  sprintf('<path d="M%.2f,%.2f V%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f H%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f V%.2f Z" fill="%s"><title>%s</title></path>',
          x, y + h, y + r, r, r, x + r, y, x + w - r, r, r, x + w, y + r, y + h, fill, esc(tip))
}
##########################################################################################
# BAR PATH
##########################################################################################
#' @title A bar as an SVG path
#' @description A bar with a rounded end of 4 pixels, or less in a thin or short bar, and a square
#' start, with its tooltip.
#' @param x,y The top left corner, in pixels.
#' @param len,h The length and the height, in pixels.
#' @param fill The color.
#' @param tip The text of the tooltip.
#' @return A `<path>` element, as a character string.
#' @keywords internal
#' @examples
#' rghcard:::bar_path(x = 24, y = 245, len = 180, h = 10, fill = "#338ced", tip = "rwf: 120 stars")
bar_path <- function(x, y, len, h, fill, tip) {
  r <- min(4, h / 2, len)
  sprintf('<path d="M%.2f,%.2f H%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f V%.2f A%.2f,%.2f 0 0 1 %.2f,%.2f H%.2f Z" fill="%s"><title>%s</title></path>',
          x, y, x + len - r, r, r, x + len, y + r, y + h - r, r, r, x + len - r, y + h, x, fill,
          esc(tip))
}
##########################################################################################
# RING
##########################################################################################
#' @title A ring of shares as SVG code
#' @description Draws a ring split into the share of each part, in the order of `data`, clockwise
#' from the top and 2 pixels apart, each in the color of its language, from [language_colors()],
#' or in the colors given, with the total in the middle; and beside it a legend of the color,
#' the name and the share of each part, in the same order. The ring is 54 pixels in radius, or a
#' little smaller and thinner when the names of the legend need the room. Each part has its name,
#' value and share as a tooltip, where the SVG itself is shown, not a PNG of it.
#' @param data A data frame of `label` and `value`: for languages, the largest first and `"Other"`
#'   last.
#' @inheritParams columns_svg
#' @param fill The color of each part, or `NULL` for the colors of the languages.
#' @param fmt A function that writes the values, such as [fmt_bytes()], or `NULL` for counts.
#' @return SVG code, a character string.
#' @keywords internal
#' @examples
#' data <- data.frame(label = c("R", "Python", "TeX", "Other"), value = c(1781, 267, 155, 276))
#' svg <- rghcard:::ring_svg(data = data, x = 24, w = 260,
#'                           col = rghcard:::card_colors(theme = "light"),
#'                           unit = c("commit", "commits"))
#' cat(substr(svg, 1, 300))
#' # the chart in the Plots pane, in the part of a card that it takes
#' chart <- paste0('<svg xmlns="http://www.w3.org/2000/svg" width="308" height="240" ',
#'                 'viewBox="0 210 308 240" font-family="sans-serif">', svg, "</svg>")
#' view_card(card = chart, where = "plots")
ring_svg <- function(data, x, w, col, unit, fill = NULL, fmt = NULL) {
  if (!nrow(data)) return(text_el(x + w / 2, 330, "No data yet", 12, col$muted, anchor = "middle"))
  total <- sum(data$value)
  share <- data$value / total
  # shares as GitHub gives them in the language bar of a repository, without a trailing .0
  pct <- ifelse(share < 0.0005, "<0.1%", paste0(sub("\\.0$", "", sprintf("%.1f", 100 * share)), "%"))
  pct_w <- max(text_width(pct, 11))
  # the legend as wide as its names need, up to 150 pixels, beside a ring of 54 pixels; a ring a
  # little smaller, down to 44, and thinner, down to 13 pixels, makes room for longer names and
  # keeps the hole of 37 pixels for the total and its unit. In a wide chart, the shares stay near
  # the names
  need <- min(16 + max(text_width(data$label, 12)) + 4 + pct_w + 1, 150)
  r_out <- max(44, min(54, (w - 12 - need) / 2))
  r_in <- min(37, r_out - 13)
  legend_w <- min(w - 2 * r_out - 12, 150)
  cx <- x + legend_w + 12 + r_out
  cy <- 318
  if (is.null(fill)) fill <- language_colors(data$label, col)
  tips <- paste0(vapply(seq_len(nrow(data)), function(i) {
    tip_text(data$label[i], data$value[i], unit, fmt)
  }, ""), " (", pct, ")")
  out <- if (nrow(data) == 1) {
    sprintf(paste0('<circle cx="%.2f" cy="%.2f" r="%.2f" fill="none" stroke="%s" stroke-width="%.2f">',
                   '<title>%s</title></circle>'), cx, cy, (r_out + r_in) / 2, fill, r_out - r_in, esc(tips))
  } else {
    ends <- cumsum(share) * 2 * pi
    vapply(seq_len(nrow(data)), function(i) {
      ring_path(cx, cy, r_out, r_in, c(0, ends)[i], ends[i], fill[i], tips[i])
    }, "")
  }
  # the total in the middle, smaller when it is long, as a size in bytes
  middle <- if (is.null(fmt)) fmt_compact(total) else fmt(total)
  out <- c(out, text_el(cx, cy + 1, middle, if (nchar(middle) > 5) 15 else 18, col$text, 600, "middle"),
           text_el(cx, cy + 15, if (total == 1) unit[1] else unit[2], 10, col$muted,
                   anchor = "middle"))
  # the legend, in the order of the ring, its rows 22 pixels apart around the middle of the ring
  for (i in seq_len(nrow(data))) {
    y <- cy + 4 + (i - (nrow(data) + 1) / 2) * 22
    out <- c(out,
             sprintf('<rect x="%.1f" y="%.1f" width="10" height="10" rx="2" fill="%s"/>', x, y - 9, fill[i]),
             text_el(x + 16, y, fit_text(data$label[i], 12, legend_w - 16 - pct_w - 4), 12, col$text),
             text_el(x + legend_w, y, pct[i], 11, col$muted, anchor = "end"))
  }
  paste(out[nzchar(out)], collapse = "\n")
}
##########################################################################################
# RING PATH
##########################################################################################
#' @title A part of a ring as an SVG path
#' @description The part of a ring between two angles, clockwise from the top, with its tooltip. It
#' stops 1 pixel short of each end, so that two parts side by side are 2 pixels apart, as far at
#' the inner edge as at the outer. A part too small for its gaps draws nothing.
#' @param cx,cy The center of the ring, in pixels.
#' @param r_out,r_in The outer and the inner radius, in pixels.
#' @param from,to Where the part starts and ends: angles in radians, clockwise from the top.
#' @param fill The color.
#' @param tip The text of the tooltip.
#' @return A `<path>` element, as a character string, or `""`.
#' @keywords internal
#' @examples
#' rghcard:::ring_path(cx = 200, cy = 318, r_out = 54, r_in = 37, from = 0, to = pi / 2,
#'                     fill = "#198CE7", tip = "R: 1,781 commits (25%)")
ring_path <- function(cx, cy, r_out, r_in, from, to, fill, tip) {
  # 1 pixel at radius r is an angle of asin(1 / r): more at the inner edge than at the outer
  a0 <- from + asin(1 / c(r_out, r_in))
  a1 <- to - asin(1 / c(r_out, r_in))
  if (any(a1 <= a0)) return("")
  x <- function(r, a) cx + r * sin(a)
  y <- function(r, a) cy - r * cos(a)
  sprintf(paste0('<path d="M%.2f,%.2f A%.2f,%.2f 0 %d 1 %.2f,%.2f L%.2f,%.2f A%.2f,%.2f 0 %d 0 %.2f,%.2f Z" ',
                 'fill="%s"><title>%s</title></path>'),
          x(r_out, a0[1]), y(r_out, a0[1]), r_out, r_out, as.integer(a1[1] - a0[1] > pi),
          x(r_out, a1[1]), y(r_out, a1[1]), x(r_in, a1[2]), y(r_in, a1[2]), r_in, r_in,
          as.integer(a1[2] - a0[2] > pi), x(r_in, a0[2]), y(r_in, a0[2]), fill, esc(tip))
}
