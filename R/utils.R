##########################################################################################
# GITHUB API
##########################################################################################
#' @title Call the GitHub API
#' @description Every call of the package to the GitHub API goes through this function, so that
#' the tests can replace it with answers of their own.
#' @param endpoint The endpoint, such as `"/user"` or `"POST /graphql"`. Its placeholders take
#'   the values of the same names in `...`.
#' @param ... The values of the placeholders and the parameters of the request, passed to
#'   [gh::gh()].
#' @param token GitHub token, or `NULL` for the one that gh finds.
#' @return The answer of GitHub, as [gh::gh()] returns it. An answer with an error stops with the
#'   error of gh.
#' @keywords internal
#' @examples
#' \dontrun{
#' rghcard:::gh_api(endpoint = "/users/{user}", user = "octocat")$public_repos
#' }
gh_api <- function(endpoint, ..., token = NULL) {
  gh::gh(endpoint, ..., .token = token)
}
##########################################################################################
# TOKEN GIVEN
##########################################################################################
#' @title Whether there is a token to send
#' @description Whether gh has a token to send to GitHub: `token` itself, or the one that gh finds
#' in the `GITHUB_PAT` or `GITHUB_TOKEN` environment variable or in the git credential store.
#' @param token GitHub token, or `NULL` for the one that gh finds.
#' @return `TRUE` or `FALSE`.
#' @keywords internal
#' @examples
#' rghcard:::token_given(token = "a token")
#' rghcard:::token_given(token = "")
token_given <- function(token) {
  if (is.null(token)) token <- tryCatch(gh::gh_token(), error = function(e) "")
  isTRUE(nzchar(token))
}
##########################################################################################
# GET ONE PAGE
##########################################################################################
#' @title One page of an answer of the GitHub API
#' @description Calls [gh_api()] and returns `NULL` instead of an error, for the requests that may
#' fail without stopping the collection: a repository whose traffic the token cannot read, or a
#' file that does not exist.
#' @inheritParams gh_api
#' @return The answer of GitHub, or `NULL` when GitHub answers with an error.
#' @keywords internal
#' @examples
#' \dontrun{
#' rghcard:::gh_get(endpoint = "/repos/{owner}/{repo}/traffic/views", owner = "octocat",
#'                  repo = "Hello-World")
#' }
gh_get <- function(endpoint, ..., token = NULL) {
  tryCatch(gh_api(endpoint, ..., token = token), error = function(e) NULL)
}
##########################################################################################
# GET EVERY PAGE
##########################################################################################
#' @title Every page of a list from the GitHub API
#' @description Calls [gh_api()] for every page of a list, 100 items a page, and returns `NULL`
#' instead of an error.
#' @inheritParams gh_api
#' @return The items of every page, or `NULL` when GitHub answers with an error.
#' @keywords internal
#' @examples
#' \dontrun{
#' releases <- rghcard:::gh_all(endpoint = "/repos/{owner}/{repo}/releases", owner = "r-lib",
#'                              repo = "gh")
#' length(releases)
#' }
gh_all <- function(endpoint, ..., token = NULL) {
  tryCatch(gh_api(endpoint, ..., per_page = 100, .limit = Inf, .progress = FALSE, token = token),
           error = function(e) NULL)
}
##########################################################################################
# FIELDS OF API RECORDS
##########################################################################################
#' @title One field from a list of API records
#' @description GitHub answers with a list of records, each a list of fields. `chr()`, `num()` and
#' `lgl()` take one field from each record, as text, as numbers or as `TRUE` and `FALSE`. A field
#' that a record lacks, or that is `null`, is `NA` in `chr()` and `num()`, and `FALSE` in `lgl()`.
#' @param x A list of records, each a list of fields.
#' @param name The name of the field.
#' @return A vector with one element per record.
#' @keywords internal
#' @examples
#' repos <- list(list(name = "rwf", stargazers_count = 12, fork = FALSE),
#'               list(name = "snp", stargazers_count = 3))
#' rghcard:::chr(x = repos, name = "name")
#' rghcard:::num(x = repos, name = "stargazers_count")
#' rghcard:::lgl(x = repos, name = "fork")
chr <- function(x, name) {
  vapply(x, function(i) if (is.null(i[[name]])) NA_character_ else as.character(i[[name]]), "",
         USE.NAMES = FALSE)
}
#' @rdname chr
num <- function(x, name) {
  vapply(x, function(i) if (is.null(i[[name]])) NA_real_ else as.numeric(i[[name]]), 0,
         USE.NAMES = FALSE)
}
#' @rdname chr
lgl <- function(x, name) vapply(x, function(i) isTRUE(i[[name]]), TRUE, USE.NAMES = FALSE)
#' @title A single value of an API answer
#' @description A number of an answer of GitHub, such as the followers of a user, or `NA` when the
#' answer lacks it.
#' @param x A value of an answer, or `NULL`.
#' @return A number, or `NA`.
#' @keywords internal
#' @examples
#' rghcard:::or_na(x = 12)
#' rghcard:::or_na(x = NULL)
or_na <- function(x) if (length(x) == 1 && !is.null(x)) as.numeric(x) else NA_real_
##########################################################################################
# HISTORY TABLES
##########################################################################################
#' @title The tables of the history
#' @description The tables that [collect_stats()] keeps, each in a CSV file: their columns, in
#' order, with their types.
#' @noRd
history_tables <- list(
  repos = c(date = "character", repo = "character", private = "logical", fork = "logical",
            archived = "logical", stars = "numeric", forks = "numeric", watchers = "numeric",
            open_issues = "numeric", size_mb = "numeric", language = "character",
            last_push = "character"),
  views = c(repo = "character", date = "character", count = "numeric", uniques = "numeric"),
  clones = c(repo = "character", date = "character", count = "numeric", uniques = "numeric"),
  traffic = c(fetched = "character", repo = "character", views = "numeric", visitors = "numeric",
              clones = "numeric", cloners = "numeric"),
  referrers = c(fetched = "character", repo = "character", referrer = "character",
                count = "numeric", uniques = "numeric"),
  pages = c(fetched = "character", repo = "character", path = "character", title = "character",
            count = "numeric", uniques = "numeric"),
  releases = c(fetched = "character", repo = "character", release = "character",
               file = "character", downloads = "numeric"),
  actions = c(id = "character", repo = "character", workflow = "character", event = "character",
              conclusion = "character", created = "character", started = "character",
              finished = "character"),
  languages = c(repo = "character", language = "character", bytes = "numeric"),
  stars = c(repo = "character", date = "character", count = "numeric"),
  profile = c(date = "character", followers = "numeric", following = "numeric"),
  contributions = c(date = "character", count = "numeric"),
  commits = c(year = "character", owner = "character", repo = "character", private = "logical",
              language = "character", commits = "numeric"),
  contribution_types = c(year = "character", commits = "numeric", issues = "numeric",
                         pull_requests = "numeric", reviews = "numeric",
                         repositories = "numeric", private = "numeric")
)
#' @title The columns that identify a row of each table of the history
#' @description A new row with the key of an older row replaces it, in [merge_history()].
#' @noRd
history_keys <- list(repos = c("date", "repo"), views = c("repo", "date"),
                     clones = c("repo", "date"), traffic = c("fetched", "repo"),
                     referrers = c("fetched", "repo", "referrer"),
                     pages = c("fetched", "repo", "path"),
                     releases = c("fetched", "repo", "release", "file"), actions = "id",
                     languages = c("repo", "language"), stars = c("repo", "date"),
                     profile = "date", contributions = "date",
                     commits = c("year", "owner", "repo"), contribution_types = "year")
#' @title The tables that each collection reads whole
#' @description [collect_stats()] replaces these tables, instead of adding to them.
#' @noRd
whole_tables <- c("languages", "stars", "contributions", "commits", "contribution_types")
##########################################################################################
# EMPTY TABLE
##########################################################################################
#' @title An empty table of the history
#' @description A table of the history with its columns and their types, and no rows.
#' @param name The name of a table of the history, such as `"repos"` or `"views"`.
#' @return A data frame without rows.
#' @keywords internal
#' @examples
#' str(rghcard:::empty_table(name = "views"))
empty_table <- function(name) {
  types <- history_tables[[name]]
  as.data.frame(lapply(types, function(type) vector(type, 0)), stringsAsFactors = FALSE)
}
##########################################################################################
# SET TYPES
##########################################################################################
#' @title The columns of a table of the history, in order and with their types
#' @description Puts the columns of a table of the history in their order and gives them their
#' types. A column that `df` lacks is added as `NA`, and a column that the table does not have is
#' dropped.
#' @param df A data frame.
#' @inheritParams empty_table
#' @return The data frame, with the columns of the table and without row names.
#' @keywords internal
#' @examples
#' rghcard:::set_types(df = data.frame(date = "2026-12-01", repo = "rwf", count = "45"),
#'                     name = "views")
set_types <- function(df, name) {
  types <- history_tables[[name]]
  for (col in names(types)) {
    value <- if (col %in% names(df)) df[[col]] else rep(NA, nrow(df))
    df[[col]] <- switch(types[[col]], character = as.character(value),
                        numeric = as.numeric(value), logical = as.logical(value))
  }
  df <- df[names(types)]
  rownames(df) <- NULL
  df
}
##########################################################################################
# MERGE HISTORY
##########################################################################################
#' @title Add new rows to a table of the history
#' @description Adds the rows of `new` to those of `old` and sorts them by the key of the table. A
#' row with the key of an older one replaces it: the traffic of the current day is still counting
#' when it is read, and the next collection brings the full day.
#' @param old,new The rows the history has, and the rows of a new collection.
#' @inheritParams empty_table
#' @return The table, a data frame.
#' @keywords internal
#' @examples
#' old <- data.frame(repo = "rwf", date = c("2026-12-01", "2026-12-02"), count = c(45, 10),
#'                   uniques = c(9, 3))
#' new <- data.frame(repo = "rwf", date = c("2026-12-02", "2026-12-03"), count = c(38, 7),
#'                   uniques = c(8, 2))
#' rghcard:::merge_history(old = old, new = new, name = "views")
merge_history <- function(old, new, name) {
  key <- history_keys[[name]]
  all <- rbind(set_types(old, name), set_types(new, name))
  all <- all[!duplicated(all[key], fromLast = TRUE), , drop = FALSE]
  all <- all[do.call(order, unname(as.list(all[key]))), , drop = FALSE]
  rownames(all) <- NULL
  all
}
##########################################################################################
# READ TABLE
##########################################################################################
#' @title Read a table of the history
#' @description Reads a table of the history from its CSV file in `dir`, with the columns and the
#' types of the table. The stars of a history from before rghcard 0.5.0, a row for each star, are
#' counted per day, as [count_stars_per_day()] does.
#' @param dir The folder of the history.
#' @inheritParams empty_table
#' @return A data frame, without rows when the file does not exist.
#' @keywords internal
#' @examples
#' dir <- system.file("extdata", "example", package = "rghcard")
#' head(rghcard:::read_table(dir = dir, name = "views"))
read_table <- function(dir, name) {
  path <- file.path(dir, paste0(name, ".csv"))
  if (!file.exists(path)) return(empty_table(name))
  df <- utils::read.csv(path, colClasses = "character", check.names = FALSE)
  if (name == "stars" && "starred" %in% names(df)) df <- count_stars_per_day(df)
  set_types(df, name)
}
##########################################################################################
# STARS OF AN OLDER HISTORY
##########################################################################################
#' @title Count the stars of an older history per day
#' @description Before rghcard 0.5.0, the table `stars` of the history had a row for each star,
#' with its time in `starred`, as GitHub gave them then. This counts them per repository and day,
#' as the table has them since: GitHub now gives the time of each star only to the owners of a
#' repository, and not to every token of theirs, but the stars of each day to anyone.
#' @param df The table as rghcard 0.4.0 wrote it: a data frame of `repo` and `starred`.
#' @return A data frame of `repo`, `date` and `count`, one row per repository and day with stars.
#' @keywords internal
#' @examples
#' old <- data.frame(repo = c("rwf", "snp", "snp"),
#'                   starred = c("2025-01-10T02:38:04Z", "2020-01-02T11:25:23Z",
#'                               "2020-01-02T19:40:00Z"))
#' rghcard:::count_stars_per_day(df = old)
count_stars_per_day <- function(df) {
  if (!nrow(df)) return(empty_table("stars"))
  counted <- stats::aggregate(list(count = rep(1, nrow(df))),
                              list(repo = df$repo, date = substr(df$starred, 1, 10)), sum)
  counted[order(counted$repo, counted$date), , drop = FALSE]
}
##########################################################################################
# WRITE TABLE
##########################################################################################
#' @title Write a table of the history
#' @description Writes a table of the history to its CSV file in `dir`, in UTF-8 and without row
#' names.
#' @param df The table, a data frame.
#' @param dir The folder of the history.
#' @inheritParams empty_table
#' @return `NULL`, invisibly: it is called for the file it writes.
#' @keywords internal
#' @examples
#' \dontrun{
#' # the table saved as rghcard-data/views.csv
#' dir.create("rghcard-data", showWarnings = FALSE)
#' rghcard:::write_table(df = rghcard:::empty_table(name = "views"), dir = "rghcard-data",
#'                       name = "views")
#' readLines(file.path("rghcard-data", "views.csv"))
#' }
write_table <- function(df, dir, name) {
  utils::write.csv(df, file.path(dir, paste0(name, ".csv")), row.names = FALSE,
                   fileEncoding = "UTF-8")
}
##########################################################################################
# BIND ROWS
##########################################################################################
#' @title Bind data frames by rows, leaving out the NULLs
#' @description Binds the data frames of a list by rows. The `NULL`s of the list, such as a
#' repository without releases, are left out.
#' @param x A list of data frames and `NULL`s.
#' @return The data frames bound by rows, or `NULL` when there are none.
#' @keywords internal
#' @examples
#' rghcard:::bind(x = list(data.frame(repo = "rwf"), NULL, data.frame(repo = "snp")))
#' rghcard:::bind(x = list(NULL))
bind <- function(x) {
  x <- Filter(Negate(is.null), x)
  if (length(x)) do.call(rbind, unname(x)) else NULL
}
##########################################################################################
# COMPACT NUMBERS
##########################################################################################
#' @title Numbers in a compact form
#' @description Numbers as the key figures of the cards show them: in full under 1,000, such as 7
#' and 999, and from there with one decimal and K, M or B, such as 1.3K, 12.9K and 4.2M, without
#' the decimal from 100 on, such as 456K. A number that would round to 1000K is 1M. `NA` is a
#' dash.
#' @param x Numbers.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::fmt_compact(x = c(7, 999, 1284, 12900, 456000, 999960, 4.2e6, NA))
fmt_compact <- function(x) {
  vapply(x, function(v) {
    if (is.na(v)) return("\u2013")
    if (abs(v) < 1000) return(formatC(round(v), format = "d", big.mark = ","))
    units <- c(K = 1e3, M = 1e6, B = 1e9)
    unit <- if (abs(v) < 1e6) "K" else if (abs(v) < 1e9) "M" else "B"
    digits <- if (abs(v / units[[unit]]) < 100) 1 else 0
    if (unit != "B" && round(abs(v / units[[unit]]), digits) >= 1000) {   # 999,960 is 1M, not 1000K
      unit <- if (unit == "K") "M" else "B"
      digits <- 1
    }
    paste0(sub("\\.0$", "", formatC(v / units[[unit]], format = "f", digits = digits)), unit)
  }, "", USE.NAMES = FALSE)
}
##########################################################################################
# BYTES
##########################################################################################
#' @title Sizes in bytes as text
#' @description Sizes with the unit that keeps them short, in steps of 1,024: 512 B, 3.4 KB, 12.9 MB
#' and 456 MB, with one decimal under 100. `NA` is a dash.
#' @param x Sizes in bytes.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::fmt_bytes(x = c(512, 3500, 13.5e6, 4.6e8, NA))
fmt_bytes <- function(x) {
  vapply(x, function(v) {
    if (is.na(v)) return("\u2013")
    units <- c("B", "KB", "MB", "GB", "TB")
    i <- max(1, min(length(units), floor(log(max(abs(v), 1), 1024)) + 1))
    value <- v / 1024^(i - 1)
    if (round(value, if (value < 100) 1 else 0) >= 1024 && i < length(units)) {   # 1,023.96 KB is 1 MB
      i <- i + 1
      value <- v / 1024^(i - 1)
    }
    digits <- if (i == 1 || value >= 100) 0 else 1
    paste(sub("\\.0$", "", formatC(value, format = "f", digits = digits)), units[i])
  }, "", USE.NAMES = FALSE)
}
##########################################################################################
# DURATION
##########################################################################################
#' @title A length of time as text
#' @description Minutes under an hour, such as 45 min, and hours from there, such as 1.5 h and
#' 312 h, with one decimal under 100 hours. `NA` is a dash.
#' @param minutes Lengths of time, in minutes.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::fmt_duration(minutes = c(0.4, 45, 90, 18720, NA))
fmt_duration <- function(minutes) {
  vapply(minutes, function(m) {
    if (is.na(m)) return("\u2013")
    if (round(m) < 60) return(paste(round(m), "min"))
    hours <- m / 60
    if (round(hours, 1) < 100) return(paste(sub("\\.0$", "", sprintf("%.1f", hours)), "h"))
    paste(fmt_compact(hours), "h")
  }, "", USE.NAMES = FALSE)
}
##########################################################################################
# AXIS NUMBERS
##########################################################################################
#' @title The numbers of an axis
#' @description The numbers of the ticks of an axis: in full under 10,000, such as 0, 2,500 and
#' 5,000, and compact from there, such as 0, 10K and 20K.
#' @param x The numbers of the ticks.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::fmt_axis(x = c(0, 2500, 5000))
#' rghcard:::fmt_axis(x = c(0, 10000, 20000))
fmt_axis <- function(x) {
  if (max(abs(x)) < 10000) formatC(x, format = "d", big.mark = ",") else fmt_compact(x)
}
##########################################################################################
# DAY AS TEXT
##########################################################################################
#' @title A day as text
#' @description The day and the month, such as 3 Dec, in English whatever the locale.
#' @param d Dates.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::fmt_day(d = as.Date(c("2026-12-03", "2026-01-15")))
fmt_day <- function(d) paste(as.integer(format(d, "%d")), month.abb[as.integer(format(d, "%m"))])
##########################################################################################
# MONTH AS TEXT
##########################################################################################
#' @title A month as text
#' @description The month and the year, such as Dec 2026, in English whatever the locale.
#' @param d Dates.
#' @return A character vector.
#' @keywords internal
#' @examples
#' rghcard:::fmt_month(d = as.Date("2026-12-03"))
fmt_month <- function(d) paste(month.abb[as.integer(format(d, "%m"))], format(d, "%Y"))
##########################################################################################
# RANGE OF DAYS AS TEXT
##########################################################################################
#' @title A range of days as text
#' @description The first and the last day of a range, with a dash between them, such as 7 Apr to
#' 17 May 2025. The first day has its own year only when it differs from that of the last, and a
#' range of one day is that day.
#' @param from,to The first and the last day, dates.
#' @return A character string.
#' @keywords internal
#' @examples
#' rghcard:::fmt_range(from = as.Date("2025-04-07"), to = as.Date("2025-05-17"))
#' rghcard:::fmt_range(from = as.Date("2025-12-20"), to = as.Date("2026-01-05"))
#' rghcard:::fmt_range(from = as.Date("2026-12-03"), to = as.Date("2026-12-03"))
fmt_range <- function(from, to) {
  if (from == to) return(paste(fmt_day(to), format(to, "%Y")))
  if (format(from, "%Y") == format(to, "%Y")) {
    return(paste0(fmt_day(from), " \u2013 ", fmt_day(to), " ", format(to, "%Y")))
  }
  paste0(fmt_day(from), " ", format(from, "%Y"), " \u2013 ", fmt_day(to), " ", format(to, "%Y"))
}
##########################################################################################
# ESCAPE TEXT FOR SVG
##########################################################################################
#' @title Text for SVG code
#' @description Escapes the characters that SVG code reserves, `&`, `<`, `>` and `"`, so that a
#' text, such as the name of a repository, shows as it is.
#' @param x Text.
#' @return The text, escaped.
#' @keywords internal
#' @examples
#' rghcard:::esc(x = 'R & Python <"tips">')
esc <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}
##########################################################################################
# TEXT WIDTH
##########################################################################################
#' @title The width of a text
#' @description A generous estimate of the width of a text, 0.6 of the font size per character, so
#' that the text fits its space even in a wide fallback font.
#' @param x Text.
#' @param size The font size, in pixels.
#' @return The width in pixels, one per element of `x`.
#' @keywords internal
#' @examples
#' rghcard:::text_width(x = c("rwf", "golemworldbank"), size = 12)
text_width <- function(x, size) nchar(x) * size * 0.6
##########################################################################################
# FIT TEXT TO A WIDTH
##########################################################################################
#' @title A text cut to a width
#' @description Cuts a text short, with an ellipsis, where [text_width()] says that it would be
#' wider than `width`.
#' @inheritParams text_width
#' @param width The width that the text must fit, in pixels.
#' @return The texts that fit as they are, and the others cut short.
#' @keywords internal
#' @examples
#' rghcard:::fit_text(x = c("rwf", "a-repository-with-a-long-name"), size = 12, width = 120)
fit_text <- function(x, size, width) {
  vapply(x, function(s) {
    if (text_width(s, size) <= width) return(s)
    paste0(substr(s, 1, max(1, floor(width / (size * 0.6)) - 1)), "\u2026")
  }, "", USE.NAMES = FALSE)
}
