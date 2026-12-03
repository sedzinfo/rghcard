test_that("numbers are compact", {
  expect_equal(fmt_compact(c(0, 7, 999, 1000, 1284, 12900, 999960, 4.2e6)),
               c("0", "7", "999", "1K", "1.3K", "12.9K", "1M", "4.2M"))
  expect_equal(fmt_compact(NA), "–")
})

test_that("axis ticks are in full under 10,000 and compact from there", {
  expect_equal(fmt_axis(c(0, 2500, 5000)), c("0", "2,500", "5,000"))
  expect_equal(fmt_axis(c(0, 10000, 20000)), c("0", "10K", "20K"))
})

test_that("dates are in English whatever the locale", {
  expect_equal(fmt_day(as.Date("2026-12-03")), "3 Dec")
  expect_equal(fmt_range(as.Date("2026-11-20"), as.Date("2026-12-03")), "20 Nov – 3 Dec 2026")
  expect_equal(fmt_range(as.Date("2026-12-28"), as.Date("2027-01-03")),
               "28 Dec 2026 – 3 Jan 2027")
  expect_equal(fmt_range(as.Date("2026-12-03"), as.Date("2026-12-03")), "3 Dec 2026")
})

test_that("text is escaped for SVG and cut short to fit", {
  expect_equal(esc("a&b<c>\"d\""), "a&amp;b&lt;c&gt;&quot;d&quot;")
  expect_equal(fit_text("short", 12, 200), "short")
  expect_match(fit_text(strrep("x", 100), 12, 60), "…$")
  expect_lte(text_width(fit_text(strrep("x", 100), 12, 60), 12), 60)
})
