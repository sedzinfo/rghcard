##########################################################################################
# RENAMED FUNCTIONS
##########################################################################################
#' @title Functions renamed after rghcard 0.4.0
#' @description The functions of rghcard are named with a verb first, as [collect_stats()] is, so
#' these were renamed after rghcard 0.4.0. The old names still work, with a warning that gives the
#' new one, and will be removed in a later version:
#'
#' | Old name | New name |
#' |---|---|
#' | `contributions_card()` | [plot_contributions_card()] |
#' | `stats_card()` | [plot_stats_card()] |
#' | `activity_card()` | [plot_activity_card()] |
#' | `visitors_card()` | [plot_visitors_card()] |
#' | `actions_card()` | [plot_actions_card()] |
#' | `code_card()` | [plot_code_card()] |
#' | `example_stats()` | [get_example_stats()] |
#' @param ... The arguments of the new function, which the old one passes on to it.
#' @return What the new function returns.
#' @name rghcard-deprecated
#' @keywords internal
#' @examples
#' # what stats_card(example_stats(), file = NULL) did, with the new names
#' card <- plot_stats_card(get_example_stats(), file = NULL)
NULL

#' @rdname rghcard-deprecated
#' @export
contributions_card <- function(...) {
  .Deprecated("plot_contributions_card", package = "rghcard", old = "contributions_card")
  plot_contributions_card(...)
}

#' @rdname rghcard-deprecated
#' @export
stats_card <- function(...) {
  .Deprecated("plot_stats_card", package = "rghcard", old = "stats_card")
  plot_stats_card(...)
}

#' @rdname rghcard-deprecated
#' @export
activity_card <- function(...) {
  .Deprecated("plot_activity_card", package = "rghcard", old = "activity_card")
  plot_activity_card(...)
}

#' @rdname rghcard-deprecated
#' @export
visitors_card <- function(...) {
  .Deprecated("plot_visitors_card", package = "rghcard", old = "visitors_card")
  plot_visitors_card(...)
}

#' @rdname rghcard-deprecated
#' @export
actions_card <- function(...) {
  .Deprecated("plot_actions_card", package = "rghcard", old = "actions_card")
  plot_actions_card(...)
}

#' @rdname rghcard-deprecated
#' @export
code_card <- function(...) {
  .Deprecated("plot_code_card", package = "rghcard", old = "code_card")
  plot_code_card(...)
}

#' @rdname rghcard-deprecated
#' @export
example_stats <- function(...) {
  .Deprecated("get_example_stats", package = "rghcard", old = "example_stats")
  get_example_stats(...)
}
