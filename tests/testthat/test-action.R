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
  unlink(path, recursive = TRUE)
})

test_that("by default the workflow is the package's own, which runs as it is", {
  path <- tempfile()
  file <- suppressMessages(use_rghcard_action(path))
  expect_equal(readLines(file), readLines(system.file("workflow", "rghcard.yml", package = "rghcard")))
  unlink(path, recursive = TRUE)
})

test_that("the README code shows the card of the reader's mode", {
  expect_match(card_snippet(c("dark", "light")), "prefers-color-scheme: dark", fixed = TRUE)
  expect_match(card_snippet("light"), 'src="rghcard-light.png"', fixed = TRUE)
})
