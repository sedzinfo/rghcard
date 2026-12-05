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

test_that("use_rghcard_action() adds the cards and the format when they are not the defaults", {
  path <- tempfile()
  file <- suppressMessages(use_rghcard_action(path, cards = c("stats", "code"),
                                              format = c("svg", "png")))
  workflow <- readLines(file)
  with <- workflow[-seq_len(grep("^ +with:$", workflow))]
  expect_equal(trimws(with), c("token: ${{ secrets.RGHCARD_TOKEN }}", "themes: dark light",
                               "cards: stats code", "format: svg png"))
  # under the themes, as far in
  expect_equal(unique(sub("[a-z].*", "", with)), strrep(" ", 10))
  # all six cards in another order, and SVG, are the defaults
  file <- suppressMessages(use_rghcard_action(path, overwrite = TRUE, format = "svg",
                                              cards = c("code", "actions", "visitors", "activity",
                                                        "stats", "contributions")))
  # (the job of the workflow is called cards too, a line with nothing after its colon)
  expect_false(any(grepl("^ +(cards|format): ", readLines(file))))
  # the README code shows the cards chosen, in their format
  expect_message(use_rghcard_action(path, overwrite = TRUE, cards = "visitors", format = "png"),
                 'srcset="rghcard-visitors-dark.png"', fixed = TRUE)
  expect_error(use_rghcard_action(path, overwrite = TRUE, cards = "streaks"), "should be one of")
  expect_error(use_rghcard_action(path, overwrite = TRUE, format = "jpg"), "should be one of")
  unlink(path, recursive = TRUE)
})

test_that("by default the workflow is the package's own, which runs as it is", {
  path <- tempfile()
  file <- suppressMessages(use_rghcard_action(path))
  expect_equal(readLines(file), readLines(system.file("workflow", "rghcard.yml", package = "rghcard")))
  unlink(path, recursive = TRUE)
})

test_that("the README code shows the cards, in the reader's mode", {
  cards <- c("contributions", "stats", "activity", "visitors", "actions", "code")
  both <- generate_card_snippet(c("dark", "light"), cards, "svg")
  expect_match(both, 'srcset="rghcard-contributions-dark.svg"', fixed = TRUE)
  expect_match(both, 'src="rghcard-stats-light.svg"', fixed = TRUE)
  expect_match(both, '<img alt="GitHub Actions" src="rghcard-actions-light.svg"', fixed = TRUE)
  expect_equal(lengths(regmatches(both, gregexpr("<picture>", both))), 6)
  # in the order given
  expect_equal(unlist(regmatches(both, gregexpr("(?<=srcset=.rghcard-)[a-z]+", both, perl = TRUE))),
               cards)
  one <- generate_card_snippet("light", "stats", "png")
  expect_equal(one, '<img alt="GitHub statistics" src="rghcard-stats-light.png" width="100%"/>\n')
  # cards drawn in both formats are shown as SVG
  expect_match(generate_card_snippet("dark", "code", c("png", "svg")),
               'src="rghcard-code-dark.svg"', fixed = TRUE)
})

test_that("by default the README code shows the six cards in both themes, as SVG", {
  cards <- c("contributions", "stats", "activity", "visitors", "actions", "code")
  expect_identical(generate_card_snippet(), generate_card_snippet(c("dark", "light"), cards, "svg"))
  expect_match(generate_card_snippet(cards = "stats"), 'srcset="rghcard-stats-dark.svg"',
               fixed = TRUE)
  expect_error(generate_card_snippet(cards = "streaks"), "should be one of")
  expect_error(generate_card_snippet(themes = "blue"), "should be one of")
  expect_error(generate_card_snippet(format = "jpg"), "should be one of")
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
  inputs <- c(cards = "contributions stats activity visitors actions code", themes = "dark light",
              format = "svg", days = "30", "stats-panels" = "", "contributions-panels" = "",
              "activity-panels" = "", "visitors-panels" = "", "actions-panels" = "",
              "code-panels" = "", "include-private" = "false", "include-forks" = "false",
              "cards-dir" = ".", "data-dir" = "rghcard-data", "workflow-token" = "")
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
    get_example_stats()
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

test_that("the action draws each card in each theme, with the inputs given", {
  code <- action_code(action_lines())
  dir <- tempfile()
  collected <- run_action_code(code, "cards-dir" = dir, "data-dir" = "history",
                               "include-forks" = "True")
  cards <- c("contributions", "stats", "activity", "visitors", "actions", "code")
  expect_setequal(list.files(dir), paste0("rghcard-", cards, "-", rep(c("dark", "light"), each = 6),
                                          ".svg"))
  expect_equal(collected, list(dir = "history", include_private = FALSE, include_forks = TRUE,
                               contributions_token = NULL))
  # an SVG card is the SVG code itself, with the default charts
  svg <- readLines(file.path(dir, "rghcard-activity-dark.svg"), encoding = "UTF-8")
  expect_match(svg[1], "^<svg ")
  expect_true(any(grepl("Contributions by weekday", svg, fixed = TRUE)))
  unlink(dir, recursive = TRUE)

  run_action_code(code, "cards-dir" = dir, themes = "light", cards = "stats, actions",
                  format = "png svg", days = "14", "actions-panels" = "actions top_failed",
                  "stats-panels" = "actions languages")
  expect_setequal(list.files(dir), c("rghcard-stats-light.png", "rghcard-stats-light.svg",
                                     "rghcard-actions-light.png", "rghcard-actions-light.svg"))
  # the charts and the days given
  svg <- paste(readLines(file.path(dir, "rghcard-actions-light.svg"), encoding = "UTF-8"),
               collapse = "\n")
  expect_match(svg, "Most failed workflows", fixed = TRUE)
  expect_match(svg, "last 14 days", fixed = TRUE)
  expect_match(paste(readLines(file.path(dir, "rghcard-stats-light.svg"), encoding = "UTF-8"),
                     collapse = "\n"), "Languages", fixed = TRUE)
  unlink(dir, recursive = TRUE)

  expect_error(run_action_code(code, "cards-dir" = dir, cards = "stats streaks"),
               "cards must be one or more of")
  expect_error(run_action_code(code, "cards-dir" = dir, format = "jpg"), "format must be svg")
  expect_error(run_action_code(code, "cards-dir" = dir, themes = "blue"), "themes must be dark")
  expect_error(run_action_code(code, "cards-dir" = dir, days = "a month"), "number of days")
  expect_error(run_action_code(code, "cards-dir" = dir, "include-private" = "yes"),
               "include-private must be true or false")
  expect_error(run_action_code(code, "cards-dir" = dir, "stats-panels" = "stars"), "panels")
  expect_error(run_action_code(code, "cards-dir" = dir, "code-panels" = "a b c d"), "panels")
  unlink(dir, recursive = TRUE)
})

test_that("the action warns of the PNG cards it no longer updates", {
  code <- action_code(action_lines())
  dir <- tempfile()
  dir.create(dir)
  file.create(file.path(dir, c("rghcard-stats-dark.png", "rghcard-contributions-dark.png",
                               "logo.png")))
  out <- capture.output(run_action_code(code, "cards-dir" = dir, themes = "dark",
                                        cards = "stats"))
  expect_match(out, "^::warning title=rghcard::", all = FALSE)
  warning <- grep("::warning", out, value = TRUE)
  expect_match(warning, "rghcard-contributions-dark.png, rghcard-stats-dark.png.", fixed = TRUE)
  expect_no_match(warning, "logo.png", fixed = TRUE)
  # nor when it draws them
  out <- capture.output(run_action_code(code, "cards-dir" = dir, themes = "dark",
                                        cards = "stats", format = "svg png"))
  expect_false(any(grepl("::warning", out, fixed = TRUE)))
  unlink(dir, recursive = TRUE)
})

test_that("the action adds the cards of either format to its commit", {
  lines <- action_lines()
  expect_true(any(grepl('git add -- "$DATA_DIR" "$CARDS_DIR"/rghcard-*.svg "$CARDS_DIR"/rghcard-*.png',
                        lines, fixed = TRUE)))
  expect_true(any(grepl("shopt -s nullglob", lines, fixed = TRUE)))
  # the font of the PNG cards only for those
  font <- grep("name: Install the Noto Sans font", lines, fixed = TRUE)
  expect_equal(trimws(lines[font + 1]), "if: contains(inputs.format, 'png')")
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
