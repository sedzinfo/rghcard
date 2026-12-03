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
           "/repos/{owner}/{repo}/releases" =
             list(list(tag_name = "v1", assets = list(list(name = "pkg_1.0.tar.gz",
                                                          download_count = 9)))),
           "/repos/{owner}/{repo}/actions/runs" =
             list(total_count = 1,
                  workflow_runs = list(list(id = 123456789012, name = "R-CMD-check",
                                            event = "push", conclusion = "success",
                                            created_at = "2026-12-02T08:00:00Z"))),
           stop("unexpected endpoint ", endpoint))
  }
}

test_that("collect_stats() keeps public repositories only, and a second run adds no rows", {
  local_mocked_bindings(gh_api = fake_github())
  dir <- tempfile()
  stats <- suppressMessages(collect_stats(dir = dir))
  expect_equal(stats$repos$repo, "pkg")
  expect_equal(stats$views$count, c(4, 3))
  expect_equal(stats$clones$count, 2)
  expect_equal(stats$releases$downloads, 9)
  expect_equal(stats$actions$id, "123456789012")
  expect_equal(attr(stats, "user"), "ann")
  # nothing of the private repository or the fork is written
  written <- unlist(lapply(list.files(dir, full.names = TRUE), readLines))
  expect_false(any(grepl("secret|forked", written)))
  again <- suppressMessages(collect_stats(dir = dir))
  expect_equal(vapply(again, nrow, 0), vapply(stats, nrow, 0))
  expect_equal(attr(read_stats(dir), "user"), "ann")
  unlink(dir, recursive = TRUE)
})

test_that("collect_stats() can include private repositories and forks", {
  local_mocked_bindings(gh_api = fake_github())
  stats <- suppressMessages(collect_stats(dir = NULL, include_private = TRUE, include_forks = TRUE))
  expect_setequal(stats$repos$repo, c("pkg", "secret", "forked"))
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
  expect_equal(stats$repos$repo, "pkg")
  expect_equal(stats$releases$downloads, 9)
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
