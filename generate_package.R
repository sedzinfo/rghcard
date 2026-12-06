##########################################################################################
# DIRECTORIES
##########################################################################################
# R CMD check rghcard
# R CMD Rd2pdf rghcard
# R CMD build rghcard
# .rs.restartR()
library(devtools)
library(roxygen2)
rm(list = ls())
graphics.off()
cat("\014")
##########################################################################################
# FUNCTIONS PACKAGE
##########################################################################################
directory <- dirname(rstudioapi::getActiveDocumentContext()$path)
setwd(directory)
# the example statistics (inst/extdata/example/), then the cards of the README and the preview
# card of the site, drawn from them
# source("data-raw/example.R")
# source("data-raw/figures.R")
document()
if ("rghcard" %in% loadedNamespaces()) unloadNamespace("rghcard") # an old version still loaded would make the reinstalled one look corrupt
if ("rghcard" %in% rownames(installed.packages())) remove.packages("rghcard")
test()
install()
library(rghcard)

pkgdown::build_site(getwd(), lazy = TRUE)
system("R CMD Rd2pdf . --force --no-preview --output=rghcard.pdf")
if (.Platform$OS.type == "windows") shell.exec("rghcard.pdf") else system("evince rghcard.pdf")
system("R CMD build .")

plot_stats_card(get_example_stats(), file.path(tempdir(), "card.png"))
