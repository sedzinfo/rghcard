##########################################################################################
# USE THE RGHCARD ACTION
##########################################################################################
#' @title Refresh the cards on your GitHub profile every week
#' @description Writes a GitHub Actions workflow, `.github/workflows/rghcard.yml`, into your profile
#' repository: the repository named after your user name, whose README GitHub shows on your
#' profile. Every week, and whenever you run it from the Actions tab, the workflow runs the
#' rghcard GitHub Action, `sedzinfo/rghcard@v0`, which collects your statistics with
#' [collect_stats()], draws the cards with [stats_card()] and [contributions_card()], and commits
#' them, with the history in `rghcard-data/`, to the repository.
#' @details The workflow needs a token that can read the traffic of your repositories, as the repository
#' secret `RGHCARD_TOKEN`; the steps are printed when the workflow is written. Without it, the
#' statistics card shows the public statistics only. When the token expires or is revoked, the
#' workflow fails with a message saying so: put a new token in the secret.
#'
#' The action installs R and rghcard on GitHub's machine, so the workflow needs no R of yours.
#' `@v0` is the latest release of rghcard 0.x, so a change to the package reaches the cards when
#' it is released, not while it is being made. The README of the package lists the inputs of the
#' action, which the `with` of the workflow can set: the charts and the days of the cards, for
#' example.
#'
#' The cards and the history are public in a public profile repository. Private repositories are
#' left out of both.
#' @param path The profile repository on your computer.
#' @param themes The themes to draw the cards in: `"dark"`, `"light"` or both, as
#'   `rghcard-stats-dark.png`, `rghcard-contributions-dark.png`, `rghcard-stats-light.png` and
#'   `rghcard-contributions-light.png`.
#' @param schedule When to run, as a cron schedule in UTC: by default every Monday at 05:17.
#'   Run it at least once a week, since GitHub keeps the traffic for 14 days.
#' @param overwrite Replace a workflow written before?
#' @return The workflow file, invisibly.
#' @export
#' @examples
#' profile <- tempfile()
#' use_rghcard_action(profile, themes = "dark")
use_rghcard_action <- function(path = ".", themes = c("dark", "light"),
                               schedule = "17 5 * * 1", overwrite = FALSE) {
  themes <- match.arg(themes, several.ok = TRUE)
  file <- file.path(path, ".github", "workflows", "rghcard.yml")
  if (file.exists(file) && !overwrite) {
    stop(file, " exists already: use overwrite = TRUE to replace it.", call. = FALSE)
  }
  # the workflow of the package runs as it is, every Monday for both themes: the schedule and
  # the themes replace those
  workflow <- readLines(system.file("workflow", "rghcard.yml", package = "rghcard", mustWork = TRUE),
                        encoding = "UTF-8")
  workflow <- sub('cron: "[^"]*"', sprintf('cron: "%s"', schedule), workflow)
  workflow <- sub("themes: dark light", paste("themes:", paste(themes, collapse = " ")), workflow,
                  fixed = TRUE)
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  writeLines(workflow, file, useBytes = TRUE)
  # GitHub's form for a fine-grained token, filled in by the link: the name, the one permission
  # the token needs and no expiration, which would otherwise be 30 days. The repositories are
  # chosen on the form, which the link cannot fill in
  token_url <- paste0("https://github.com/settings/personal-access-tokens/new?name=rghcard",
                      "&description=Reads+the+traffic+of+my+repositories+for+the+rghcard+cards",
                      "&expires_in=none&administration=read")
  message(
    "Wrote ", file, ". Next:\n",
    "1. Create a token with this link, which fills in GitHub's form: the name rghcard, the\n",
    "   permission Administration: Read-only (the traffic) and Expiration: none (when the token\n",
    "   expires, the cards stop updating). GitHub adds Metadata: Read-only by itself.\n",
    "   ", token_url, "\n",
    "   Choose Repository access: All repositories, click Generate token and copy the token:\n",
    "   GitHub shows it only once.\n",
    "2. Add it to the profile repository: Settings > Secrets and variables > Actions >\n",
    "   New repository secret, named RGHCARD_TOKEN.\n",
    "3. Commit and push the workflow, then run it once: Actions > rghcard > Run workflow.\n",
    "4. Show the cards in README.md:\n\n", card_snippet(themes)
  )
  invisible(file)
}
##########################################################################################
# CARD SNIPPET
##########################################################################################
#' @title The README code that shows the cards
#' @description The HTML that shows both cards in a README. With both themes, a `<picture>`
#' element shows each reader the cards of their GitHub mode; with one theme, an `<img>` element
#' shows its cards.
#' @param themes `"dark"`, `"light"` or both.
#' @return A character string of HTML.
#' @keywords internal
#' @examples
#' cat(rghcard:::card_snippet(c("dark", "light")))
#' cat(rghcard:::card_snippet("dark"))
card_snippet <- function(themes) {
  cards <- c(contributions = "GitHub contributions", stats = "GitHub statistics")
  code <- vapply(names(cards), function(card) {
    if (length(themes) == 1) {
      return(sprintf('<img alt="%s" src="rghcard-%s-%s.png" width="100%%"/>\n', cards[[card]],
                     card, themes))
    }
    paste0('<picture>\n',
           '  <source media="(prefers-color-scheme: dark)" srcset="rghcard-', card, '-dark.png"/>\n',
           '  <img alt="', cards[[card]], '" src="rghcard-', card, '-light.png" width="100%"/>\n',
           '</picture>\n')
  }, "")
  paste(code, collapse = "")
}
