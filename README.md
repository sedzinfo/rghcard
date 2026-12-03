# rghcard: GitHub statistics cards

[Help pages](https://sedzinfo.github.io/rghcard/reference/)

## What it does

Draws two cards for your GitHub profile. The contributions card has your contributions since you joined GitHub and in the last 12 months, your commits, your current and longest streaks of days with contributions, and your languages by commits and by repositories. The statistics card has your repositories and their stars, how many times they were viewed and cloned, the downloads of your releases and your GitHub Actions runs, with charts of the last 30 days.

A GitHub Actions workflow refreshes the cards every week and keeps the history of your page views and clones, which GitHub itself keeps for 14 days only. The cards come in the colours of GitHub's dark and light modes, and your profile shows each reader those of their mode.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/contributions-dark.png">
  <img src="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/contributions-light.png" width="100%" alt="A GitHub contributions card of a made-up user: 4.1K contributions since March 2019, 1.2K in the last 12 months, 2.5K commits, a current streak of 23 days and a longest one of 41 days, with the contributions per month as columns and the languages by commits and by repositories as bars">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/stats-dark.png">
  <img src="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/stats-light.png" width="100%" alt="A GitHub statistics card of a made-up user: 8 public repositories, 101 stars, 1.1K page views and 1.4K clones in the last 30 days, 599 release downloads and 86 GitHub Actions runs, with the page views and clones per day as columns and the five most viewed repositories as bars">
</picture>

## The cards on your GitHub profile

The workflow runs on GitHub, so this needs no R on your computer.

1. **Your profile repository.** GitHub shows on your profile the README of the repository named after your user name, `github.com/<you>/<you>`. If you have none, [create it](https://github.com/new), public, with a README.
2. **The workflow.** Save [rghcard.yml](https://github.com/sedzinfo/rghcard/blob/main/inst/workflow/rghcard.yml) in that repository as `.github/workflows/rghcard.yml`. It installs the latest release of rghcard and runs every Monday at 05:17 UTC; its `cron` line changes when.
3. **A token for the traffic.** GitHub shows the page views and clones of a repository only to those who can push to it, so the workflow needs a token of yours. [Create a fine-grained token](https://github.com/settings/personal-access-tokens/new) with *Repository access: All repositories* and one permission, *Administration: Read-only*, which reads the traffic and can change nothing. Set its *Expiration* far ahead, or to none: when the token expires, the cards stop updating.
4. **The secret.** In the profile repository, *Settings > Secrets and variables > Actions > New repository secret*: name it `RGHCARD_TOKEN` and paste the token.
5. **The first run.** *Actions > rghcard > Run workflow*. A few minutes later the repository has the cards, `rghcard-contributions-dark.png`, `rghcard-contributions-light.png`, `rghcard-stats-dark.png` and `rghcard-stats-light.png`, and their history, the folder `rghcard-data`.
6. **The cards in your README.** Add this to `README.md`, or the half for one card:

   ```html
   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="rghcard-contributions-dark.png"/>
     <img alt="GitHub contributions" src="rghcard-contributions-light.png" width="100%"/>
   </picture>
   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="rghcard-stats-dark.png"/>
     <img alt="GitHub statistics" src="rghcard-stats-light.png" width="100%"/>
   </picture>
   ```

Without the secret, the statistics card shows your public statistics only: stars, forks, languages, release downloads and GitHub Actions runs. When the token expires or is revoked, the workflow fails with a message saying so, and GitHub tells you of the failed run by email: create a new token, or regenerate the old one, and paste it into the secret.

### What becomes public

In a public profile repository, the cards and `rghcard-data/` are public: the page views and clones of each repository per day, the downloads of each release file, your GitHub Actions runs, your contributions per day (which your profile shows anyway) and your commits per repository and year. Private repositories and forks are left out, and so are the commits in them. The sites that send you visitors and your most viewed pages are not collected.

## Installation

To draw cards on your computer, or to set up the workflow from R.

### 1. Install R

Download R from [CRAN](https://cran.r-project.org/), for Windows, macOS or Linux, and run the installer.

### 2. Install RStudio or Positron

An editor makes R easier to use. It is optional, and both are free, from Posit:

- [RStudio Desktop](https://posit.co/download/rstudio-desktop/)
- [Positron](https://positron.posit.co/download.html), which also runs Python

### 3. Install rghcard

Run one of these in RStudio, Positron or the R console. Each one also installs the packages rghcard needs.

#### From R-universe (recommended)

```r
install.packages(
  "rghcard",
  repos = c("https://sedzinfo.r-universe.dev", "https://cloud.r-project.org")
)
```

[R-universe](https://sedzinfo.r-universe.dev/rghcard) builds rghcard from this repository after every change, ready to install on Windows, macOS and Linux, and CRAN provides the packages it needs.

#### From GitHub

```r
install.packages("pak")   # once
pak::pak("sedzinfo/rghcard")
```

#### From the release tarball

The [Latest build](https://github.com/sedzinfo/rghcard/releases/tag/latest) pre-release has the source tarball and the PDF manual, rebuilt from `main` on every change:

```r
install.packages("pak")   # once
pak::pak("url::https://github.com/sedzinfo/rghcard/releases/download/latest/rghcard_0.1.0.tar.gz")
```

#### From a clone of the repository

This repository keeps no files in [Git LFS](https://git-lfs.com), so a plain clone with [Git](https://git-scm.com/downloads) has everything:

```bash
git clone https://github.com/sedzinfo/rghcard.git
```

```r
install.packages("pak")   # once
pak::local_install("path/to/rghcard")
```

## Usage

```r
library(rghcard)

# try it with made-up statistics, without a token
stats_card(example_stats(), "card.png")

# your own statistics: the traffic needs a token of yours, which the gh package finds in the
# GITHUB_PAT environment variable or the git credential store
stats <- collect_stats()                                  # adds to the history in rghcard-data/
contributions_card(stats, "rghcard-contributions.png")
stats_card(stats, "rghcard-stats.png")
stats_card(stats, "rghcard-stats-light.png", theme = "light")

# other charts, another period, an SVG
stats_card(stats, "card.svg", days = 14, panels = c("views", "top_cloned", "languages"))

# the public statistics and the contributions of another user
octocat <- collect_stats(user = "octocat", dir = "octocat-data")
contributions_card(octocat, "octocat.png")

# the workflow, from R: writes .github/workflows/rghcard.yml into your profile repository
use_rghcard_action("path/to/your/profile/repository")
```

The [Get started](https://sedzinfo.github.io/rghcard/articles/rghcard.html) article shows both cards and how to put them on your profile. [The contributions card](https://sedzinfo.github.io/rghcard/articles/contributions-card.html) and [The statistics card](https://sedzinfo.github.io/rghcard/articles/stats-card.html) explain each number and chart, and the [help pages](https://sedzinfo.github.io/rghcard/reference/) every option.

---

[![R-universe](https://sedzinfo.r-universe.dev/rghcard/badges/version)](https://sedzinfo.r-universe.dev/rghcard)
![Stars](https://img.shields.io/github/stars/sedzinfo/rghcard)
![Watchers](https://img.shields.io/github/watchers/sedzinfo/rghcard)
![Repo Size](https://img.shields.io/github/repo-size/sedzinfo/rghcard)
![Open Issues](https://img.shields.io/github/issues/sedzinfo/rghcard)
![Forks](https://img.shields.io/github/forks/sedzinfo/rghcard)
![Last Commit](https://img.shields.io/github/last-commit/sedzinfo/rghcard)
![Contributors](https://img.shields.io/github/contributors/sedzinfo/rghcard)
![License](https://img.shields.io/github/license/sedzinfo/rghcard)
![Workflow Status](https://img.shields.io/github/actions/workflow/status/sedzinfo/rghcard/build-tarball.yml)
![R-CMD-check](https://github.com/sedzinfo/rghcard/actions/workflows/R-CMD-check.yaml/badge.svg)
