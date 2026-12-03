# rghcard 0.1.0

First version.

* `collect_stats()` collects the statistics of the repositories a GitHub user owns: repositories,
  stars, forks, languages, release downloads and GitHub Actions runs, and, with a token of the
  user, page views and clones. It adds them to a history of CSV files, which keeps the traffic
  beyond the 14 days that GitHub keeps. Private repositories and forks are left out unless asked
  for.
* `stats_card()` draws the statistics as a card for a GitHub profile, a PNG or an SVG file, in the
  colours of GitHub's dark or light mode: a row of key figures and up to three charts, from page
  views, clones and GitHub Actions runs per day, the most viewed, cloned and starred repositories,
  and the languages.
* `use_rghcard_action()` writes a GitHub Actions workflow into a profile repository, which
  collects the statistics, draws the cards and commits them every week.
* `read_stats()` reads the history again, and `example_stats()` returns made-up statistics to try
  the cards without a token.
