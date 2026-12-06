##########################################################################################
# COLLECT STATISTICS
##########################################################################################
#' @title Collect GitHub statistics
#' @description Reads the statistics of the repositories a GitHub user owns and adds them to the history in
#' `dir`, one CSV file per table, so that it grows beyond the 14 days of traffic GitHub keeps.
#' Run it at least once a week, by hand or with the workflow of [use_rghcard_action()].
#' @details Page views and clones (the traffic) are read only with a token of the user, since GitHub
#' shows the traffic of a repository only to those who can push to it. Without one, or for
#' another user, `collect_stats()` collects the public statistics: repositories, stars, forks,
#' languages, release downloads, GitHub Actions runs and contributions. The contributions come
#' from GitHub's GraphQL API, which answers any token but none without one, and as the token sees
#' them: a fine-grained token of the user that reads only the traffic leaves the private
#' contributions out, which a profile can show as bare numbers. `contributions_token` reads them
#' with another token; the rghcard action reads them with the token of its workflow, which sees
#' the profile as others see it.
#'
#' The history has 14 tables, one CSV file each: the repositories, their traffic, releases, GitHub
#' Actions runs, languages and stars, the followers of the user, and their contributions and
#' commits. [rghcard_stats] describes them column by column. The names of those who star, visit
#' or clone are never collected: GitHub does not give them for the traffic, and the history is
#' usually public.
#' @param user GitHub user name. By default the owner of the token or, in a GitHub Actions
#'   workflow, the owner of the repository it runs in.
#' @param dir Folder of the history, created if needed. `NULL` keeps nothing on disk.
#' @param token GitHub token. By default the one that gh finds: the `GITHUB_PAT` or
#'   `GITHUB_TOKEN` environment variable, or the git credential store. A token that GitHub
#'   refuses, because it expired or was revoked, stops `collect_stats()` with a message on how to
#'   replace it.
#' @param include_private Include private repositories, and the commits in them? `FALSE` by
#'   default: the cards and the history are usually public, and would show their names and
#'   numbers.
#' @param include_forks Include forks, and the commits in them? `FALSE` by default.
#' @param actions_days Read the GitHub Actions runs of the last `actions_days` days.
#' @param contributions_token GitHub token for the contributions, the commits and their types, by
#'   default `token`. A token of someone else than the user, such as the `GITHUB_TOKEN` of a GitHub
#'   Actions workflow, reads them as the profile shows them to others: the private contributions
#'   as bare numbers, when the profile shows them. Private repositories, with
#'   `include_private`, need a token of the user that can read them.
#' @return The whole history, invisibly: an [rghcard_stats] object, a list of data frames, the
#'   same as [read_stats()] returns.
#' @seealso [plot_contributions_card()], [plot_stats_card()], [plot_activity_card()],
#'   [plot_visitors_card()], [plot_actions_card()] and [plot_code_card()] draw the cards, and
#'   [read_stats()] reads the history again.
#' @export
#' @examples
#' # the six cards, drawn from the example statistics and shown in the Plots pane
#' stats <- get_example_stats()
#' view_card(card = plot_contributions_card(stats = stats, file = NULL), where = "plots")
#' view_card(card = plot_stats_card(stats = stats, file = NULL), where = "plots")
#' view_card(card = plot_activity_card(stats = stats, file = NULL), where = "plots")
#' view_card(card = plot_visitors_card(stats = stats, file = NULL), where = "plots")
#' view_card(card = plot_actions_card(stats = stats, file = NULL), where = "plots")
#' view_card(card = plot_code_card(stats = stats, file = NULL), where = "plots")
#'
#' \dontrun{
#' # your own statistics, saved in the folder rghcard-data, and the six cards saved as files
#' stats <- collect_stats()
#' plot_contributions_card(stats = stats, file = "rghcard-contributions.svg")
#' plot_stats_card(stats = stats, file = "rghcard-stats.svg")
#' plot_activity_card(stats = stats, file = "rghcard-activity.svg")
#' plot_visitors_card(stats = stats, file = "rghcard-visitors.svg")
#' plot_actions_card(stats = stats, file = "rghcard-actions.svg")
#' plot_code_card(stats = stats, file = "rghcard-code.svg")
#' view_card(card = "rghcard-stats.svg")
#' }
collect_stats <- function(user = NULL, dir = "rghcard-data", token = NULL,
                          include_private = FALSE, include_forks = FALSE, actions_days = 14,
                          contributions_token = token) {
  # GitHub answers 401 both to a token it refuses (expired, revoked), which would fail every
  # request after this one, and to no token at all, with which the public statistics are
  # collected. The GITHUB_TOKEN of a workflow cannot read /user either, and gets a 403. The
  # handler marks a refused token with FALSE and stops outside tryCatch(): an error raised in a
  # handler would be caught by the `error` handler after it, which tryCatch() wraps around it
  me <- tryCatch(gh_api("/user", token = token)$login,
                 http_error_401 = function(e) if (token_given(token)) FALSE,
                 error = function(e) NULL)
  if (isFALSE(me)) stop(refused_token, call. = FALSE)
  if (is.null(user)) {
    user <- if (!is.null(me)) me else Sys.getenv("GITHUB_REPOSITORY_OWNER")
    if (!nzchar(user)) {
      stop("Give `user`, or a GitHub token of the user in the GITHUB_PAT environment variable.",
           call. = FALSE)
    }
  }
  own <- !is.null(me) && tolower(me) == tolower(user)

  repos <- if (own) {
    gh_api("/user/repos", affiliation = "owner", per_page = 100, .limit = Inf,
           .progress = FALSE, token = token)
  } else {
    gh_api("/users/{user}/repos", user = user, type = "owner", per_page = 100, .limit = Inf,
           .progress = FALSE, token = token)
  }
  repos <- repos[(include_private | !lgl(repos, "private")) & (include_forks | !lgl(repos, "fork"))]
  repo_names <- chr(repos, "name")

  today <- as.Date(Sys.time(), tz = "UTC")   # GitHub counts days in UTC
  since <- today - actions_days
  rows <- list()
  message("Reading ", length(repo_names), if (length(repo_names) == 1) " repository" else " repositories",
          " of ", user,
          if (own) "" else " (public statistics: the traffic needs a token of the user)")
  traffic_read <- 0
  # the languages and the stars are read whole, so a repository that GitHub did not answer for
  # would be missing from them: then the tables of the collection before are kept
  languages_read <- TRUE
  stars_read <- TRUE
  watchers <- stats::setNames(rep(NA_real_, length(repo_names)), repo_names)
  for (repo in repo_names) {
    if (own) {
      views <- gh_get("/repos/{owner}/{repo}/traffic/views", owner = user, repo = repo, token = token)
      if (!is.null(views)) {
        traffic_read <- traffic_read + 1
        clones <- gh_get("/repos/{owner}/{repo}/traffic/clones", owner = user, repo = repo,
                         token = token)
        rows$views[[repo]] <- traffic_days(views$views, repo)
        rows$clones[[repo]] <- traffic_days(clones$clones, repo)
        # GitHub's own totals of its 14 days: a visitor of several days counts once
        rows$traffic[[repo]] <- data.frame(fetched = format(today), repo = repo,
                                           views = or_na(views$count), visitors = or_na(views$uniques),
                                           clones = or_na(clones$count), cloners = or_na(clones$uniques))
        referrers <- gh_get("/repos/{owner}/{repo}/traffic/popular/referrers", owner = user,
                            repo = repo, token = token)
        if (length(referrers)) {
          rows$referrers[[repo]] <- data.frame(fetched = format(today), repo = repo,
                                               referrer = chr(referrers, "referrer"),
                                               count = num(referrers, "count"),
                                               uniques = num(referrers, "uniques"))
        }
        pages <- gh_get("/repos/{owner}/{repo}/traffic/popular/paths", owner = user, repo = repo,
                        token = token)
        if (length(pages)) {
          rows$pages[[repo]] <- data.frame(fetched = format(today), repo = repo,
                                           path = chr(pages, "path"), title = chr(pages, "title"),
                                           count = num(pages, "count"), uniques = num(pages, "uniques"))
        }
      }
    }
    # the watchers, which the list of repositories gives as the stars
    watchers[[repo]] <- or_na(gh_get("/repos/{owner}/{repo}", owner = user, repo = repo,
                                     token = token)$subscribers_count)
    languages <- gh_get("/repos/{owner}/{repo}/languages", owner = user, repo = repo, token = token)
    if (is.null(languages)) {
      languages_read <- FALSE
    } else if (length(languages)) {
      rows$languages[[repo]] <- data.frame(repo = repo, language = names(languages),
                                           bytes = vapply(languages, as.numeric, 0, USE.NAMES = FALSE))
    }
    if (isTRUE(repos[[match(repo, repo_names)]]$stargazers_count > 0)) {
      # the stars of each day, from GitHub's weekly history of them, which it gives to anyone: the
      # time of each star it gives only to the owners, and not to every token of theirs
      weeks <- gh_all("/repos/{owner}/{repo}/stargazers/history", owner = user, repo = repo,
                      token = token)
      if (is.null(weeks)) {
        stars_read <- FALSE
      } else {
        rows$stars[[repo]] <- split_star_weeks(weeks, repo)
      }
    }
    for (release in gh_all("/repos/{owner}/{repo}/releases", owner = user, repo = repo,
                           token = token)) {
      if (length(release$assets)) {
        rows$releases[[paste(repo, release$tag_name)]] <-
          data.frame(fetched = format(today), repo = repo, release = release$tag_name,
                     file = chr(release$assets, "name"),
                     downloads = num(release$assets, "download_count"))
      }
    }
    page <- 1
    repeat {
      runs <- gh_get("/repos/{owner}/{repo}/actions/runs", owner = user, repo = repo,
                     created = paste0(">=", since), per_page = 100, page = page, token = token)
      if (!length(runs$workflow_runs)) break
      rows$actions[[paste(repo, page)]] <-
        data.frame(id = sprintf("%.0f", num(runs$workflow_runs, "id")), repo = repo,
                   workflow = chr(runs$workflow_runs, "name"),
                   event = chr(runs$workflow_runs, "event"),
                   conclusion = chr(runs$workflow_runs, "conclusion"),
                   created = chr(runs$workflow_runs, "created_at"),
                   started = chr(runs$workflow_runs, "run_started_at"),
                   # a run still going, such as the one of this collection, ends at the next one
                   finished = ifelse(chr(runs$workflow_runs, "status") == "completed",
                                     chr(runs$workflow_runs, "updated_at"), NA_character_))
      if (page * 100 >= runs$total_count) break
      page <- page + 1
    }
  }
  if (own && length(repo_names) && traffic_read == 0) {
    warning("The token could not read the traffic of any repository: a fine-grained token needs ",
            "the permission Administration: Read-only, a classic one the repo scope.",
            call. = FALSE)
  }
  if (!stars_read) {
    warning("GitHub did not give the star history of every repository, so the history keeps the ",
            "stars of the collection before.", call. = FALSE)
  }
  contrib <- collect_contributions(user, contributions_token, include_private, include_forks, today)
  if (is.null(contrib)) {
    message("The contributions were not read: GitHub's GraphQL API needs a token.")
  }
  person <- gh_get("/users/{user}", user = user, token = token)
  # a table read whole and found empty replaces the one before, which a table not read keeps
  whole <- function(name, read) {
    if (!read) return(NULL)
    if (is.null(bind(rows[[name]]))) empty_table(name) else bind(rows[[name]])
  }

  new <- list(
    repos = data.frame(date = rep(format(today), length(repos)), repo = repo_names,
                       private = lgl(repos, "private"), fork = lgl(repos, "fork"),
                       archived = lgl(repos, "archived"), stars = num(repos, "stargazers_count"),
                       forks = num(repos, "forks_count"), watchers = unname(watchers),
                       open_issues = num(repos, "open_issues_count"),
                       size_mb = round(num(repos, "size") / 1024, 1),
                       language = chr(repos, "language"),
                       last_push = substr(chr(repos, "pushed_at"), 1, 10)),
    views = bind(rows$views), clones = bind(rows$clones), traffic = bind(rows$traffic),
    referrers = bind(rows$referrers), pages = bind(rows$pages), releases = bind(rows$releases),
    actions = bind(rows$actions), languages = whole("languages", languages_read),
    stars = whole("stars", stars_read),
    profile = if (!is.null(person)) {
      data.frame(date = format(today), followers = or_na(person$followers),
                 following = or_na(person$following))
    },
    contributions = contrib$contributions, commits = contrib$commits,
    contribution_types = contrib$contribution_types
  )
  stats <- list()
  for (name in names(history_tables)) {
    old <- if (is.null(dir)) empty_table(name) else read_table(dir, name)
    if (!is.null(new[[name]]) && name %in% whole_tables) old <- empty_table(name)
    stats[[name]] <- if (is.null(new[[name]])) old else merge_history(old, new[[name]], name)
  }
  # the day the user joined GitHub, from this collection or else the one before
  joined <- contrib$joined
  if (is.null(joined)) joined <- if (is.null(dir)) as.Date(NA) else read_meta(dir)$joined
  if (!is.null(dir)) {
    dir.create(dir, showWarnings = FALSE, recursive = TRUE)
    for (name in names(stats)) write_table(stats[[name]], dir, name)
    utils::write.csv(data.frame(user = user, updated = format(today),
                                joined = if (is.na(joined)) NA_character_ else format(joined)),
                     file.path(dir, "meta.csv"), row.names = FALSE)
  }
  invisible(new_stats(stats, user, today, joined))
}
##########################################################################################
# REFUSED TOKEN
##########################################################################################
#' @title What to do when GitHub refuses the token
#' @description The message with which [collect_stats()] stops when GitHub answers 401 to a token
#' given to it: the token has expired, or it was revoked or mistyped. It says where to make a new
#' one, of either kind, and where to put it.
#' @noRd
refused_token <- paste(
  "GitHub refused the token (401 Bad credentials): it has expired, or it was revoked or",
  "mistyped. Make a new one of the same kind, a fine-grained one at",
  "https://github.com/settings/personal-access-tokens or a classic one at",
  "https://github.com/settings/tokens, and put it where the old one was: for the rghcard workflow",
  "of your profile, the secret RGHCARD_TOKEN of the profile repository (Settings > Secrets and",
  "variables > Actions); on your computer, the GITHUB_PAT environment variable or the git",
  "credential store, with gitcreds::gitcreds_set()."
)
##########################################################################################
# COLLECT CONTRIBUTIONS
##########################################################################################
#' @title Collect the contributions of a user
#' @description Reads from GitHub's GraphQL API the contributions of `user` on each day since they
#' joined GitHub, their contributions of each type per year, and their commits per repository and
#' year, one year per query. The API answers any token but none without one.
#' @param user GitHub user name.
#' @param token GitHub token, or `NULL` for the one that gh finds.
#' @param include_private,include_forks Keep the commits in private repositories, and in forks?
#' @param today The day of the collection, the last day kept.
#' @return A list with `contributions` (a data frame of `date` and `count`, one row per day),
#'   `commits` (a data frame of `year`, `owner`, `repo`, `private`, `language` and `commits`, one
#'   row per repository and year), `contribution_types` (a data frame of `year` and the
#'   contributions of each type in it: `commits`, `issues`, `pull_requests`, `reviews`,
#'   `repositories` created and `private` ones, which the token sees as bare numbers) and `joined`
#'   (the day the user joined GitHub). `NULL` when the API does not answer a query, as without a
#'   token: a part of the contributions would be wrong.
#' @keywords internal
#' @examples
#' \dontrun{
#' contrib <- rghcard:::collect_contributions(user = "octocat", token = NULL,
#'                                            include_private = FALSE, include_forks = FALSE,
#'                                            today = Sys.Date())
#' tail(contrib$contributions)
#' }
collect_contributions <- function(user, token, include_private, include_forks, today) {
  info <- tryCatch(gh_api("POST /graphql", token = token, variables = list(login = user),
                          query = paste("query($login: String!) { user(login: $login) {",
                                        "createdAt contributionsCollection { contributionYears } } }")),
                   error = function(e) NULL)$data$user
  if (is.null(info)) return(NULL)
  joined <- as.Date(substr(info$createdAt, 1, 10))
  query <- paste(
    "query($login: String!, $from: DateTime!, $to: DateTime!) { user(login: $login) {",
    "contributionsCollection(from: $from, to: $to) {",
    "totalCommitContributions totalIssueContributions totalPullRequestContributions",
    "totalPullRequestReviewContributions totalRepositoryContributions restrictedContributionsCount",
    "contributionCalendar { weeks { contributionDays { date contributionCount } } }",
    "commitContributionsByRepository(maxRepositories: 100) {",
    "repository { name owner { login } isPrivate isFork primaryLanguage { name } }",
    "contributions { totalCount } } } } }")
  now <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  days <- list()
  commits <- list()
  types <- list()
  for (year in unlist(info$contributionsCollection$contributionYears)) {
    to <- min(sprintf("%d-12-31T23:59:59Z", year), now)   # GitHub refuses a time to come
    answer <- tryCatch(gh_api("POST /graphql", token = token, query = query,
                              variables = list(login = user, from = sprintf("%d-01-01T00:00:00Z", year),
                                               to = to)),
                       error = function(e) NULL)
    found <- answer$data$user$contributionsCollection
    if (is.null(found)) return(NULL)   # a part of the contributions would be wrong
    calendar <- unlist(lapply(found$contributionCalendar$weeks, `[[`, "contributionDays"),
                       recursive = FALSE)
    days[[as.character(year)]] <- data.frame(date = chr(calendar, "date"),
                                             count = num(calendar, "contributionCount"))
    types[[as.character(year)]] <- data.frame(
      year = as.character(year), commits = or_na(found$totalCommitContributions),
      issues = or_na(found$totalIssueContributions),
      pull_requests = or_na(found$totalPullRequestContributions),
      reviews = or_na(found$totalPullRequestReviewContributions),
      repositories = or_na(found$totalRepositoryContributions),
      private = or_na(found$restrictedContributionsCount))
    by_repo <- found$commitContributionsByRepository
    repo <- lapply(by_repo, `[[`, "repository")
    keep <- (include_private | !lgl(repo, "isPrivate")) & (include_forks | !lgl(repo, "isFork"))
    if (any(keep)) {
      commits[[as.character(year)]] <- data.frame(
        year = as.character(year), owner = vapply(repo, function(r) r$owner$login, ""),
        repo = chr(repo, "name"), private = lgl(repo, "isPrivate"),
        language = vapply(repo, function(r) {
          if (is.null(r$primaryLanguage$name)) NA_character_ else r$primaryLanguage$name
        }, ""),
        commits = vapply(by_repo, function(r) as.numeric(r$contributions$totalCount), 0)
      )[keep, , drop = FALSE]
    }
  }
  days <- bind(days)
  if (!is.null(days)) {
    days <- days[as.Date(days$date) >= joined & as.Date(days$date) <= today, , drop = FALSE]
  }
  list(contributions = if (is.null(days)) empty_table("contributions") else days,
       commits = if (is.null(bind(commits))) empty_table("commits") else bind(commits),
       contribution_types = if (is.null(bind(types))) empty_table("contribution_types") else bind(types),
       joined = joined)
}
##########################################################################################
# READ STATISTICS
##########################################################################################
#' @title Read the collected statistics
#' @description Reads the history that [collect_stats()] keeps in a folder.
#' @param dir Folder of the history.
#' @return An [rghcard_stats] object: the data frames of the history, in a list.
#' @seealso [rghcard_stats] describes each table, [collect_stats()] collects the statistics, and
#'   [plot_stats_card()] and the other card functions draw them.
#' @export
#' @examples
#' stats <- read_stats(dir = system.file("extdata", "example", package = "rghcard"))
#' stats
#' head(stats$views)
read_stats <- function(dir = "rghcard-data") {
  if (!dir.exists(dir)) {
    stop("There are no statistics in ", dir, ": collect them with collect_stats().", call. = FALSE)
  }
  stats <- lapply(names(history_tables), function(name) read_table(dir, name))
  names(stats) <- names(history_tables)
  meta <- read_meta(dir)
  updated <- meta$updated
  if (is.na(updated) && nrow(stats$repos)) updated <- max(as.Date(stats$repos$date))
  new_stats(stats, meta$user, updated, meta$joined)
}
##########################################################################################
# READ META
##########################################################################################
#' @title Read the facts of the history
#' @description Reads `meta.csv` of the history: the user, the day of the last collection and the
#' day the user joined GitHub.
#' @param dir The folder of the history.
#' @return A list with `user`, `updated` and `joined`, each `NA` where unknown.
#' @keywords internal
#' @examples
#' rghcard:::read_meta(dir = system.file("extdata", "example", package = "rghcard"))
read_meta <- function(dir) {
  file <- file.path(dir, "meta.csv")
  meta <- if (file.exists(file)) utils::read.csv(file, colClasses = "character") else list()
  field <- function(name) if (length(meta[[name]])) meta[[name]][1] else NA_character_
  list(user = field("user"), updated = as.Date(field("updated")), joined = as.Date(field("joined")))
}
##########################################################################################
# EXAMPLE STATISTICS
##########################################################################################
#' @title Example statistics
#' @description Statistics of a made-up user, `example-user`, with 30 days of traffic and
#' contributions since March 2019: to try the cards without a token, from
#' [plot_contributions_card()] and [plot_stats_card()] to [plot_activity_card()],
#' [plot_visitors_card()], [plot_actions_card()] and [plot_code_card()].
#' @return An [rghcard_stats] object, like [read_stats()] returns.
#' @seealso [collect_stats()] collects your own statistics, and [read_stats()] reads them again.
#' @export
#' @examples
#' get_example_stats()
get_example_stats <- function() {
  read_stats(system.file("extdata", "example", package = "rghcard", mustWork = TRUE))
}
##########################################################################################
# THE STATISTICS
##########################################################################################
#' @title The statistics: a list of data frames
#' @name rghcard_stats
#' @description What [collect_stats()], [read_stats()] and [get_example_stats()] return: an
#' `rghcard_stats` object, a list of 14 data frames, one for each table of the history, which the
#' cards draw. Each table is also a CSV file in the folder of the history, such as `views.csv`.
#' Printing the statistics shows a summary; `$` gets a table, such as `stats$views`, and
#' `View(stats$views)` shows it whole in RStudio or Positron.
#' @details
#' # Reading the tables
#'
#' * **Types.** Each column holds text, numbers, or `TRUE` and `FALSE`. Days are text such as
#'   `"2026-12-04"`, and times text such as `"2026-12-04T05:17:03Z"`, both in UTC, as GitHub gives
#'   them; `as.Date()` turns either into a date. Years and the ids of runs are text too.
#' * **Tables that grow, and tables replaced.** Each collection adds its rows to most tables, and a
#'   row with the same identifying columns as an older one replaces it: the traffic of the day of
#'   a collection is still being counted, and the next collection brings the whole day. The
#'   tables `languages`, `stars`, `contributions`, `commits` and `contribution_types` are read
#'   whole, and replaced, at each collection.
#' * **Unique visitors and cloners.** `uniques` in `views`, `referrers` and `pages` is the unique
#'   visitors, and in `clones` the unique cloners; the totals of `traffic` call them `visitors` and
#'   `cloners`.
#' * **Empty tables and missing values.** A table that a collection could not fill, such as
#'   `views` without a token of the user, has no rows but keeps its columns. `NA` marks a value
#'   that GitHub did not give, such as the main language of a repository without code.
#'
#' The statistics also have three attributes, which `attr()` reads, such as
#' `attr(stats, "updated")`: `user`, the GitHub user name; `updated`, the day of the last
#' collection; and `joined`, the day the user joined GitHub, `NA` when unknown.
#'
#' # The tables
#'
#' ## repos
#'
#' The repositories of the user, one row for each repository on each day of collection, identified
#' by `date` and `repo`.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `date` | text | The day of the collection. |
#' | `repo` | text | The name of the repository. |
#' | `private` | logical | Whether the repository is private. |
#' | `fork` | logical | Whether it is a fork. |
#' | `archived` | logical | Whether it is archived. |
#' | `stars` | number | Its stars on that day. |
#' | `forks` | number | Its forks. |
#' | `watchers` | number | The users who watch it; `NA` in rows collected before rghcard 0.4.0. |
#' | `open_issues` | number | Its open issues and pull requests, which GitHub counts together. |
#' | `size_mb` | number | Its size in megabytes, as GitHub counts it. |
#' | `language` | text | Its main language, the one GitHub detects for most of its code. |
#' | `last_push` | text | The day of the last push to it. |
#'
#' ## views
#'
#' The page views of each repository per day, identified by `repo` and `date`. GitHub keeps 14
#' days; the history keeps every day collected.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `repo` | text | The repository. |
#' | `date` | text | The day. |
#' | `count` | number | The page views of the day. |
#' | `uniques` | number | The unique visitors of the day. |
#'
#' ## clones
#'
#' The clones of each repository per day, identified by `repo` and `date`, kept as the page views
#' are.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `repo` | text | The repository. |
#' | `date` | text | The day. |
#' | `count` | number | The clones of the day. |
#' | `uniques` | number | The unique cloners of the day. |
#'
#' ## traffic
#'
#' GitHub's totals of the 14 days it keeps, for each repository on each day of collection,
#' identified by `fetched` and `repo`. Someone who visits on several days counts once in them.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `fetched` | text | The day of the collection. |
#' | `repo` | text | The repository. |
#' | `views` | number | The page views of the 14 days. |
#' | `visitors` | number | Their unique visitors. |
#' | `clones` | number | The clones of the 14 days. |
#' | `cloners` | number | Their unique cloners. |
#'
#' ## referrers
#'
#' The ten sites that sent the most visitors to each repository in GitHub's 14 days, on each day
#' of collection, identified by `fetched`, `repo` and `referrer`.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `fetched` | text | The day of the collection. |
#' | `repo` | text | The repository. |
#' | `referrer` | text | The site, such as `google.com` or `github.com`. |
#' | `count` | number | The page views that it sent in the 14 days. |
#' | `uniques` | number | The unique visitors that it sent. |
#'
#' ## pages
#'
#' The ten most viewed pages of each repository in GitHub's 14 days, on each day of collection,
#' identified by `fetched`, `repo` and `path`.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `fetched` | text | The day of the collection. |
#' | `repo` | text | The repository. |
#' | `path` | text | The path of the page on GitHub, such as `/example-user/tidysurvey/issues`. |
#' | `title` | text | The title of the page. |
#' | `count` | number | Its page views in the 14 days. |
#' | `uniques` | number | Its unique visitors. |
#'
#' ## releases
#'
#' The downloads of each file of each release, on each day of collection, identified by `fetched`,
#' `repo`, `release` and `file`. Releases without files are left out.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `fetched` | text | The day of the collection. |
#' | `repo` | text | The repository. |
#' | `release` | text | The tag of the release, such as `v1.2.0`. |
#' | `file` | text | The name of the file. |
#' | `downloads` | number | Its downloads since the release was published. |
#'
#' ## actions
#'
#' The GitHub Actions runs of the repositories, one row per run, identified by `id`. Each
#' collection reads the runs of the last `actions_days` days of [collect_stats()], and updates the
#' rows of the runs it had.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `id` | text | GitHub's number of the run. |
#' | `repo` | text | The repository. |
#' | `workflow` | text | The name of the workflow, such as `R-CMD-check`. |
#' | `event` | text | What started the run, such as `push`, `pull_request` or `schedule`. |
#' | `conclusion` | text | How the run ended, such as `success`, `failure` or `cancelled`; `NA` while it runs. |
#' | `created` | text | The time the run was created. |
#' | `started` | text | The time it started; `NA` in rows collected before rghcard 0.4.0. |
#' | `finished` | text | The time it ended; `NA` while it runs, and in rows collected before rghcard 0.4.0. |
#'
#' ## languages
#'
#' The code of each repository in each language, as the language bar of a repository counts it,
#' identified by `repo` and `language`. Replaced at each collection.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `repo` | text | The repository. |
#' | `language` | text | The language. |
#' | `bytes` | number | The bytes of code in that language. |
#'
#' ## stars
#'
#' The stars of each repository per day, from GitHub's weekly history of them, which goes back to
#' the day the repository was created: a row for each day with stars, identified by `repo` and
#' `date`. Replaced at each collection. GitHub keeps only the stars still given, and counts these
#' days a few hours behind UTC, so a star given early in a day in UTC can be on the day before.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `repo` | text | The repository. |
#' | `date` | text | The day. |
#' | `count` | number | The stars given that day. |
#'
#' ## profile
#'
#' The followers of the user, one row for each day of collection, identified by `date`.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `date` | text | The day of the collection. |
#' | `followers` | number | The users who follow the user. |
#' | `following` | number | The users they follow. |
#'
#' ## contributions
#'
#' The contributions of the user on each day since they joined GitHub, as the contribution graph
#' of their profile counts them, identified by `date`. Replaced at each collection.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `date` | text | The day. |
#' | `count` | number | The contributions of the day. |
#'
#' ## commits
#'
#' The commits of the user in each repository each year, in repositories of anyone, identified by
#' `year`, `owner` and `repo`. Replaced at each collection. Private repositories and forks are
#' left out unless [collect_stats()] was asked for them, and GitHub gives 100 repositories a year
#' at most.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `year` | text | The year, such as `"2026"`. |
#' | `owner` | text | The owner of the repository: the user, or someone else. |
#' | `repo` | text | The repository. |
#' | `private` | logical | Whether it is private. |
#' | `language` | text | Its main language. |
#' | `commits` | number | The commits of the user in it that year. |
#'
#' ## contribution_types
#'
#' The contributions of the user each year by type, identified by `year`. Replaced at each
#' collection.
#'
#' | Column | Type | What it holds |
#' |---|---|---|
#' | `year` | text | The year. |
#' | `commits` | number | The commits. |
#' | `issues` | number | The issues opened. |
#' | `pull_requests` | number | The pull requests opened. |
#' | `reviews` | number | The reviews of pull requests. |
#' | `repositories` | number | The repositories created. |
#' | `private` | number | The contributions to private repositories, which GitHub gives as bare numbers. |
#' @seealso [collect_stats()] collects the statistics, [read_stats()] reads them again, and
#'   [plot_stats_card()] and the other card functions draw them.
#' @examples
#' stats <- get_example_stats()
#' stats                     # a summary
#' names(stats)              # the 14 tables
#' head(stats$views)         # one of them
#' attr(stats, "updated")    # the day of the last collection
#'
#' # the page views of all the repositories per day, the days as dates
#' views <- aggregate(count ~ date, data = stats$views, FUN = sum)
#' views$date <- as.Date(views$date)
#' head(views)
NULL
##########################################################################################
# PRINT STATISTICS
##########################################################################################
#' @title Print GitHub statistics
#' @description Prints a summary of the statistics: the user and the day of the last collection,
#' the repositories and their stars, the days of the traffic, the contributions, the number of
#' rows of each table, and where their columns are described.
#' @param x Statistics, from [collect_stats()], [read_stats()] or [get_example_stats()].
#' @param ... Not used.
#' @return `x`, invisibly.
#' @seealso [rghcard_stats] describes each table of the statistics.
#' @export
#' @examples
#' print(get_example_stats())
print.rghcard_stats <- function(x, ...) {
  repos <- x$repos[x$repos$date == suppressWarnings(max(x$repos$date)), ]
  cat("GitHub statistics of ", attr(x, "user"), ", collected until ", format(attr(x, "updated")),
      "\n", sep = "")
  cat(nrow(repos), " repositories, ", sum(repos$stars), " stars", sep = "")
  if (nrow(x$views)) {
    cat(", traffic from ", min(x$views$date), " to ", max(x$views$date), sep = "")
  }
  if (nrow(x$contributions)) {
    cat(", ", format(sum(x$contributions$count), big.mark = ","), " contributions since ",
        min(x$contributions$date), sep = "")
  }
  rows <- vapply(x, nrow, 0)
  cat("\nTables:", paste0(names(x), " (", rows, ifelse(rows == 1, " row)", " rows)"), collapse = ", "),
      "\n")
  cat("Each table is a data frame, such as stats$views: ?rghcard_stats describes their columns.\n")
  invisible(x)
}
##########################################################################################
# NEW STATISTICS OBJECT
##########################################################################################
#' @title Make an rghcard_stats object
#' @description Gives the tables of the history the class `rghcard_stats` and the attributes that
#' the cards read.
#' @param stats A list of the tables of the history.
#' @param user The GitHub user name.
#' @param updated The day of the last collection.
#' @param joined The day the user joined GitHub, `NA` when unknown.
#' @return An `rghcard_stats` object.
#' @keywords internal
#' @examples
#' names <- c("repos", "views", "clones", "releases", "actions", "contributions", "commits")
#' tables <- stats::setNames(lapply(names, rghcard:::empty_table), names)
#' rghcard:::new_stats(stats = tables, user = "example-user", updated = as.Date("2026-12-03"))
new_stats <- function(stats, user, updated, joined = as.Date(NA)) {
  structure(stats, class = c("rghcard_stats", "list"), user = user, updated = updated,
            joined = joined)
}
##########################################################################################
# TRAFFIC DAYS
##########################################################################################
#' @title The traffic of a repository per day
#' @description Turns the days of an answer of GitHub's traffic API, of page views or clones, into
#' rows of the history.
#' @param days The days of the answer: a list of records with `timestamp`, `count` and `uniques`.
#' @param repo The name of the repository.
#' @return A data frame of `repo`, `date`, `count` and `uniques`, one row per day, or `NULL` when
#'   there are no days.
#' @keywords internal
#' @examples
#' days <- list(list(timestamp = "2026-12-01T00:00:00Z", count = 45, uniques = 9),
#'              list(timestamp = "2026-12-02T00:00:00Z", count = 10, uniques = 3))
#' rghcard:::traffic_days(days = days, repo = "rwf")
traffic_days <- function(days, repo) {
  if (!length(days)) return(NULL)
  data.frame(repo = repo, date = substr(chr(days, "timestamp"), 1, 10), count = num(days, "count"),
             uniques = num(days, "uniques"))
}
##########################################################################################
# STAR DAYS
##########################################################################################
#' @title Split GitHub's weekly star history of a repository into days
#' @description GitHub's star history of a repository has a record for each week since the
#' repository was created: the time its Sunday begins, in UTC, and the stars of each of its days,
#' from Sunday to Saturday. This turns the days with stars into rows of the history.
#' @param weeks The answer of GitHub: a list of records with `week`, in seconds since 1970, and
#'   `days`, seven numbers.
#' @param repo The name of the repository.
#' @return A data frame of `repo`, `date` and `count`, one row per day with stars, or `NULL` when
#'   there are none.
#' @keywords internal
#' @examples
#' weeks <- list(list(week = 1736035200, total = 1, days = list(0, 0, 0, 0, 1, 0, 0)),
#'               list(week = 1735430400, total = 0, days = list(0, 0, 0, 0, 0, 0, 0)))
#' rghcard:::split_star_weeks(weeks = weeks, repo = "rwf")
split_star_weeks <- function(weeks, repo) {
  days <- bind(lapply(weeks, function(week) {
    count <- as.numeric(unlist(week$days))
    sunday <- as.Date(floor(as.numeric(week$week) / 86400), origin = "1970-01-01")
    data.frame(date = format(sunday + seq_along(count) - 1), count = count)
  }))
  if (is.null(days)) return(NULL)
  days <- days[days$count > 0, , drop = FALSE]
  if (!nrow(days)) return(NULL)
  days <- days[order(days$date), , drop = FALSE]
  data.frame(repo = repo, date = days$date, count = days$count)
}
