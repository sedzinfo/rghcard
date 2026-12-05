# a week of GitHub's star history: the time its Sunday begins, and the stars of each of its days
star_week <- function(sunday, days) {
  list(week = as.numeric(as.POSIXct(sunday, tz = "UTC")), total = sum(days), days = as.list(days))
}

# answers of a made-up GitHub, for the user ann: a public repository, a private one and a fork
fake_github <- function(own = TRUE) {
  repo <- function(name, private = FALSE, fork = FALSE) {
    list(name = name, private = private, fork = fork, archived = FALSE, stargazers_count = 5,
         forks_count = 1, open_issues_count = 0, size = 2048, language = "R",
         pushed_at = "2026-12-01T10:00:00Z")
  }
  function(endpoint, ..., token = NULL) {
    switch(endpoint,
           "/user" = if (own) list(login = "ann") else stop("403 Resource not accessible"),
           "/user/repos" = ,
           "/users/{user}/repos" = list(repo("pkg"), repo("secret", private = TRUE),
                                        repo("forked", fork = TRUE)),
           "/repos/{owner}/{repo}/traffic/views" =
             list(count = 7, uniques = 3,
                  views = list(list(timestamp = "2026-12-01T00:00:00Z", count = 4, uniques = 2),
                               list(timestamp = "2026-12-02T00:00:00Z", count = 3, uniques = 1))),
           "/repos/{owner}/{repo}/traffic/clones" =
             list(count = 2, uniques = 1,
                  clones = list(list(timestamp = "2026-12-02T00:00:00Z", count = 2, uniques = 1))),
           "/repos/{owner}/{repo}/traffic/popular/referrers" =
             list(list(referrer = "google.com", count = 5, uniques = 2),
                  list(referrer = "github.com", count = 2, uniques = 1)),
           "/repos/{owner}/{repo}/traffic/popular/paths" =
             list(list(path = "/ann/pkg", title = "ann/pkg: a package", count = 6, uniques = 3)),
           "/repos/{owner}/{repo}" = list(name = list(...)$repo, subscribers_count = 2),
           "/repos/{owner}/{repo}/languages" = list(R = 3000, C = 500),
           # the stars of each day, a week to a record and the newest first, back to the week the
           # repository was created: 3 on Friday 20 November 2026, and 2 on Saturday 1 March 2025
           "/repos/{owner}/{repo}/stargazers/history" =
             list(star_week("2026-11-15", c(0, 0, 0, 0, 0, 3, 0)),
                  star_week("2026-11-08", c(0, 0, 0, 0, 0, 0, 0)),
                  star_week("2025-02-23", c(0, 0, 0, 0, 0, 0, 2))),
           "/users/{user}" = list(login = "ann", followers = 12, following = 4),
           "/repos/{owner}/{repo}/releases" =
             list(list(tag_name = "v1", assets = list(list(name = "pkg_1.0.tar.gz",
                                                          download_count = 9)))),
           "/repos/{owner}/{repo}/actions/runs" =
             list(total_count = 2,
                  workflow_runs = list(list(id = 123456789012, name = "R-CMD-check",
                                            event = "push", status = "completed",
                                            conclusion = "success",
                                            created_at = "2026-12-02T08:00:00Z",
                                            run_started_at = "2026-12-02T08:00:05Z",
                                            updated_at = "2026-12-02T08:06:35Z"),
                                       list(id = 123456789013, name = "pkgdown",
                                            event = "push", status = "in_progress",
                                            conclusion = NULL,
                                            created_at = "2026-12-02T09:00:00Z",
                                            run_started_at = "2026-12-02T09:00:02Z",
                                            updated_at = "2026-12-02T09:01:00Z"))),
           "POST /graphql" = fake_graphql(list(...)),
           stop("unexpected endpoint ", endpoint))
  }
}

# the GraphQL answers: ann joined on 2 June 2024, and committed to a public repository and a
# private one in 2024 and 2025, and opened issues and pull requests
fake_graphql <- function(args) {
  if (grepl("contributionYears", args$query)) {
    return(list(data = list(user = list(createdAt = "2024-06-02T10:00:00Z",
                                        contributionsCollection = list(contributionYears = list(2025, 2024))))))
  }
  day <- function(date, count) list(date = date, contributionCount = count)
  days <- if (startsWith(args$variables$from, "2025")) {
    list(day("2025-12-01", 3), day("2025-12-02", 0))
  } else {
    list(day("2024-06-01", 4), day("2024-06-02", 2))   # the day before ann joined has none
  }
  by_repo <- function(name, private, language, commits) {
    list(repository = list(name = name, owner = list(login = "ann"), isPrivate = private,
                           isFork = FALSE, primaryLanguage = list(name = language)),
         contributions = list(totalCount = commits))
  }
  # the contributions of each type in the year
  totals <- if (startsWith(args$variables$from, "2025")) c(3, 1, 2, 0, 1, 4) else c(14, 0, 1, 2, 3, 0)
  names(totals) <- c("totalCommitContributions", "totalIssueContributions",
                     "totalPullRequestContributions", "totalPullRequestReviewContributions",
                     "totalRepositoryContributions", "restrictedContributionsCount")
  list(data = list(user = list(contributionsCollection = c(as.list(totals), list(
    contributionCalendar = list(weeks = list(list(contributionDays = days))),
    commitContributionsByRepository = list(by_repo("pkg", FALSE, "R", 5),
                                           by_repo("secret", TRUE, "Go", 9)))))))
}

test_that("collect_stats() keeps public repositories only, and a second run adds no rows", {
  local_mocked_bindings(gh_api = fake_github())
  dir <- tempfile()
  stats <- suppressMessages(collect_stats(dir = dir))
  expect_equal(stats$repos$repo, "pkg")
  expect_equal(stats$views$count, c(4, 3))
  expect_equal(stats$clones$count, 2)
  expect_equal(stats$releases$downloads, 9)
  expect_equal(stats$actions$id, c("123456789012", "123456789013"))
  expect_equal(stats$contributions$date, c("2024-06-02", "2025-12-01", "2025-12-02"))
  expect_equal(stats$contributions$count, c(2, 3, 0))
  expect_equal(stats$commits$repo, c("pkg", "pkg"))
  expect_equal(stats$commits$commits, c(5, 5))
  expect_equal(attr(stats, "user"), "ann")
  expect_equal(attr(stats, "joined"), as.Date("2024-06-02"))
  # nothing of the private repository or the fork is written
  written <- unlist(lapply(list.files(dir, full.names = TRUE), readLines))
  expect_false(any(grepl("secret|forked", written)))
  again <- suppressMessages(collect_stats(dir = dir))
  expect_equal(vapply(again, nrow, 0), vapply(stats, nrow, 0))
  expect_equal(attr(read_stats(dir), "user"), "ann")
  expect_equal(attr(read_stats(dir), "joined"), as.Date("2024-06-02"))
  unlink(dir, recursive = TRUE)
})

test_that("without GraphQL, collect_stats() keeps the contributions of the run before", {
  local_mocked_bindings(gh_api = fake_github())
  dir <- tempfile()
  first <- suppressMessages(collect_stats(dir = dir))
  fake <- fake_github()
  local_mocked_bindings(gh_api = function(endpoint, ...) {
    if (endpoint == "POST /graphql") stop("401 Bad credentials")
    fake(endpoint, ...)
  })
  messages <- capture_messages(again <- collect_stats(dir = dir))
  expect_match(paste(messages, collapse = ""), "GraphQL", fixed = TRUE)
  expect_equal(again$contributions, first$contributions)
  expect_equal(attr(again, "joined"), as.Date("2024-06-02"))
  unlink(dir, recursive = TRUE)
})

test_that("collect_stats() collects the traffic totals, the referring sites and the pages", {
  local_mocked_bindings(gh_api = fake_github())
  stats <- suppressMessages(collect_stats(dir = NULL))
  today <- format(as.Date(Sys.time(), tz = "UTC"))
  expect_equal(stats$traffic, data.frame(fetched = today, repo = "pkg", views = 7, visitors = 3,
                                         clones = 2, cloners = 1))
  expect_equal(stats$referrers$referrer, c("github.com", "google.com"))
  expect_equal(stats$referrers$count[stats$referrers$referrer == "google.com"], 5)
  expect_equal(stats$referrers$fetched, rep(today, 2))
  expect_equal(stats$pages$path, "/ann/pkg")
  expect_equal(stats$pages$title, "ann/pkg: a package")
  expect_equal(stats$pages$uniques, 3)
})

test_that("collect_stats() collects the watchers, the code, the stars and the followers", {
  local_mocked_bindings(gh_api = fake_github())
  stats <- suppressMessages(collect_stats(dir = NULL))
  expect_equal(stats$repos$watchers, 2)
  expect_equal(stats$languages, data.frame(repo = c("pkg", "pkg"), language = c("C", "R"),
                                           bytes = c(500, 3000)))
  # the stars of each day with any
  expect_equal(stats$stars, data.frame(repo = c("pkg", "pkg"), date = c("2025-03-01", "2026-11-20"),
                                       count = c(2, 3)))
  expect_equal(stats$profile$followers, 12)
  expect_equal(stats$profile$following, 4)
})

test_that("collect_stats() collects the contributions of each type, per year", {
  local_mocked_bindings(gh_api = fake_github())
  types <- suppressMessages(collect_stats(dir = NULL))$contribution_types
  expect_equal(types$year, c("2024", "2025"))
  expect_equal(types$commits, c(14, 3))
  expect_equal(types$issues, c(0, 1))
  expect_equal(types$pull_requests, c(1, 2))
  expect_equal(types$reviews, c(2, 0))
  expect_equal(types$repositories, c(3, 1))
  expect_equal(types$private, c(0, 4))
})

test_that("the GitHub Actions runs have their start, and their end once they are finished", {
  local_mocked_bindings(gh_api = fake_github())
  actions <- suppressMessages(collect_stats(dir = NULL))$actions
  expect_equal(actions$id, c("123456789012", "123456789013"))
  expect_equal(actions$started, c("2026-12-02T08:00:05Z", "2026-12-02T09:00:02Z"))
  # the run still going, as the one of a collection, has no end yet
  expect_equal(actions$finished, c("2026-12-02T08:06:35Z", NA))
  expect_equal(actions$conclusion, c("success", NA))
})

test_that("a table read whole is kept when GitHub does not answer for it", {
  local_mocked_bindings(gh_api = fake_github())
  dir <- tempfile()
  first <- suppressMessages(collect_stats(dir = dir))
  fake <- fake_github()
  local_mocked_bindings(gh_api = function(endpoint, ...) {
    if (endpoint %in% c("/repos/{owner}/{repo}/languages",
                        "/repos/{owner}/{repo}/stargazers/history")) {
      stop("502 Bad Gateway")
    }
    fake(endpoint, ...)
  })
  # the stars kept are said, as they may be older than the rest
  expect_warning(again <- suppressMessages(collect_stats(dir = dir)), "star history")
  expect_equal(again$languages, first$languages)
  expect_equal(again$stars, first$stars)
  # a table read whole and found empty replaces the one before: no star left
  local_mocked_bindings(gh_api = function(endpoint, ...) {
    answer <- fake(endpoint, ...)
    if (endpoint %in% c("/user/repos", "/users/{user}/repos")) {
      answer <- lapply(answer, function(r) modifyList(r, list(stargazers_count = 0)))
    }
    answer
  })
  none <- suppressMessages(collect_stats(dir = dir))
  expect_equal(nrow(none$stars), 0)
  expect_equal(nrow(read_stats(dir)$stars), 0)
  expect_equal(none$languages, first$languages)
  unlink(dir, recursive = TRUE)
})

test_that("the weeks of GitHub's star history become the days with stars", {
  weeks <- list(star_week("2026-11-15", c(0, 0, 0, 0, 0, 3, 0)),
                star_week("2026-11-08", c(0, 0, 0, 0, 0, 0, 0)),
                star_week("2025-02-23", c(1, 0, 0, 0, 0, 0, 1)))
  expect_equal(split_star_weeks(weeks, "pkg"),
               data.frame(repo = "pkg", date = c("2025-02-23", "2025-03-01", "2026-11-20"),
                          count = c(1, 1, 3)))
  # a repository whose stars were all taken back, and an answer without weeks
  expect_null(split_star_weeks(weeks[2], "pkg"))
  expect_null(split_star_weeks(list(), "pkg"))
})

test_that("collect_stats() can include private repositories and forks", {
  local_mocked_bindings(gh_api = fake_github())
  stats <- suppressMessages(collect_stats(dir = NULL, include_private = TRUE, include_forks = TRUE))
  expect_setequal(stats$repos$repo, c("pkg", "secret", "forked"))
  expect_setequal(stats$commits$repo, c("pkg", "secret"))
})

test_that("for another user, collect_stats() reads the public statistics only", {
  calls <- character()
  fake <- fake_github(own = FALSE)
  local_mocked_bindings(gh_api = function(endpoint, ...) {
    calls <<- c(calls, endpoint)
    fake(endpoint, ...)
  })
  stats <- suppressMessages(collect_stats(user = "ann", dir = NULL))
  expect_false(any(grepl("traffic", calls)))
  expect_equal(nrow(stats$views), 0)
  expect_equal(nrow(stats$traffic), 0)
  expect_equal(nrow(stats$referrers), 0)
  expect_equal(nrow(stats$pages), 0)
  expect_equal(stats$repos$repo, "pkg")
  expect_equal(stats$releases$downloads, 9)
  # the public ones of the new tables
  expect_equal(stats$repos$watchers, 2)
  expect_equal(nrow(stats$languages), 2)
  expect_equal(nrow(stats$stars), 2)
  expect_equal(stats$profile$followers, 12)
})

test_that("collect_stats() needs a user or a token", {
  local_mocked_bindings(gh_api = fake_github(own = FALSE))
  withr_env <- Sys.getenv("GITHUB_REPOSITORY_OWNER", NA)
  Sys.unsetenv("GITHUB_REPOSITORY_OWNER")
  expect_error(suppressMessages(collect_stats(dir = NULL)), "Give `user`")
  if (!is.na(withr_env)) Sys.setenv(GITHUB_REPOSITORY_OWNER = withr_env)
})

test_that("collect_stats() warns when the token cannot read the traffic", {
  fake <- fake_github()
  local_mocked_bindings(gh_api = function(endpoint, ...) {
    if (grepl("traffic", endpoint)) stop("403 Resource not accessible by personal access token")
    fake(endpoint, ...)
  })
  expect_warning(stats <- suppressMessages(collect_stats(dir = NULL)), "Administration")
  expect_equal(nrow(stats$views), 0)
  expect_equal(stats$releases$downloads, 9)
})

# an error as gh raises it for an answer of GitHub with the status 401
http_401 <- function(message) {
  structure(class = c("github_error", "http_error_401", "error", "condition"),
            list(message = paste("GitHub API error (401):", message), call = NULL))
}

test_that("a token that GitHub refuses stops collect_stats(), saying how to replace it", {
  local_mocked_bindings(gh_api = function(endpoint, ..., token = NULL) stop(http_401("Bad credentials")))
  expect_error(collect_stats(dir = NULL, token = "expired"), "refused the token")
  expect_error(collect_stats(dir = NULL, token = "expired"), "RGHCARD_TOKEN")
})

test_that("without a token, the 401 of GitHub is no refused token: the public statistics come", {
  github <- fake_github()
  local_mocked_bindings(
    gh_api = function(endpoint, ..., token = NULL) {
      if (endpoint %in% c("/user", "POST /graphql")) stop(http_401("Requires authentication"))
      github(endpoint, ..., token = token)
    },
    token_given = function(token) FALSE
  )
  stats <- suppressMessages(collect_stats(user = "ann", dir = NULL))
  expect_equal(stats$repos$repo, "pkg")
  expect_equal(nrow(stats$views), 0)
})

test_that("the contributions can be read with another token than the traffic", {
  github <- fake_github()
  used <- character()
  local_mocked_bindings(gh_api = function(endpoint, ..., token = NULL) {
    used[endpoint] <<- if (is.null(token)) "" else token
    github(endpoint, ..., token = token)
  })
  stats <- suppressMessages(collect_stats(dir = NULL, token = "of-the-user",
                                          contributions_token = "of-the-workflow"))
  expect_equal(unname(used["POST /graphql"]), "of-the-workflow")
  expect_true(all(used[names(used) != "POST /graphql"] == "of-the-user"))
  expect_gt(nrow(stats$contributions), 0)
  expect_gt(nrow(stats$views), 0)
  # by default, the same token for both
  used <- character()
  suppressMessages(collect_stats(dir = NULL, token = "of-the-user"))
  expect_true(all(used == "of-the-user"))
})
