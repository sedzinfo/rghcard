# rghcard 0.3.0

* The languages, by commits (`"commit_languages"`) and by repositories (`"languages"`), are rings:
  each language in the colour that GitHub gives it, as in the language bar of a repository, with
  a legend of the colour, the name and the share of each, and the total in the middle. A ring has
  five languages at most, and the rest together as "Other". The colours come from GitHub
  Linguist, MIT licence (`inst/COPYRIGHTS`); `data-raw/language-colors.R` updates them.
* The rghcard action reads the contributions with the token of its workflow, which sees the
  profile as others see it. With the token of the user, a fine-grained one that reads only the
  traffic, GitHub left the private contributions out: on a profile that shows them, the card had
  half of them and shorter streaks. `collect_stats()` has a new argument, `contributions_token`,
  for the token of the contributions.
* `use_rghcard_action()` prints a link that fills in GitHub's form for the token: its name, the
  one permission it needs and no expiration, which GitHub would otherwise set to 30 days. The
  README and the Get started article give the same link, and the README says how to create the
  workflow on GitHub's website.

# rghcard 0.2.0

* rghcard is also a GitHub Action, for those who do not use R: `uses: sedzinfo/rghcard@v0` in a
  workflow of the profile repository installs R and rghcard on GitHub's machine, collects the
  statistics, draws both cards and commits them, with their history. Its inputs choose the themes,
  the days and the charts of the cards, private repositories and forks, the folders, and whether
  to commit. The README shows the workflow and the inputs.
* `use_rghcard_action()` writes a workflow that runs the action.

# rghcard 0.1.0

First version.

* `collect_stats()` collects the statistics of the repositories a GitHub user owns: repositories,
  stars, forks, languages, release downloads and GitHub Actions runs, and, with a token of the
  user, page views and clones. It adds them to a history of CSV files, which keeps the traffic
  beyond the 14 days that GitHub keeps. Private repositories and forks are left out unless asked
  for. A token that GitHub refuses, because it expired or was revoked, stops it with a message on
  how to replace it.
* `stats_card()` draws the statistics as a card for a GitHub profile, a PNG or an SVG file, in the
  colours of GitHub's dark or light mode: a row of key figures and up to three charts, from page
  views, clones and GitHub Actions runs per day, the most viewed, cloned and starred repositories,
  and the languages.
* `contributions_card()` draws the contributions of the user, the numbers of the contribution
  graph of their profile, as a card: the contributions since joining GitHub and in the last 12
  months, the commits, the current and longest streaks, the contributions per month, and the
  languages by commits and by repositories. `collect_stats()` collects them from GitHub's GraphQL
  API.
* `use_rghcard_action()` writes a GitHub Actions workflow into a profile repository, which
  installs the latest release of rghcard, collects the statistics, draws both cards and commits
  them every week.
* `read_stats()` reads the history again, and `example_stats()` returns made-up statistics to try
  the cards without a token.
