#' @section Demographic input columns:
#' Read from the columns named by the <%= if (race != "none") "`sex`, `age`, `height`, and `race`" else "`sex`, `age`, and `height`" %>
#' arguments (by default the columns with those names). Values must
#' already be in the units below. `pft` does not detect or convert
#' units.
#'
#' - `sex` (character): `"M"` or `"F"`. Case and whitespace variants,
#'   and `"male"` / `"man"` / `"boy"` / `"female"` / `"woman"` /
#'   `"girl"`, are normalised to `"M"` / `"F"` with a warning.
#'   Unrecognised values become `NA`, with a warning.
#' - `age` (numeric): years; decimals allowed. <%= age_range %>
#' - `height` (numeric): **centimetres**.<%= if (race != "none") paste0("\n#' - `race` (character): ", race, " One of `\"Caucasian\"`, `\"AfrAm\"`,\n#'   `\"NEAsia\"`, `\"SEAsia\"`, `\"Other/mixed\"`. Case variants and common\n#'   synonyms (e.g. `\"white\"`, `\"black\"`, `\"other\"`, `\"mixed\"`) are\n#'   normalised with a warning. A bare `\"Asian\"` is not accepted, because\n#'   GLI 2012 has separate North-East and South-East Asian equations: use\n#'   `\"NEAsia\"` or `\"SEAsia\"`. Unrecognised values become `NA`, with a\n#'   warning.") else "" %>
#'
#' Rows with `NA` in a demographic column get `NA` reference values.
#' A height entered in metres or inches is not caught: it produces
#' near-zero or otherwise meaningless reference values with no error.
#' `pft` does not screen inputs for physiologic plausibility.
#'
#' See `vignette("input-format")` for the full input specification,
#' including units for the `<measure>_measured` columns.
