# rghcard: GitHub statistics cards

[Help pages](https://sedzinfo.github.io/rghcard/reference/)

## What it does

Draws two cards for your GitHub profile. The contributions card has your contributions since you joined GitHub and in the last 12 months, your commits, your current and longest streaks of days with contributions, and your languages by commits and by repositories. The statistics card has your repositories and their stars, how many times they were viewed and cloned, the downloads of your releases and your GitHub Actions runs, with charts of the last 30 days.

rghcard is also a GitHub Action: a workflow in your profile repository refreshes the cards every week and keeps the history of your page views and clones, which GitHub itself keeps for 14 days only. The cards come in the colours of GitHub's dark and light modes, and your profile shows each reader those of their mode.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/contributions-dark.png">
  <img src="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/contributions-light.png" width="100%" alt="A GitHub contributions card of a made-up user: 4.1K contributions since March 2019, 1.2K in the last 12 months, 2.5K commits, a current streak of 23 days and a longest one of 41 days, with the contributions per month as columns, and the languages by commits and by repositories as two rings in GitHub's colours of the languages, each with a legend of their shares">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/stats-dark.png">
  <img src="https://raw.githubusercontent.com/sedzinfo/rghcard/main/man/figures/stats-light.png" width="100%" alt="A GitHub statistics card of a made-up user: 8 public repositories, 101 stars, 1.1K page views and 1.4K clones in the last 30 days, 599 release downloads and 86 GitHub Actions runs, with the page views and clones per day as columns and the five most viewed repositories as bars">
</picture>

## The cards on your GitHub profile

The workflow runs the rghcard action on GitHub, so this needs no R on your computer.

1. **Your profile repository.** GitHub shows on your profile the README of the repository named after your user name, `github.com/<you>/<you>`. If you have none, [create it](https://github.com/new), public, with a README.
2. **The workflow.** In that repository, click *Add file > Create new file*, name the file `.github/workflows/rghcard.yml` (typing the slashes makes the folders), paste this, and click *Commit changes*:

   ```yaml
   name: rghcard

   on:
     schedule:
       - cron: "17 5 * * 1"   # every Monday at 05:17 UTC
     workflow_dispatch:       # and when you run it from the Actions tab

   permissions:
     contents: write          # to commit the cards and their history

   jobs:
     cards:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v7
         - uses: sedzinfo/rghcard@v0
           with:
             token: ${{ secrets.RGHCARD_TOKEN }}
   ```

   The action installs R and rghcard on GitHub's machine, collects your statistics, draws the cards and commits them, with their history. `@v0` is the latest release of rghcard 0.x. Keep the `cron` line at least weekly, since GitHub keeps the traffic for 14 days. In R, `use_rghcard_action()` writes this workflow for you.
3. **A token for the traffic.** GitHub shows the page views and clones of a repository only to those who can push to it, so the workflow needs a token of yours. [This link](https://github.com/settings/personal-access-tokens/new?name=rghcard&description=Reads+the+traffic+of+my+repositories+for+the+rghcard+cards&expires_in=none&administration=read) opens GitHub's form for a fine-grained token, filled in: the name `rghcard`, one permission, *Administration: Read-only*, which reads the traffic and can change nothing, and *Expiration: none*, since the cards stop updating when the token expires. GitHub adds *Metadata: Read-only*, which every token has, by itself. Choose *Repository access: All repositories*, click *Generate token* and copy the token: GitHub shows it only once.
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

### Options

The inputs of the action, under `with:`, change the cards:

| Input | Default | What it does |
|-----|-----|---------------|
| `token` | the workflow's own token | A token of yours that can read the traffic of your repositories, from a secret. The workflow's own token cannot, so without yours the cards show your public statistics only. |
| `themes` | `dark light` | The themes of the cards: `dark`, `light` or both. |
| `days` | `30` | The days of the statistics card, whose page views, clones and runs are those of the last 30 days. |
| `stats-panels` | | The charts of the statistics card, one to three, such as `views clones top_starred`. [The statistics card](https://sedzinfo.github.io/rghcard/articles/stats-card.html#the-charts) lists them all. Empty for the default charts. |
| `contributions-panels` | | The charts of the contributions card, chosen in the same way. Empty for the default charts. |
| `include-private` | `false` | Include private repositories, and the commits in them? In a public repository, their names and numbers then become public. |
| `include-forks` | `false` | Include forks, and the commits in them? |
| `cards-dir` | `.` | The folder of the cards. |
| `data-dir` | `rghcard-data` | The folder of the history. |
| `commit` | `true` | Commit and push the cards and the history? With `false`, they are only drawn, for a later step. |
| `commit-message` | `Update the GitHub statistics cards` | The message of the commit. |

For example, dark cards only, of the last 14 days, with other charts:

```yaml
      - uses: sedzinfo/rghcard@v0
        with:
          token: ${{ secrets.RGHCARD_TOKEN }}
          themes: dark
          days: 14
          stats-panels: views clones top_starred
```

With one theme, show each card with an `<img>` alone, such as `<img alt="GitHub statistics" src="rghcard-stats-dark.png" width="100%"/>`: there is no card of the other mode for `<picture>` to choose.

### What becomes public

In a public profile repository, the cards and `rghcard-data/` are public: the page views and clones of each repository per day, the downloads of each release file, your GitHub Actions runs, your contributions per day (which your profile shows anyway) and your commits per repository and year. Private repositories and forks are left out, and so are the commits in them, unless `include-private` or `include-forks` brings them in. The sites that send you visitors and your most viewed pages are not collected.

## Installation

Only for using rghcard in R: to draw cards on your computer, or to set up the workflow from R. [The cards on your GitHub profile](#the-cards-on-your-github-profile) need none of this.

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
pak::pak("url::https://github.com/sedzinfo/rghcard/releases/download/latest/rghcard_0.3.0.tar.gz")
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
