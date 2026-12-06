##########################################################################################
# VIEW A CARD
##########################################################################################
#' @title Show a card in the Viewer or the Plots pane
#' @description Shows a card that [plot_stats_card()] or another card function drew: in the
#' Viewer pane of RStudio or Positron, as a web page, or in the Plots pane, as a picture.
#' @details The Viewer shows the card as a web page: an SVG card stays sharp at any size and tells
#' the value of each column and bar when you point at it, and a card wider than the pane shrinks
#' to fit it. The Viewer is the one that the `viewer` option names, which RStudio, Positron and the
#' R extension of VS Code set; without it, as in R on its own, the card opens in your web browser.
#'
#' The Plots pane shows the card as a picture, as a GitHub profile does, as large as the pane
#' allows, and draws it again when the pane is resized. Outside RStudio and Positron, the picture
#' goes to the current graphics device, such as a window, a file that [grDevices::png()] opens, or
#' a figure of an R Markdown or Quarto document. There, a PNG card needs the png package.
#' @param card A card: the file that a card function drew, an `.svg` or a `.png`, as the
#'   function returns it, or the SVG code that it returns with `file = NULL`.
#' @param where `"viewer"`, the Viewer pane, or `"plots"`, the Plots pane.
#' @return `card`, invisibly.
#' @seealso [plot_stats_card()], [plot_contributions_card()], [plot_activity_card()],
#'   [plot_visitors_card()], [plot_actions_card()] and [plot_code_card()] draw the cards.
#' @export
#' @examples
#' card <- plot_stats_card(stats = get_example_stats(), file = NULL)
#' view_card(card = card, where = "plots")
#' if (interactive()) view_card(card = card)
#'
#' \dontrun{
#' # the file that a card function saved, as it returns it
#' file <- plot_code_card(stats = get_example_stats(), file = "rghcard-code.svg", theme = "light")
#' view_card(card = file)
#' view_card(card = file, where = "plots")
#' # a PNG card, which the Plots pane shows through the png package
#' file <- plot_stats_card(stats = get_example_stats(), file = "rghcard-stats.png")
#' view_card(card = file, where = "plots")
#' }
view_card <- function(card, where = c("viewer", "plots")) {
  where <- match.arg(where)
  source <- card_source(card)
  if (where == "viewer") {
    viewer <- getOption("viewer", utils::browseURL)
    viewer(card_page(source))
  } else {
    card_plot(source)
  }
  invisible(card)
}
##########################################################################################
# THE CARD TO VIEW
##########################################################################################
#' @title The SVG code or the PNG file of a card
#' @description Checks what [view_card()] is given and reads it: the SVG code of a card, or the
#' file of one, an SVG, whose code it reads, or a PNG.
#' @inheritParams view_card
#' @return A list of `svg`, the SVG code, and `png`, the PNG file: one of them is `NULL`.
#' @keywords internal
#' @examples
#' str(rghcard:::card_source(card = plot_stats_card(stats = get_example_stats(), file = NULL)))
card_source <- function(card) {
  if (!is.character(card) || length(card) != 1 || is.na(card)) {
    stop("`card` must be a card: the file that a card function drew, or its SVG code.",
         call. = FALSE)
  }
  if (grepl("<svg", card, fixed = TRUE)) return(list(svg = card, png = NULL))
  if (!grepl("\\.(svg|png)$", card, ignore.case = TRUE)) {
    stop("`card` must be an .svg or a .png file, or the SVG code of a card.", call. = FALSE)
  }
  if (!file.exists(card)) stop("There is no card at ", card, ".", call. = FALSE)
  if (grepl("\\.png$", card, ignore.case = TRUE)) return(list(svg = NULL, png = card))
  list(svg = paste(readLines(card, warn = FALSE, encoding = "UTF-8"), collapse = "\n"), png = NULL)
}
##########################################################################################
# A WEB PAGE OF THE CARD
##########################################################################################
#' @title A web page that shows a card
#' @description Writes the page that [view_card()] shows in the Viewer. An SVG card goes into the
#' page itself, so that each column and bar tells its value when you point at it. A PNG card goes
#' next to the page, which shows it at half its width in pixels, the width of the card, since the
#' card functions draw a PNG with twice as many pixels. Either shrinks to fit a narrower pane.
#' @details The page goes into a new folder of the temporary folder of R, the only place the
#' Viewer of RStudio shows pages from.
#' @param source The card, as [card_source()] returns it.
#' @return The page, `index.html`, with its full path.
#' @keywords internal
#' @examples
#' svg <- plot_stats_card(stats = get_example_stats(), file = NULL)
#' page <- rghcard:::card_page(source = rghcard:::card_source(card = svg))
#' page
#' # the page in the Viewer pane
#' if (interactive()) getOption("viewer", utils::browseURL)(page)
card_page <- function(source) {
  dir <- tempfile("rghcard-")
  dir.create(dir)
  if (is.null(source$svg)) {
    file.copy(source$png, file.path(dir, "card.png"))
    title <- esc(basename(source$png))
    body <- sprintf('<img src="card.png" width="%d" alt="%s">',
                    png_width(source$png) %/% 2, title)
  } else {
    # the root element says what the card shows, such as "GitHub statistics of example-user"
    label <- regmatches(source$svg, regexec('aria-label="([^"]*)"', source$svg))[[1]][2]
    title <- if (is.na(label)) "rghcard" else label
    body <- source$svg
  }
  page <- file.path(dir, "index.html")
  writeLines(enc2utf8(c(
    "<!DOCTYPE html>",
    "<html lang=\"en\">",
    "<head>",
    "<meta charset=\"utf-8\">",
    paste0("<title>", title, "</title>"),
    "<style>svg, img { display: block; max-width: 100%; height: auto; }</style>",
    "</head>",
    "<body>",
    body,
    "</body>",
    "</html>"
  )), page, useBytes = TRUE)
  normalizePath(page)
}
##########################################################################################
# THE WIDTH OF A PNG
##########################################################################################
#' @title The width of a PNG file
#' @description Reads the width of a PNG in pixels from the start of the file, where every PNG
#' keeps it: bytes 17 to 20, after the signature of the format and the length and the name of its
#' first chunk, `IHDR`.
#' @param file A PNG file.
#' @return The width in pixels.
#' @keywords internal
#' @examples
#' \dontrun{
#' # a card saved as a PNG file
#' file <- plot_stats_card(stats = get_example_stats(), file = "rghcard-stats.png")
#' rghcard:::png_width(file = file)   # twice the width of the card
#' view_card(card = file, where = "plots")
#' }
png_width <- function(file) {
  header <- readBin(file, "raw", 24)
  sum(as.numeric(header[17:20]) * 256^(3:0))
}
##########################################################################################
# A PICTURE OF THE CARD
##########################################################################################
#' @title Draw a card on the graphics device
#' @description Draws a card as a picture on the current graphics device, such as the Plots pane,
#' as large as the device allows: a grob of class `rghcard_card`, whose picture
#' [makeContent.rghcard_card()] makes to the size of the device. A PNG card is read through the
#' png package.
#' @param source The card, as [card_source()] returns it.
#' @return `NULL`, invisibly.
#' @keywords internal
#' @examples
#' svg <- plot_stats_card(stats = get_example_stats(), file = NULL)
#' rghcard:::card_plot(source = rghcard:::card_source(card = svg))
card_plot <- function(source) {
  picture <- NULL
  if (is.null(source$svg)) {
    if (!requireNamespace("png", quietly = TRUE)) {
      stop("A PNG card needs the png package in the Plots pane: install.packages(\"png\"), or ",
           "draw the card as an SVG.", call. = FALSE)
    }
    picture <- png::readPNG(source$png, native = TRUE)
  }
  grid::grid.newpage()
  grid::grid.draw(grid::gTree(svg = source$svg, picture = picture, name = "rghcard-card",
                              cl = "rghcard_card"))
  invisible()
}
##########################################################################################
# THE PICTURE AT THE SIZE OF THE DEVICE
##########################################################################################
#' @title Make the picture of a card to the size of the device
#' @description Makes the picture of a card each time grid draws it, so again when the Plots pane
#' is resized. An SVG card is drawn through rsvg at twice the size in pixels that it takes on the
#' device, so that it stays sharp, and keeps its thin lines and small text when the device shrinks
#' it; a PNG card is shown as it is.
#' @param x The grob that [card_plot()] draws, of class `rghcard_card`: the SVG code of the card
#'   in `svg`, or the picture of a PNG card in `picture`.
#' @return `x`, with the picture as its child, as large as the device allows.
#' @keywords internal
#' @exportS3Method grid::makeContent
#' @examples
#' card <- grid::gTree(svg = plot_stats_card(stats = get_example_stats(), file = NULL),
#'                     picture = NULL, cl = "rghcard_card")
#' grid::grid.newpage()
#' grid::grid.draw(card)   # grid calls makeContent() as it draws the card
makeContent.rghcard_card <- function(x) {
  picture <- x$picture
  if (is.null(picture)) {
    # the inches that the card takes, as wide as the device lets it, and the pixels in an inch
    size <- svg_size(x$svg)
    space <- c(grid::convertWidth(grid::unit(1, "npc"), "inches", valueOnly = TRUE),
               grid::convertHeight(grid::unit(1, "npc"), "inches", valueOnly = TRUE))
    inches <- min(space[1], space[2] * size[1] / size[2])
    ppi <- grDevices::dev.size("px")[1] / grDevices::dev.size("in")[1]
    pixels <- min(max(round(2 * inches * ppi), 16), 4000)
    picture <- rsvg::rsvg_nativeraster(charToRaw(enc2utf8(x$svg)), width = pixels)
  }
  grid::setChildren(x, grid::gList(grid::rasterGrob(picture)))
}
##########################################################################################
# THE SIZE OF AN SVG
##########################################################################################
#' @title The size of an SVG
#' @description Reads the width and the height of an SVG, in pixels, from its root element.
#' @param svg SVG code.
#' @return The width and the height, two numbers, such as 900 and 490 for the statistics card;
#'   900 and 490 too if the root element lacks them.
#' @keywords internal
#' @examples
#' rghcard:::svg_size(svg = plot_stats_card(stats = get_example_stats(), file = NULL))
svg_size <- function(svg) {
  root <- regmatches(svg, regexpr("<svg[^>]*>", svg))
  size <- suppressWarnings(as.numeric(c(sub('.*\\swidth="([0-9.]+)".*', "\\1", root),
                                        sub('.*\\sheight="([0-9.]+)".*', "\\1", root))))
  if (length(size) != 2 || anyNA(size) || any(size <= 0)) size <- c(900, 490)
  size
}
