# GitHub's colour of each language, which the language rings of the cards take: the colours of
# GitHub Linguist (https://github.com/github-linguist/linguist), the library with which GitHub
# detects the languages of a repository, under the MIT licence (inst/COPYRIGHTS). Run from the
# root of the package; it writes inst/extdata/language-colors.csv. For a newer release of
# Linguist, change `release` and run it again: a language that the file does not have is drawn
# in grey.
release <- "v9.8.1"
yml <- tempfile(fileext = ".yml")
utils::download.file(paste0("https://raw.githubusercontent.com/github-linguist/linguist/", release,
                            "/lib/linguist/languages.yml"), yml, quiet = TRUE)
languages <- yaml::read_yaml(yml)
color <- vapply(languages, function(l) if (is.character(l$color)) l$color else NA_character_, "")
colors <- data.frame(language = names(color), color = toupper(unname(color)))
colors <- colors[!is.na(colors$color), , drop = FALSE]
colors <- colors[order(tolower(colors$language)), , drop = FALSE]
stopifnot(all(grepl("^#[0-9A-F]{6}$", colors$color)), !anyDuplicated(colors$language))
utils::write.csv(colors, file.path("inst", "extdata", "language-colors.csv"), row.names = FALSE)
