# Internal helpers: the GitHub API, fields of API records, the history tables, and number,
# date and text formats.

# every call to the GitHub API goes through gh_api(), so the tests can replace it
gh_api <- function(endpoint, ..., token = NULL) {
  gh::gh(endpoint, ..., .token = token)
}

# is there a token for gh to send: `token`, or one that gh finds (the GITHUB_PAT or GITHUB_TOKEN
# environment variable, the git credential store)?
token_given <- function(token) {
  if (is.null(token)) token <- tryCatch(gh::gh_token(), error = function(e) "")
  isTRUE(nzchar(token))
}

# one page of an answer; NULL when GitHub answers with an error (no access, no such file)
gh_get <- function(endpoint, ..., token = NULL) {
  tryCatch(gh_api(endpoint, ..., token = token), error = function(e) NULL)
}

# every page of a list; NULL on an error
gh_all <- function(endpoint, ..., token = NULL) {
  tryCatch(gh_api(endpoint, ..., per_page = 100, .limit = Inf, .progress = FALSE, token = token),
           error = function(e) NULL)
}

# one field from a list of API records, NA where it is missing
chr <- function(x, name) {
  vapply(x, function(i) if (is.null(i[[name]])) NA_character_ else as.character(i[[name]]), "",
         USE.NAMES = FALSE)
}
num <- function(x, name) {
  vapply(x, function(i) if (is.null(i[[name]])) NA_real_ else as.numeric(i[[name]]), 0,
         USE.NAMES = FALSE)
}
lgl <- function(x, name) vapply(x, function(i) isTRUE(i[[name]]), TRUE, USE.NAMES = FALSE)

# the history tables: their columns with types, and the columns that identify a row
history_tables <- list(
  repos = c(date = "character", repo = "character", private = "logical", fork = "logical",
            archived = "logical", stars = "numeric", forks = "numeric", open_issues = "numeric",
            size_mb = "numeric", language = "character", last_push = "character"),
  views = c(repo = "character", date = "character", count = "numeric", uniques = "numeric"),
  clones = c(repo = "character", date = "character", count = "numeric", uniques = "numeric"),
  releases = c(fetched = "character", repo = "character", release = "character",
               file = "character", downloads = "numeric"),
  actions = c(id = "character", repo = "character", workflow = "character", event = "character",
              conclusion = "character", created = "character"),
  contributions = c(date = "character", count = "numeric"),
  commits = c(year = "character", owner = "character", repo = "character", private = "logical",
              language = "character", commits = "numeric")
)
history_keys <- list(repos = c("date", "repo"), views = c("repo", "date"),
                     clones = c("repo", "date"), releases = c("fetched", "repo", "release", "file"),
                     actions = "id", contributions = "date", commits = c("year", "owner", "repo"))
# the tables that each collection reads whole, so it replaces them instead of adding to them
whole_tables <- c("contributions", "commits")

empty_table <- function(name) {
  types <- history_tables[[name]]
  as.data.frame(lapply(types, function(type) vector(type, 0)), stringsAsFactors = FALSE)
}

# the columns of a table, in order and with their types; missing columns become NA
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

# the rows of `new` added to `old`; a row with the key of an older one replaces it (the traffic
# of the current day is still counting when it is read, and the next run brings the full day)
merge_history <- function(old, new, name) {
  key <- history_keys[[name]]
  all <- rbind(set_types(old, name), set_types(new, name))
  all <- all[!duplicated(all[key], fromLast = TRUE), , drop = FALSE]
  all <- all[do.call(order, unname(as.list(all[key]))), , drop = FALSE]
  rownames(all) <- NULL
  all
}

read_table <- function(dir, name) {
  path <- file.path(dir, paste0(name, ".csv"))
  if (!file.exists(path)) return(empty_table(name))
  set_types(utils::read.csv(path, colClasses = "character", check.names = FALSE), name)
}

write_table <- function(df, dir, name) {
  utils::write.csv(df, file.path(dir, paste0(name, ".csv")), row.names = FALSE,
                   fileEncoding = "UTF-8")
}

bind <- function(x) {
  x <- Filter(Negate(is.null), x)
  if (length(x)) do.call(rbind, unname(x)) else NULL
}

# 7, 1,284, 12.9K, 4.2M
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

# axis ticks: in full under 10,000 (0 / 2,500 / 5,000), compact from there (0 / 10K / 20K)
fmt_axis <- function(x) {
  if (max(abs(x)) < 10000) formatC(x, format = "d", big.mark = ",") else fmt_compact(x)
}

# 3 Dec, in English whatever the locale
fmt_day <- function(d) paste(as.integer(format(d, "%d")), month.abb[as.integer(format(d, "%m"))])

# Dec 2026
fmt_month <- function(d) paste(month.abb[as.integer(format(d, "%m"))], format(d, "%Y"))

fmt_range <- function(from, to) {
  if (from == to) return(paste(fmt_day(to), format(to, "%Y")))
  if (format(from, "%Y") == format(to, "%Y")) {
    return(paste0(fmt_day(from), " \u2013 ", fmt_day(to), " ", format(to, "%Y")))
  }
  paste0(fmt_day(from), " ", format(from, "%Y"), " \u2013 ", fmt_day(to), " ", format(to, "%Y"))
}

esc <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

# a generous estimate of the width of a text, so that wide fallback fonts fit too
text_width <- function(x, size) nchar(x) * size * 0.6

# a text cut short with an ellipsis where it would be wider than `width`
fit_text <- function(x, size, width) {
  vapply(x, function(s) {
    if (text_width(s, size) <= width) return(s)
    paste0(substr(s, 1, max(1, floor(width / (size * 0.6)) - 1)), "\u2026")
  }, "", USE.NAMES = FALSE)
}
