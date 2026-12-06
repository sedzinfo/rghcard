##########################################################################################
# USE THE RGHCARD ACTION
##########################################################################################
#' @title Refresh the cards on your GitHub profile every week
#' @description Writes a GitHub Actions workflow, `.github/workflows/rghcard.yml`, into your profile
#' repository: the repository named after your user name, whose README GitHub shows on your
#' profile. Every week, and whenever you run it from the Actions tab, the workflow runs the
#' rghcard GitHub Action, `sedzinfo/rghcard@v0`, which collects your statistics with
#' [collect_stats()], draws the cards with [plot_contributions_card()], [plot_stats_card()],
#' [plot_activity_card()], [plot_visitors_card()], [plot_actions_card()] and [plot_code_card()],
#' and commits them, with the history in `rghcard-data/`, to the repository.
#' @details The workflow needs a token that can read the traffic of your repositories, as the repository
#' secret `RGHCARD_TOKEN`; the steps are printed when the workflow is written, with the code that
#' shows the cards in your README. Without it, the cards show the public statistics only. When
#' the token expires or is revoked, the workflow fails with a message saying so: put a new token
#' in the secret.
#'
#' The action installs R and rghcard on GitHub's machine, so the workflow needs no R of yours.
#' `@v0` is the latest release of rghcard 0.x, so a change to the package reaches the cards when
#' it is released, not while it is being made. The
#' [README of the package](https://github.com/sedzinfo/rghcard#options) lists the inputs of the
#' action, which the `with` of the workflow can set: the charts and the days of the cards, for
#' example.
#'
#' The cards and the history are public in a public profile repository. Private repositories are
#' left out of both.
#' @param path The profile repository on your computer.
#' @param themes The themes to draw the cards in: `"dark"`, `"light"` or both, as
#'   `rghcard-<card>-dark.svg` and `rghcard-<card>-light.svg`, such as `rghcard-stats-dark.svg`.
#' @param cards The cards to draw: `"contributions"`, `"stats"`, `"activity"`, `"visitors"`,
#'   `"actions"` or `"code"`, which [plot_contributions_card()], [plot_stats_card()] and the
#'   other card functions draw. By default all six, and your README shows those you choose.
#' @param format `"svg"`, `"png"` or both: the format of the cards. A README shows an SVG card
#'   sharp on any screen, in the fonts of GitHub's own pages.
#' @param schedule When to run, as a cron schedule in UTC: by default every Monday at 05:17.
#'   Run it at least once a week, since GitHub keeps the traffic for 14 days.
#' @param overwrite Replace a workflow written before?
#' @return The workflow file, invisibly.
#' @seealso [generate_card_snippet()] gives the README code of the cards again, [collect_stats()]
#'   collects the statistics, as the action does, and [plot_contributions_card()],
#'   [plot_stats_card()], [plot_activity_card()], [plot_visitors_card()], [plot_actions_card()]
#'   and [plot_code_card()] draw the cards in R.
#' @export
#' @examples
#' # the README code that shows the cards, which use_rghcard_action() prints
#' cat(generate_card_snippet(themes = "dark", cards = c("contributions", "stats")))
#'
#' \dontrun{
#' # the workflow saved into your profile repository
#' use_rghcard_action(path = "path/to/your/profile/repository", themes = "dark",
#'                    cards = c("contributions", "stats"))
#' }
use_rghcard_action <- function(path = ".", themes = c("dark", "light"),
                               cards = c("contributions", "stats", "activity", "visitors",
                                         "actions", "code"),
                               format = "svg", schedule = "17 5 * * 1", overwrite = FALSE) {
  themes <- unique(match.arg(themes, several.ok = TRUE))
  cards <- unique(match.arg(cards, several.ok = TRUE))
  format <- unique(match.arg(format, c("svg", "png"), several.ok = TRUE))
  file <- file.path(path, ".github", "workflows", "rghcard.yml")
  if (file.exists(file) && !overwrite) {
    stop(file, " exists already: use overwrite = TRUE to replace it.", call. = FALSE)
  }
  # the workflow of the package runs as it is, every Monday, all six cards in both themes as
  # SVG: the schedule and the themes replace those, and the cards and the format are added below
  # the themes when they are others
  workflow <- readLines(system.file("workflow", "rghcard.yml", package = "rghcard", mustWork = TRUE),
                        encoding = "UTF-8")
  workflow <- sub('cron: "[^"]*"', sprintf('cron: "%s"', schedule), workflow)
  at <- grep("^ +themes: dark light$", workflow)
  indent <- sub("themes: dark light", "", workflow[at], fixed = TRUE)
  inputs <- c(paste("themes:", paste(themes, collapse = " ")),
              if (length(cards) < 6) paste("cards:", paste(cards, collapse = " ")),
              if (!identical(format, "svg")) paste("format:", paste(format, collapse = " ")))
  workflow <- c(workflow[seq_len(at - 1)], paste0(indent, inputs), workflow[-seq_len(at)])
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
    "4. Show the cards in README.md, all of them or those you choose:\n\n",
    generate_card_snippet(themes, cards, format)
  )
  invisible(file)
}
##########################################################################################
# CARD SNIPPET
##########################################################################################
#' @title The README code that shows the cards
#' @description Returns the HTML that shows the cards in the README of your profile repository, one
#' after the other, to copy into it. [use_rghcard_action()] prints it for the cards its workflow
#' draws; `generate_card_snippet()` gives it again, for the cards you choose.
#' @details The code names the cards as the rghcard action draws them, next to the README:
#' `rghcard-<card>-<theme>.<format>`, such as `rghcard-stats-dark.svg`. With both themes, a
#' `<picture>` element shows each reader the card of their GitHub mode, dark or light; with one
#' theme, an `<img>` element shows its card. Cards drawn in both formats are shown as SVG. Each
#' card has a text, such as "GitHub statistics", that screen readers read in its place.
#' @param themes The themes the cards are drawn in: `"dark"`, `"light"` or both.
#' @param cards The cards to show, in the order to show them: `"contributions"`, `"stats"`,
#'   `"activity"`, `"visitors"`, `"actions"` or `"code"`. By default all six.
#' @param format The format the cards are drawn in: `"svg"`, `"png"` or both.
#' @return A character string of HTML, which [cat()] prints as it is.
#' @seealso [use_rghcard_action()] writes the workflow that draws the cards on your profile, and
#'   [plot_contributions_card()], [plot_stats_card()] and the other card functions draw them in R.
#' @export
#' @examples
#' cat(generate_card_snippet())
#' cat(generate_card_snippet(cards = c("contributions", "stats")))
#' cat(generate_card_snippet(themes = "dark", cards = "activity", format = "png"))
generate_card_snippet <- function(themes = c("dark", "light"),
                                  cards = c("contributions", "stats", "activity", "visitors",
                                            "actions", "code"),
                                  format = "svg") {
  themes <- unique(match.arg(themes, several.ok = TRUE))
  cards <- unique(match.arg(cards, several.ok = TRUE))
  format <- unique(match.arg(format, c("svg", "png"), several.ok = TRUE))
  # the alternative text of each card, which screen readers read for it
  alt <- c(contributions = "GitHub contributions", stats = "GitHub statistics",
           activity = "GitHub activity", visitors = "GitHub visitors",
           actions = "GitHub Actions", code = "GitHub code")
  ext <- if ("svg" %in% format) "svg" else "png"
  code <- vapply(cards, function(card) {
    if (length(themes) == 1) {
      return(sprintf('<img alt="%s" src="rghcard-%s-%s.%s" width="100%%"/>\n', alt[[card]], card,
                     themes, ext))
    }
    paste0('<picture>\n',
           '  <source media="(prefers-color-scheme: dark)" srcset="rghcard-', card, '-dark.', ext,
           '"/>\n',
           '  <img alt="', alt[[card]], '" src="rghcard-', card, '-light.', ext,
           '" width="100%"/>\n',
           '</picture>\n')
  }, "")
  paste(code, collapse = "")
}
