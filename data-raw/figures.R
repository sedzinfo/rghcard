# The pictures of the example statistics: the cards of the README (man/figures/), as SVG, and the
# preview card of the pkgdown site (pkgdown/assets/card.png, 1200x630). Run from the root of the
# package, after data-raw/example.R.
devtools::load_all(quiet = TRUE)
stats <- get_example_stats()
draw <- list(contributions = plot_contributions_card, stats = plot_stats_card,
             activity = plot_activity_card, visitors = plot_visitors_card,
             actions = plot_actions_card, code = plot_code_card)
for (card in names(draw)) for (theme in c("dark", "light")) {
  draw[[card]](stats, file.path("man", "figures", paste0(card, "-", theme, ".svg")), theme = theme)
}

# the dark card, centered on GitHub's darkest background, in the 1200x630 of a preview card: a PNG,
# which the sites that show previews read
card <- plot_stats_card(stats, file = NULL, theme = "dark")
scale <- min((1200 - 48) / 900, (630 - 48) / 490)
card <- sub('width="900" height="490"',
            sprintf('x="%.1f" y="%.1f" width="%.1f" height="%.1f"', (1200 - 900 * scale) / 2,
                    (630 - 490 * scale) / 2, 900 * scale, 490 * scale),
            card, fixed = TRUE)
preview <- paste0('<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630">',
                  '<rect width="1200" height="630" fill="#010409"/>', card, "</svg>")
dir.create(file.path("pkgdown", "assets"), recursive = TRUE, showWarnings = FALSE)
rsvg::rsvg_png(charToRaw(enc2utf8(preview)), file.path("pkgdown", "assets", "card.png"),
               width = 1200, height = 630)
