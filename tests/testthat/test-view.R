test_that("the Viewer shows the SVG code of a card in a web page", {
  shown <- NULL
  old <- options(viewer = function(url, height = NULL) shown <<- url)
  on.exit(options(old))
  card <- plot_stats_card(get_example_stats(), file = NULL)
  expect_invisible(view_card(card))
  expect_identical(view_card(card), card)
  # the Viewer of RStudio shows only pages in the temporary folder of R
  expect_true(startsWith(shown, normalizePath(tempdir())))
  page <- paste(readLines(shown, encoding = "UTF-8"), collapse = "\n")
  expect_match(page, card, fixed = TRUE)
  expect_match(page, "<title>GitHub statistics of example-user</title>", fixed = TRUE)
  expect_match(page, "max-width: 100%", fixed = TRUE)
})

test_that("the Viewer shows the file of a card, an SVG or a PNG", {
  shown <- NULL
  old <- options(viewer = function(url, height = NULL) shown <<- url)
  on.exit(options(old))
  view_card(plot_stats_card(get_example_stats(), tempfile(fileext = ".svg")))
  expect_match(paste(readLines(shown, encoding = "UTF-8"), collapse = "\n"),
               'aria-label="GitHub statistics of example-user"', fixed = TRUE)
  view_card(plot_stats_card(get_example_stats(), tempfile(fileext = ".png"), width = 450))
  # the PNG has twice as many pixels as the card, and shows at the width of the card
  expect_match(paste(readLines(shown), collapse = "\n"), '<img src="card.png" width="450"',
               fixed = TRUE)
  expect_true(file.exists(file.path(dirname(shown), "card.png")))
})

test_that("the Plots pane, or any graphics device, shows a card as a picture", {
  pdf(NULL, width = 7, height = 7)
  on.exit(dev.off())
  # the picture that grid draws: made as it draws, so again when the pane is resized
  picture <- function() grid::makeContent(grid::grid.get("rghcard-card"))$children[[1]]$raster
  card <- plot_stats_card(get_example_stats(), file = NULL)
  expect_identical(view_card(card, "plots"), card)
  # twice the pixels that the card takes: the 7 inches of the device, at 72 to the inch
  expect_equal(ncol(picture()), 2 * 7 * 72)
  dev.off()
  pdf(NULL, width = 7, height = 2)
  view_card(card, "plots")
  # a wide device: the card takes the height, 2 inches, and as wide as its shape makes it
  expect_equal(ncol(picture()), round(2 * 2 * 900 / 490 * 72))
  expect_equal(svg_size(card), c(900, 490))
  expect_equal(svg_size("<svg>"), c(900, 490))
  skip_if_not_installed("png")
  view_card(plot_stats_card(get_example_stats(), tempfile(fileext = ".png"), width = 400), "plot")
  expect_equal(ncol(picture()), 800)   # a PNG card as it is, twice the width of the card
})

test_that("what is not a card is refused", {
  expect_error(view_card(c("a.svg", "b.svg")), "must be a card")
  expect_error(view_card(NA_character_), "must be a card")
  expect_error(view_card(1), "must be a card")
  expect_error(view_card("card.jpg"), ".svg or a .png")
  expect_error(view_card(tempfile(fileext = ".svg")), "There is no card")
  expect_error(view_card(plot_stats_card(get_example_stats(), file = NULL), "pdf"),
               "should be one of")
})
