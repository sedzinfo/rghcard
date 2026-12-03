# The statistics of example_stats(): a made-up user, example-user, with eight repositories and
# 30 days of traffic, collected on 3 December 2026. Like GitHub's, the traffic ends the day
# before the collection, and the GitHub Actions runs of the day of the collection are a part of
# a day. Run from the root of the package; it writes inst/extdata/example/.
set.seed(2026)
dir <- file.path("inst", "extdata", "example")
unlink(dir, recursive = TRUE)
dir.create(dir, recursive = TRUE, showWarnings = FALSE)
today <- as.Date("2026-12-03")
days <- seq(today - 30, today - 1, by = "day")
n <- length(days)
weekday <- ifelse(format(days, "%u") %in% c("6", "7"), 0.5, 1.15)   # quieter weekends
write <- function(df, name) utils::write.csv(df, file.path(dir, paste0(name, ".csv")), row.names = FALSE)

repo <- c("tidysurvey", "plotkit", "shiny-weather", "thesis", "workshop-2026", "website",
          "dotfiles", "pyscripts")
write(data.frame(date = format(today), repo = repo, private = FALSE, fork = FALSE, archived = FALSE,
                 stars = c(48, 23, 12, 3, 7, 2, 1, 5), forks = c(9, 4, 2, 0, 3, 0, 0, 1),
                 open_issues = c(5, 2, 1, 0, 0, 0, 0, 1),
                 size_mb = c(3.4, 1.2, 0.8, 12.5, 6.1, 2.3, 0.1, 0.4),
                 language = c("R", "R", "R", "TeX", "R", "HTML", "Shell", "Python"),
                 last_push = format(today - c(1, 3, 8, 40, 12, 2, 90, 25))), "repos")

traffic <- function(mean, spike = 0, spike_day = 18) {
  do.call(rbind, lapply(seq_along(repo), function(i) {
    count <- rpois(n, mean[i] * weekday)
    if (i == 1) count[spike_day] <- count[spike_day] + spike   # a release of tidysurvey
    uniques <- ifelse(count > 0, pmax(1, round(count * runif(n, 0.3, 0.7))), 0)
    data.frame(repo = repo[i], date = format(days), count = count, uniques = uniques)
  }))
}
write(traffic(c(14, 8, 5, 1, 3, 4, 0.5, 1.5), spike = 45), "views")
write(traffic(c(20, 9, 8, 1, 2, 6, 0.5, 1), spike = 30), "clones")

write(data.frame(fetched = format(today),
                 repo = c("tidysurvey", "tidysurvey", "plotkit", "shiny-weather"),
                 release = c("v1.2.0", "v1.1.0", "v0.3.0", "v1.0.0"),
                 file = c("tidysurvey_1.2.0.tar.gz", "tidysurvey_1.1.0.tar.gz",
                          "plotkit_0.3.0.tar.gz", "shiny-weather.zip"),
                 downloads = c(312, 188, 85, 14)), "releases")

runs <- do.call(rbind, lapply(seq_along(days), function(j) {
  rate <- c(tidysurvey = 1.6, plotkit = 0.8, website = 0.6, "shiny-weather" = 0.3) * weekday[j]
  count <- rpois(length(rate), rate)
  if (!sum(count)) return(NULL)
  data.frame(repo = rep(names(rate), count),
             workflow = rep(c("R-CMD-check", "R-CMD-check", "pages build and deployment",
                              "Deploy app"), count),
             event = "push",
             conclusion = sample(c("success", "failure"), sum(count), TRUE, prob = c(0.9, 0.1)),
             created = sprintf("%sT%02d:%02d:00Z", format(days[j]), sample(7:22, sum(count), TRUE),
                               sample(0:59, sum(count), TRUE)))
}))
# a run on the morning of the collection, which the card leaves out with the rest of that day
runs <- rbind(runs, data.frame(repo = "tidysurvey", workflow = "R-CMD-check", event = "schedule",
                               conclusion = "success", created = paste0(format(today), "T03:40:00Z")))
runs <- runs[order(runs$created), ]
write(data.frame(id = sprintf("%.0f", 12000000000 + seq_len(nrow(runs)) * 137), runs), "actions")
write(data.frame(user = "example-user", updated = format(today)), "meta")
