test_that("use_rghcard_action() writes the workflow with the themes and the schedule", {
  path <- tempfile()
  file <- suppressMessages(use_rghcard_action(path, themes = "dark", schedule = "0 6 * * 2"))
  expect_equal(file, file.path(path, ".github", "workflows", "rghcard.yml"))
  workflow <- readLines(file)
  expect_true(any(grepl('cron: "0 6 * * 2"', workflow, fixed = TRUE)))
  expect_false(any(grepl("17 5 * * 1", workflow, fixed = TRUE)))
  expect_true(any(grepl('for (theme in c("dark"))', workflow, fixed = TRUE)))
  expect_error(suppressMessages(use_rghcard_action(path)), "exists already")
  expect_message(use_rghcard_action(path, overwrite = TRUE), "RGHCARD_TOKEN")
  expect_message(use_rghcard_action(path, overwrite = TRUE), "Expiration")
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

test_that("the workflow draws both cards", {
  workflow <- readLines(system.file("workflow", "rghcard.yml", package = "rghcard"))
  expect_true(any(grepl("rghcard::stats_card(", workflow, fixed = TRUE)))
  expect_true(any(grepl("rghcard::contributions_card(", workflow, fixed = TRUE)))
})

test_that("the workflow installs the latest release of rghcard, not its main branch", {
  workflow <- readLines(system.file("workflow", "rghcard.yml", package = "rghcard"))
  expect_true(any(grepl("packages: github::sedzinfo/rghcard@*release", workflow, fixed = TRUE)))
})
