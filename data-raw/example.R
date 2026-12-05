# The statistics of get_example_stats(): a made-up user, example-user, with eight repositories and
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
                 watchers = c(6, 4, 2, 1, 2, 1, 1, 1), open_issues = c(5, 2, 1, 0, 0, 0, 0, 1),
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
views <- traffic(c(14, 8, 5, 1, 3, 4, 0.5, 1.5), spike = 45)
clones <- traffic(c(20, 9, 8, 1, 2, 6, 0.5, 1), spike = 30)
write(views, "views")
write(clones, "clones")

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
# when each run started and finished: a few seconds after it was made, and minutes later, from a
# spread that draws no random numbers, so that those after it stay as they were
i <- seq_len(nrow(runs))
spread <- ((i * 7919) %% 100) / 100
minutes <- c("R-CMD-check" = 6, "pages build and deployment" = 0.7, "Deploy app" = 2.5)[runs$workflow]
started <- as.POSIXct(runs$created, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC") + 5 + i %% 20
runs$started <- format(started, "%Y-%m-%dT%H:%M:%SZ")
runs$finished <- format(started + round(60 * minutes * (1 + spread)), "%Y-%m-%dT%H:%M:%SZ")
write(data.frame(id = sprintf("%.0f", 12000000000 + i * 137), runs), "actions")

# contributions since joining GitHub on 14 March 2019: more each year, fewer at weekends, with a
# longest streak of 41 days in spring 2025 and a current one of 23 days up to the day before the
# collection, whose own morning has none yet
joined <- as.Date("2019-03-14")
all_days <- seq(joined, today, by = "day")
year <- as.integer(format(all_days, "%Y"))
weekend <- format(all_days, "%u") %in% c("6", "7")
active <- runif(length(all_days)) < (0.06 + 0.08 * (year - 2019)) * ifelse(weekend, 0.4, 1)
runs <- rle(active)                                  # no other streak longer than 20 days
for (i in which(runs$values & runs$lengths > 20)) {
  active[sum(runs$lengths[seq_len(i - 1)]) + 21] <- FALSE
}
longest <- all_days >= as.Date("2025-04-07") & all_days <= as.Date("2025-05-17")
current <- all_days >= today - 23 & all_days <= today - 1
active[longest | current] <- TRUE
active[all_days %in% c(as.Date(c("2025-04-06", "2025-05-18")), today - 24, today)] <- FALSE
count <- ifelse(active, 1 + rpois(length(all_days), 1 + 0.6 * (year - 2019)), 0)
write(data.frame(date = format(all_days), count = count), "contributions")

# the commits among them, per repository and year, a repository of a group among them
owned <- data.frame(owner = "example-user", repo = repo, private = FALSE,
                    language = c("R", "R", "R", "TeX", "R", "HTML", "Shell", "Python"),
                    weight = c(30, 18, 10, 6, 6, 8, 3, 9))
owned <- rbind(owned, data.frame(owner = "rstats-group", repo = "ggextra", private = FALSE,
                                 language = "R", weight = 4))
commits <- do.call(rbind, lapply(sort(unique(year)), function(y) {
  n <- as.vector(stats::rmultinom(1, round(0.6 * sum(count[year == y])), owned$weight))
  data.frame(year = y, owned[c("owner", "repo", "private", "language")], commits = n)[n > 0, ]
}))
write(commits, "commits")
write(data.frame(user = "example-user", updated = format(today), joined = format(joined)), "meta")

# the tables of rghcard 0.4.0, drawn after all the others, so that those stay as they were

# GitHub's 14 days at the collection: the views and clones of the last 14 days, with their
# visitors and cloners, fewer than those of each day added up, since some come back
last14 <- function(df) df[as.Date(df$date) >= today - 14, ]
totals <- function(df) {
  t(vapply(split(last14(df), last14(df)$repo)[repo], function(r) {
    c(sum(r$count), max(max(r$uniques), round(0.6 * sum(r$uniques))))
  }, c(0, 0)))
}
v <- totals(views)
k <- totals(clones)
write(data.frame(fetched = format(today), repo = repo, views = v[, 1], visitors = v[, 2],
                 clones = k[, 1], cloners = k[, 2]), "traffic")

# the sites that sent visitors, and the most viewed pages, in those 14 days
write(data.frame(fetched = format(today),
                 repo = c(rep("tidysurvey", 5), rep("plotkit", 3), rep("shiny-weather", 2),
                          "website", "pyscripts"),
                 referrer = c("google.com", "github.com", "example-user.r-universe.dev",
                              "stackoverflow.com", "fosstodon.org", "google.com", "github.com",
                              "duckduckgo.com", "github.com", "google.com", "google.com",
                              "github.com"),
                 count = c(61, 38, 22, 9, 6, 25, 14, 5, 12, 7, 10, 3),
                 uniques = c(25, 14, 9, 4, 3, 11, 6, 2, 5, 3, 4, 1)), "referrers")
page <- function(repo, path, title, count, uniques) {
  data.frame(fetched = format(today), repo = repo,
             path = paste0("/example-user/", repo, path),
             title = paste0(title, " · example-user/", repo), count = count, uniques = uniques)
}
write(rbind(page("tidysurvey", "", "GitHub", 98, 40),
            page("tidysurvey", "/issues", "Issues", 24, 8),
            page("tidysurvey", "/blob/main/README.md", "README.md", 15, 9),
            page("tidysurvey", "/releases", "Releases", 12, 7),
            page("plotkit", "", "GitHub", 52, 21),
            page("plotkit", "/tree/main/R", "R", 9, 4),
            page("shiny-weather", "", "GitHub", 33, 15),
            page("website", "", "GitHub", 18, 8),
            page("workshop-2026", "", "GitHub", 16, 9)), "pages")

# the bytes of code of each repository in each language, as GitHub counts them
write(data.frame(repo = c("tidysurvey", "tidysurvey", "plotkit", "shiny-weather", "shiny-weather",
                          "shiny-weather", "thesis", "thesis", "workshop-2026", "website", "website",
                          "website", "dotfiles", "dotfiles", "pyscripts"),
                 language = c("R", "C++", "R", "R", "JavaScript", "CSS", "TeX", "R", "R", "HTML",
                              "SCSS", "JavaScript", "Shell", "Vim Script", "Python"),
                 bytes = c(412380, 38212, 161904, 88310, 12455, 4120, 243980, 30544, 55230,
                           61210, 8344, 5102, 9120, 3080, 42167)), "languages")

# the stars of each repository per day, more in the last years
stars <- c(48, 23, 12, 3, 7, 2, 1, 5)
created <- as.Date(c("2021-02-10", "2022-06-01", "2023-03-15", "2020-09-01", "2025-11-20",
                     "2021-05-05", "2019-04-02", "2022-01-12"))
write(do.call(rbind, lapply(seq_along(repo), function(j) {
  span <- as.numeric(today - 1 - created[j])
  at <- as.POSIXct(created[j]) + sort(span * stats::rbeta(stars[j], 2, 1)) * 86400
  per_day <- table(format(at, "%Y-%m-%d", tz = "UTC"))
  data.frame(repo = repo[j], date = names(per_day), count = as.vector(per_day))
})), "stars")

write(data.frame(date = format(today), followers = 87, following = 41), "profile")

# the contributions of each year by type: the commits among them, a few new repositories, and the
# rest pull requests, issues, reviews and private ones
years <- sort(unique(year))
write(do.call(rbind, lapply(seq_along(years), function(j) {
  y <- years[j]
  total <- sum(count[year == y])
  commits_y <- sum(commits$commits[commits$year == y])
  repositories <- min(total - commits_y, c(3, 2, 2, 1, 2, 1, 2, 1)[j])
  rest <- as.vector(stats::rmultinom(1, total - commits_y - repositories, c(0.4, 0.3, 0.2, 0.1)))
  data.frame(year = y, commits = commits_y, issues = rest[2], pull_requests = rest[1],
             reviews = rest[3], repositories = repositories, private = rest[4])
})), "contribution_types")
