test_that("the old names still work, with a warning that gives the new one", {
  stats <- get_example_stats()
  renamed <- list(contributions_card = plot_contributions_card, stats_card = plot_stats_card,
                  activity_card = plot_activity_card, visitors_card = plot_visitors_card,
                  actions_card = plot_actions_card, code_card = plot_code_card)
  for (old in names(renamed)) {
    expect_warning(card <- get(old)(stats, file = NULL), paste0("Use 'plot_", old, "' instead"),
                   fixed = TRUE)
    expect_identical(card, renamed[[old]](stats, file = NULL))
  }
  # the arguments pass on by position and by name
  expect_warning(card <- stats_card(stats, NULL, "light", panels = "views"), "plot_stats_card")
  expect_identical(card, plot_stats_card(stats, NULL, "light", panels = "views"))
  expect_warning(again <- example_stats(), "Use 'get_example_stats' instead", fixed = TRUE)
  expect_identical(again, stats)
})
