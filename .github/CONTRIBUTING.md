# Contributing to rghcard

Thank you for helping. This guide shows how rghcard is put together, where to make a change, and
what a pull request needs. For a bug or an idea, [open an issue](https://github.com/sedzinfo/rghcard/issues)
first; a small fix, such as a typo, can go straight to a pull request.

## How rghcard works

rghcard is an R package and a GitHub Action, and both run the same code:

```
collect_stats()               reads GitHub's REST and GraphQL APIs, always through gh_api()
   │                          and adds to the history: 14 tables, one CSV file each
   ▼
an rghcard_stats object       a list of 14 data frames, described in ?rghcard_stats
   │
   ▼
plot_stats_card() and the     each calls draw_card(), which checks the arguments
other five card functions
   │   card_data()            the numbers of the days the card covers
   │   card_spec()            the heading, key figures, default charts and note of each card
   │   panel_data()           the data of each chart
   ▼
card_svg()                    draws the SVG by hand, with columns_svg(), bars_svg() and ring_svg()
   │
   ▼
an .svg file, a .png through rsvg, or the SVG code, which view_card() shows in R
```

The GitHub Action, `action.yml`, installs R and the rghcard of its own folder, so of its own
version, runs `collect_stats()` and the card functions, and commits the cards and the history to
the profile repository. `use_rghcard_action()` writes the workflow that runs it, from
`inst/workflow/rghcard.yml`.

## Where things are

| Path | What it holds |
|---|---|
| `R/collect.R` | `collect_stats()`, `read_stats()`, `get_example_stats()`, and the help page `?rghcard_stats` |
| `R/utils.R` | `gh_api()` and the other calls to GitHub; the tables of the history (`history_tables`, `history_keys`, `whole_tables`) and the reading, merging and writing of them; the formats of numbers and dates |
| `R/card.R` | the six card functions and everything that draws a card |
| `R/view.R` | `view_card()` |
| `R/action.R` | `use_rghcard_action()` and `generate_card_snippet()` |
| `R/deprecated.R` | the old names of renamed functions, which warn and call the new ones |
| `action.yml` | the GitHub Action |
| `inst/workflow/rghcard.yml` | the workflow that `use_rghcard_action()` writes |
| `inst/extdata/example/` | the made-up statistics of `get_example_stats()`, written by `data-raw/example.R` |
| `inst/extdata/language-colors.csv` | GitHub's colour of each language, written by `data-raw/language-colors.R` |
| `data-raw/figures.R` | the cards of the README, in `man/figures/`, and the preview picture of the website |
| `tests/testthat/` | the tests |
| `vignettes/` | the articles of the [website](https://sedzinfo.github.io/rghcard/) |

## Make a change

### Set up

In a clone of the repository, in R:

```r
install.packages(c("devtools", "pkgdown"))
devtools::install_deps(dependencies = TRUE)
devtools::load_all()
```

On Linux, rsvg needs the librsvg library first, such as `librsvg2-dev` on Ubuntu.

Before a pull request, check the change:

```r
devtools::document()    # the help pages and NAMESPACE, from the roxygen comments
devtools::test()        # the tests
devtools::check()       # R CMD check: 0 errors, 0 warnings and 0 notes
pkgdown::build_site()   # the website, after a change to the documentation or the articles
```

The tests never ask GitHub. Every request goes through `gh_api()`, which the tests replace with
`local_mocked_bindings()`, so call `gh_api()`, `gh_get()` or `gh_all()`, never `gh::gh()`
itself. The tests of `action.yml` run only from the source, with `devtools::test()`, since the
built package leaves the file out.

### Write it as the rest is written

* **Every function has full roxygen documentation**, internal ones too: `@title`, `@description`,
  its parameters, `@return` and `@examples` that run. Internal functions have
  `@keywords internal`, and objects that are not functions, such as `panel_kinds`, `@noRd`. The
  roxygen comments are Markdown.
* **A function's name starts with a verb**, then says what it acts on: `collect_stats()`,
  `plot_stats_card()`, `generate_card_snippet()`. Scripts and workflows call the exported
  functions by name, so a released function keeps its old name as an alias in `R/deprecated.R`,
  which warns and calls the new one, for at least one release.
* Each function comes after a comment banner with its name in capitals, and the comments say why
  the code does what it does.
* British spelling: colour, licence.
* Each change that users would notice gets a bullet in `NEWS.md`, under the development version.

### Keep these promises

* **Histories keep working.** Profile repositories keep their history for years, as CSV files,
  and a new version must read and draw every history that an older one wrote: add columns, but
  never rename or drop one. `read_stats()` fills a column that an older history lacks with `NA`,
  and the cards must cope with it, as they do with the runs collected before rghcard 0.4.0, which
  have no times.
* **No one's name is collected.** The history is usually public, so it never holds who starred,
  visited or cloned a repository. Private repositories and forks stay out unless the user asks
  for them.
* **The cards stay readable.** Their colours come from `card_colors()` and `language_colors()`,
  which keep them apart from the surface of both themes. A card has no `id`, so that two cards can
  share a web page, and every text in it goes through `esc()`.
* **The inputs of the action stay data.** `action.yml` gives its inputs to R in environment
  variables, never written into the code, so that an input cannot change what runs.

## Common changes

### A new chart

A chart is a *panel*, and any card can show any panel. `panel_kinds` lists all of them.

1. Add its name to `panel_kinds`, in `R/card.R`.
2. Add it to `panel_data()`: its title, subtitle, data and type, `"columns"`, `"bars"` or
   `"ring"`. Its data usually comes from what `card_data()` prepares.
3. To make it a default chart of a card, change the `panels` of that card in `card_spec()` and
   the `@param panels` of its function.
4. Add it to the table of all the charts in `vignettes/cards-in-r.Rmd`, which does not build
   while a name of `panel_kinds` is missing from it, and explain it in the article of its card.
5. Test it, in `tests/testthat/test-card.R` or `tests/testthat/test-more-cards.R`.

### A new column or table in the history

1. Add the column to `history_tables`, in `R/utils.R`. A new table also needs its identifying
   columns in `history_keys`, and its name in `whole_tables` when each collection reads it whole.
2. Collect it in `collect_stats()`, in `R/collect.R`.
3. Describe it in `?rghcard_stats`, in `R/collect.R`: a test fails until the help page has every
   column of every table, in order.
4. Add it to the example statistics in `data-raw/example.R` and run the script, then
   `data-raw/figures.R` if the cards change.

### A new card

A card touches more of the package: its function and the function of its key figures in
`R/card.R`, `card_spec()`, the cards of `use_rghcard_action()` and `generate_card_snippet()`,
the inputs of `action.yml`, the README, `data-raw/figures.R` and an article. Open an issue
first, to agree on what it shows.

## Pull requests

* Keep to one change per pull request, with its tests, documentation and NEWS bullet.
* The checks *R-CMD-check* and *Test the action* run on each pull request, the second when the
  action or the package changes; both must pass.
* A change reaches the profiles that use the action only with a release: their workflows run
  `sedzinfo/rghcard@v0`, the latest release of rghcard 0.x.
