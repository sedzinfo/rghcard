test_that("use_rghcard_action() writes the workflow with the themes and the schedule", {
  path <- tempfile()
  file <- suppressMessages(use_rghcard_action(path, themes = "dark", schedule = "0 6 * * 2"))
  expect_equal(file, file.path(path, ".github", "workflows", "rghcard.yml"))
  workflow <- readLines(file)
  expect_true(any(grepl('cron: "0 6 * * 2"', workflow, fixed = TRUE)))
  expect_false(any(grepl("17 5 * * 1", workflow, fixed = TRUE)))
  expect_true(any(grepl("^ +themes: dark$", workflow)))
  expect_error(suppressMessages(use_rghcard_action(path)), "exists already")
  expect_message(use_rghcard_action(path, overwrite = TRUE), "RGHCARD_TOKEN")
  expect_message(use_rghcard_action(path, overwrite = TRUE), "Expiration")
  # the link fills in the permission and no expiration
  expect_message(use_rghcard_action(path, overwrite = TRUE), "expires_in=none&administration=read",
                 fixed = TRUE)
  unlink(path, recursive = TRUE)
})

test_that("by default the workflow is the package's own, which runs as it is", {
  path <- tempfile()
  file <- suppressMessages(use_rghcard_action(path))
  expect_equal(readLines(file), readLines(system.file("workflow", "rghcard.yml", package = "rghcard")))
  unlink(path, recursive = TRUE)
})

test_that("the README code shows both cards, in the reader's mode", {
  both <- card_snippet(c("dark", "light"))
  expect_match(both, 'srcset="rghcard-contributions-dark.png"', fixed = TRUE)
  expect_match(both, 'src="rghcard-stats-light.png"', fixed = TRUE)
  expect_equal(lengths(regmatches(both, gregexpr("<picture>", both))), 2)
  expect_match(card_snippet("light"), 'src="rghcard-stats-light.png"', fixed = TRUE)
  expect_no_match(card_snippet("light"), "picture", fixed = TRUE)
})

test_that("the workflow runs the action of the latest release 0.x, with the token", {
  workflow <- readLines(system.file("workflow", "rghcard.yml", package = "rghcard"))
  expect_true(any(grepl("uses: sedzinfo/rghcard@v0", workflow, fixed = TRUE)))
  expect_true(any(grepl("token: ${{ secrets.RGHCARD_TOKEN }}", workflow, fixed = TRUE)))
})

# The GitHub Action, action.yml, is left out of the built package, so these tests run on the
# source of the package only (devtools::test()), not in R CMD check.

action_lines <- function() {
  file <- test_path("..", "..", "action.yml")
  skip_if_not(file.exists(file), "action.yml is not in the built package")
  readLines(file, encoding = "UTF-8")
}

# the R code of the step that collects the statistics and draws the cards
action_code <- function(lines) {
  start <- grep("shell: Rscript {0}", lines, fixed = TRUE)
  run <- start + grep("^      run: [|]$", lines[-seq_len(start)])[1]
  code <- lines[-seq_len(run)]
  code[seq_len(grep("^ {0,6}[^ ]", code)[1] - 1)]   # up to the next step
}

# runs that code with these inputs, in the environment variables where the action puts them,
# and returns what it gave collect_stats(), which it calls with example statistics instead.
# "workflow-token" is no input: the token of the workflow, which the action passes beside them
run_action_code <- function(code, ...) {
  inputs <- c(themes = "dark light", days = "30", "stats-panels" = "", "contributions-panels" = "",
              "include-private" = "false", "include-forks" = "false", "cards-dir" = ".",
              "data-dir" = "rghcard-data", "workflow-token" = "")
  given <- c(...)
  inputs[names(given)] <- given
  names(inputs) <- paste0("RGHCARD_", toupper(gsub("-", "_", names(inputs))))
  old <- Sys.getenv(names(inputs), unset = NA, names = TRUE)
  do.call(Sys.setenv, as.list(inputs))
  on.exit({
    if (any(!is.na(old))) do.call(Sys.setenv, as.list(old[!is.na(old)]))
    Sys.unsetenv(names(old)[is.na(old)])
  })
  collected <- NULL
  local_mocked_bindings(collect_stats = function(...) {
    collected <<- list(...)
    example_stats()
  })
  eval(parse(text = code), envir = new.env())
  collected
}

test_that("the action declares the inputs it uses, and uses those it declares", {
  lines <- action_lines()
  block <- lines[seq(which(lines == "inputs:"), which(lines == "runs:"))]
  declared <- sub(":$", "", trimws(grep("^  [a-z-]+:$", block, value = TRUE)))
  used <- unlist(regmatches(lines, gregexpr("(?<=inputs[.])[a-z-]+", lines, perl = TRUE)))
  expect_setequal(unique(used), declared)
  # the R code reads each input from the environment variable named after it
  env <- regmatches(lines, regexec("^ +(RGHCARD_[A-Z_]+): [$][{][{] inputs[.]([a-z-]+) [}][}]$",
                                   lines))
  env <- do.call(rbind, env[lengths(env) > 0])
  expect_equal(env[, 2], paste0("RGHCARD_", toupper(gsub("-", "_", env[, 3]))))
  code <- action_code(lines)
  read <- unlist(regmatches(code, gregexpr('(input|words|yes_no|panels)[(]"\\K[a-z-]+', code,
                                           perl = TRUE)))
  expect_setequal(unique(read), env[, 3])
  # the workflow of use_rghcard_action() sets inputs of the action only
  workflow <- readLines(system.file("workflow", "rghcard.yml", package = "rghcard"))
  with <- workflow[-seq_len(grep("^ +with:$", workflow))]
  expect_true(all(sub("^ +([a-z-]+):.*", "\\1", with) %in% declared))
})

test_that("the action draws both cards in each theme, with the inputs given", {
  code <- action_code(action_lines())
  dir <- tempfile()
  collected <- run_action_code(code, "cards-dir" = dir, "data-dir" = "history",
                               "include-forks" = "True")
  expect_setequal(list.files(dir), c("rghcard-stats-dark.png", "rghcard-stats-light.png",
                                     "rghcard-contributions-dark.png",
                                     "rghcard-contributions-light.png"))
  expect_equal(collected, list(dir = "history", include_private = FALSE, include_forks = TRUE,
                               contributions_token = NULL))
  unlink(dir, recursive = TRUE)

  run_action_code(code, "cards-dir" = dir, themes = "light", "stats-panels" = "actions languages")
  expect_setequal(list.files(dir), c("rghcard-stats-light.png", "rghcard-contributions-light.png"))
  unlink(dir, recursive = TRUE)

  expect_error(run_action_code(code, "cards-dir" = dir, themes = "blue"), "themes must be dark")
  expect_error(run_action_code(code, "cards-dir" = dir, days = "a month"), "number of days")
  expect_error(run_action_code(code, "cards-dir" = dir, "include-private" = "yes"),
               "include-private must be true or false")
  expect_error(run_action_code(code, "cards-dir" = dir, "stats-panels" = "stars"), "panels")
  unlink(dir, recursive = TRUE)
})

test_that("the action reads the contributions with the token of the workflow", {
  lines <- action_lines()
  expect_true(any(grepl("RGHCARD_WORKFLOW_TOKEN: ${{ github.token }}", lines, fixed = TRUE)))
  code <- action_code(lines)
  dir <- tempfile()
  collected <- run_action_code(code, "cards-dir" = dir, "workflow-token" = "token-of-the-workflow")
  expect_equal(collected$contributions_token, "token-of-the-workflow")
  # private repositories need the token of the user, which can see them
  collected <- run_action_code(code, "cards-dir" = dir, "workflow-token" = "token-of-the-workflow",
                               "include-private" = "true")
  expect_null(collected$contributions_token)
  unlink(dir, recursive = TRUE)
})
