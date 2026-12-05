test_that("a new collection replaces the rows of the same day and adds the new days", {
  old <- data.frame(repo = "a", date = c("2026-12-01", "2026-12-02"), count = c(1, 2), uniques = 1)
  new <- data.frame(repo = "a", date = c("2026-12-02", "2026-12-03"), count = c(5, 3), uniques = 1)
  all <- merge_history(old, new, "views")
  expect_equal(all$date, c("2026-12-01", "2026-12-02", "2026-12-03"))
  expect_equal(all$count, c(1, 5, 3))
})

test_that("missing history files give empty tables with their columns and types", {
  dir <- tempfile()
  dir.create(dir)
  stats <- read_stats(dir)
  expect_s3_class(stats, "rghcard_stats")
  expect_equal(names(stats), names(history_tables))
  expect_equal(nrow(stats$views), 0)
  expect_type(stats$views$count, "double")
  expect_type(stats$repos$private, "logical")
  unlink(dir, recursive = TRUE)
})

test_that("the history keeps its types through a CSV file", {
  dir <- tempfile()
  dir.create(dir)
  stats <- get_example_stats()
  for (name in names(stats)) write_table(stats[[name]], dir, name)
  again <- read_stats(dir)
  for (name in names(stats)) expect_equal(again[[name]], stats[[name]], ignore_attr = TRUE)
  expect_type(again$actions$id, "character")
  unlink(dir, recursive = TRUE)
})

test_that("read_stats() says where the statistics are missing", {
  expect_error(read_stats(file.path(tempdir(), "no-such-folder")), "collect_stats")
})

test_that("the example statistics print a summary", {
  expect_output(print(get_example_stats()), "example-user")
  expect_output(print(get_example_stats()), "?rghcard_stats", fixed = TRUE)
  # one row, and several
  expect_output(print(get_example_stats()), "profile (1 row),", fixed = TRUE)
  expect_output(print(get_example_stats()), "views (240 rows),", fixed = TRUE)
})

test_that("?rghcard_stats describes every table and every column, in order", {
  # the help page as written in the source, or as installed when the tests run in R CMD check
  file <- test_path("..", "..", "man", "rghcard_stats.Rd")
  rd <- if (file.exists(file)) tools::parse_Rd(file) else tools::Rd_db("rghcard")[["rghcard_stats.Rd"]]
  text <- paste(as.character(rd), collapse = "")
  # one subsection per table, titled with its name, whose table starts each row with a column
  blocks <- strsplit(text, "\\subsection{", fixed = TRUE)[[1]][-1]
  names(blocks) <- sub("\\}.*", "", blocks)
  expect_equal(names(blocks), names(history_tables))
  for (name in names(history_tables)) {
    cells <- regmatches(blocks[[name]], gregexpr("\\\\code\\{[a-z_]+\\}\\s*\\\\tab", blocks[[name]]))[[1]]
    expect_equal(sub("\\\\code\\{([a-z_]+)\\}.*", "\\1", cells), names(history_tables[[name]]),
                 label = paste("the columns of", name))
  }
})
