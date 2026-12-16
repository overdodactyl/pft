# S3 class for the output of pft_interpret(). Inherits from tbl_df so it
# behaves like a tibble for downstream wrangling but prints a
# clinician-friendly summary at the REPL.

#
# `demog_cols` records which input columns pft_interpret() resolved as
# the demographics: a named character vector with names "sex", "age",
# "height", "race", each giving the caller's column name (e.g.
# c(age = "ageatvisit", height = "height_cm", ...)). The print method
# reads it for the "Patient:" header. Without it, the header would use
# the canonical column names and could pick up an unrelated column,
# e.g. a height in metres when height = "height_cm" was supplied.
new_pft_result <- function(x, demog_cols = NULL) {
  if (!inherits(x, "tbl_df")) x <- tibble::as_tibble(x)
  class(x) <- c("pft_result", class(x))
  if (!is.null(demog_cols)) attr(x, "pft_demog_cols") <- demog_cols
  x
}

# Demographic column names for the print header: the mapping recorded
# by pft_interpret() when present, else the canonical names.
pft_demog_cols <- function(x) {
  cols <- attr(x, "pft_demog_cols", exact = TRUE)
  if (is.null(cols)) {
    cols <- c(sex = "sex", age = "age", height = "height", race = "race")
  }
  cols
}

#' Print a `pft_result`
#'
#' Prints each patient row of a [pft_interpret()] result as a compact
#' clinical-style block: demographics, a per-measure table (predicted,
#' measured, z-score, severity), and the interpretation (pattern,
#' PRISm, bronchodilator response). Like a tibble, only the first `n`
#' rows are printed, so printing a large cohort is quick.
#'
#' @param x A `pft_result`, as returned by [pft_interpret()].
#' @param n Maximum number of rows to print. Defaults to 10. Use
#'   `n = Inf` to print every row.
#' @param ... Passed on to the default tibble print method when `x` no
#'   longer has any reference-value columns.
#'
#' @return `x`, invisibly.
#'
#' @examples
#' cohort <- data.frame(
#'   sex = rep(c("M", "F"), 10), age = 40 + 1:20, height = 170,
#'   fev1_measured = 2.8, fvc_measured = 3.6
#' )
#' res <- pft_interpret(cohort)
#' res                 # first 10 rows
#' print(res, n = 2)   # first 2 rows
#'
#' @export
print.pft_result <- function(x, n = 10, ...) {
  # The clinical-report format is keyed off `<measure>_pred` columns
  # (print_pft_row() iterates over the measure list and only emits a
  # row when the corresponding `_pred` column is present). If no
  # `_pred` column survives -- because the caller subset / selected to
  # a non-PFT shape, or summarised the frame -- fall back to the
  # standard tibble print so the user sees the columns they kept
  # instead of an empty clinical report.
  has_pred_cols <- any(grepl("_pred(?:_[0-9]+)?$", colnames(x)))
  if (!has_pred_cols) {
    return(NextMethod())
  }
  if (!is.numeric(n) || length(n) != 1 || is.na(n) || n < 1) {
    stop("`n` must be a single number >= 1 (use `n = Inf` for all rows).",
         call. = FALSE)
  }
  if (nrow(x) == 0) {
    cat("<pft_result> (empty)\n")
    return(invisible(x))
  }
  n_rows <- nrow(x)
  n_show <- min(n_rows, floor(n))
  fmt    <- function(k) format(k, big.mark = ",", scientific = FALSE)
  if (n_show < n_rows) {
    cat("<pft_result> showing ", fmt(n_show), " of ", fmt(n_rows),
        " rows\n", sep = "")
  } else {
    cat("<pft_result>\n")
  }
  demog_cols <- pft_demog_cols(x)
  for (i in seq_len(n_show)) {
    if (n_rows > 1) cat("\n--- Row", i, "---\n")
    print_pft_row(x[i, , drop = FALSE], demog_cols)
  }
  if (n_show < n_rows) {
    cat("\n# ... with ", fmt(n_rows - n_show), " more row(s). ",
        "Use `print(x, n = Inf)` to print all rows.\n", sep = "")
  }
  cat("\nUse `as_tibble(x)` or `as.data.frame(x)` for the full output (",
      ncol(x), " columns).\n", sep = "")
  invisible(x)
}

# Render one patient row as a compact clinical-style block. Falls back
# gracefully when some columns are absent.
print_pft_row <- function(row, demog_cols = pft_demog_cols(row)) {
  # Demographic header, read from the columns the caller mapped (see
  # new_pft_result()).
  has <- function(key) demog_cols[[key]] %in% colnames(row)
  val <- function(key) row[[demog_cols[[key]]]]
  hdr_parts <- c()
  if (has("age"))    hdr_parts <- c(hdr_parts, sprintf("%g yo", val("age")))
  if (has("sex"))    hdr_parts <- c(hdr_parts, as.character(val("sex")))
  if (has("height")) hdr_parts <- c(hdr_parts, sprintf("%g cm", val("height")))
  if (has("race"))   hdr_parts <- c(hdr_parts, as.character(val("race")))
  if (length(hdr_parts) > 0) {
    cat("Patient:", paste(hdr_parts, collapse = ", "), "\n\n")
  }

  # Measure rows -------------------------------------------------------
  measure_specs <- list(
    c("fev1",    "FEV1"),
    c("fvc",     "FVC"),
    c("fev1fvc", "FEV1/FVC"),
    c("fef2575", "FEF25-75"),
    c("fef75",   "FEF75"),
    c("frc",     "FRC"),
    c("tlc",     "TLC"),
    c("rv",      "RV"),
    c("rv_tlc",  "RV/TLC"),
    c("erv",     "ERV"),
    c("ic",      "IC"),
    c("vc",      "VC"),
    c("dlco",    "DLCO"),
    c("tlco",    "TLCO"),
    c("kco_si",  "KCO (SI)"),
    c("kco_tr",  "KCO (tr)"),
    c("va",      "VA")
  )
  rows <- list()
  for (spec in measure_specs) {
    key <- spec[1]; label <- spec[2]
    rc <- resolve_measure_cols(key, label, colnames(row))
    if (is.null(rc)) next
    meas_col <- paste0(key, "_measured")
    rows[[length(rows) + 1]] <- c(
      rc$label,
      fmt_num(row[[rc$pred]]),
      if (meas_col %in% colnames(row)) fmt_num(row[[meas_col]]) else "-",
      if (rc$z   %in% colnames(row)) fmt_num(row[[rc$z]])   else "-",
      if (rc$sev %in% colnames(row)) as.character(row[[rc$sev]]) else "-"
    )
  }
  if (length(rows) > 0) {
    m <- do.call(rbind, rows)
    colnames(m) <- c("Measure", "Pred", "Measured", "Z", "Severity")
    print(as.data.frame(m), row.names = FALSE, right = FALSE)
  }

  # Interpretation tail ------------------------------------------------
  if ("ats_classification" %in% colnames(row) && !is.na(row$ats_classification)) {
    cat("\nPattern: ", row$ats_classification,
        if ("ats_pattern_combination" %in% colnames(row)) {
          sprintf(" (%s)", row$ats_pattern_combination)
        } else "",
        "\n", sep = "")
  }
  if ("prism" %in% colnames(row) && !is.na(row$prism)) {
    cat("PRISm: ", row$prism, "\n", sep = "")
  }
  for (m in c("fev1", "fvc", "fev1fvc")) {
    bdr <- paste0(m, "_bdr_significant")
    pct <- paste0(m, "_bdr_pct")
    if (bdr %in% colnames(row) && !is.na(row[[bdr]])) {
      cat(sprintf("BDR %s: %s (%s%% of predicted)\n",
                  toupper(m), row[[bdr]], fmt_num(row[[pct]])))
    }
  }
}

# Resolve the per-measure column-name set used by print_pft_row(). Picks
# the year-suffixed variant if any are present (highest year wins, so
# the printed clinical report tracks the newest equation when both 2012
# and 2022 columns sit side-by-side), else the unsuffixed variant
# (volumes / diffusion). Returns NULL when no matching _pred column
# exists in `cols`. The returned label appends the year in parentheses
# for spirometry so the reader can see which equation was applied.
resolve_measure_cols <- function(key, label, cols) {
  m <- regmatches(cols, regexec(sprintf("^%s_pred_([0-9]+)$", key), cols))
  m <- m[lengths(m) > 0]
  if (length(m) > 0) {
    years <- as.integer(vapply(m, `[`, character(1), 2))
    yr    <- max(years)
    suf   <- paste0("_", yr)
    return(list(
      pred  = paste0(key, "_pred",     suf),
      z     = paste0(key, "_zscore",   suf),
      sev   = paste0(key, "_severity", suf),
      label = sprintf("%s (%d)", label, yr)
    ))
  }
  unsuffixed <- paste0(key, "_pred")
  if (unsuffixed %in% cols) {
    return(list(
      pred  = unsuffixed,
      z     = paste0(key, "_zscore"),
      sev   = paste0(key, "_severity"),
      label = label
    ))
  }
  NULL
}

# Compact numeric formatter that handles NA cleanly.
fmt_num <- function(x) {
  if (is.null(x) || length(x) == 0) return("-")
  if (is.na(x))                     return("NA")
  formatC(x, digits = 3, format = "fg", flag = " ")
}

#' @importFrom tibble as_tibble
#' @export
tibble::as_tibble

#' @export
as_tibble.pft_result <- function(x, ...) {
  class(x) <- setdiff(class(x), "pft_result")
  x
}

#' @export
as.data.frame.pft_result <- function(x, ...) {
  class(x) <- "data.frame"
  x
}

#' @export
summary.pft_result <- function(object, ...) print(object, ...)

#' @export
plot.pft_result <- function(x, ...) pft_plot(x)


# Tidier --------------------------------------------------------------------
# Long-form pivot of a pft_result (or any compatible data frame),
# suitable for `broom::tidy()` dispatch. Works standalone (no `broom`
# dependency).

#' Pivot a `pft_result` to long form
#'
#' Reshapes a wide [pft_interpret()] / [pft_spirometry()] / [pft_volumes()] /
#' [pft_diffusion()] output (one row per patient, one column per measure ×
#' statistic) into long form (one row per `(patient, measure, year)` with
#' columns for each statistic). This is the natural shape for `dplyr` /
#' `ggplot2` faceting, cohort modelling, and `broom`-style downstream
#' workflows.
#'
#' Discovery is keyed off `<measure>_pred` columns; the four-digit GLI
#' year is extracted from the column suffix and recorded in the `year`
#' column. Spirometry outputs from [pft_spirometry()] / [pft_interpret()]
#' always carry a year suffix (`fev1_pred_2012`, `fev1_pred_2022`, ...)
#' and produce a populated `year`; lung-volume (Hall 2021) and
#' diffusion (GLI 2017) outputs are unsuffixed and produce `year = NA`
#' until a competing standard ships and the same suffixing convention
#' is adopted there. Columns whose suffix does not match a recognised
#' statistic are ignored, so other input columns are dropped unless
#' named in `id`.
#'
#' @param x A data frame; typically a `pft_result` but any data frame
#'   with `<measure>_pred[_<year>]` columns works. Named `x` (rather
#'   than `data`) to match the S3 first-argument convention shared with
#'   `print.pft_result`, `plot.pft_result`, and the other `pft_result`
#'   methods.
#' @param id Optional column(s) of `x` to carry into the output, such
#'   as a patient or visit identifier. Accepts a bare name
#'   (`id = mrn`), a string (`id = "mrn"`), several columns
#'   (`id = c(mrn, visit_date)`), or an injected character vector
#'   (`id = !!id_cols`). The columns are placed first, with their
#'   values and types unchanged.
#' @param ... Currently unused; reserved for forward compatibility.
#'
#' @return A tibble with columns `.patient` (integer row position),
#'   `measure`, `year` (character; `NA` for non-suffixed outputs),
#'   `pred`, `lln`, `uln`, `measured`, `zscore`, `pctpred`, and
#'   `severity`, preceded by any `id` columns. Missing statistics fill
#'   with `NA` of the appropriate type.
#'
#' @seealso [pft_interpret()]
#'   to produce the wide-form input.
#'
#' @examples
#' patient <- data.frame(
#'   sex = c("M","F"), age = c(45, 60), height = c(178, 165),
#'   race = "Caucasian",
#'   fev1_measured = c(2.5, 1.8), fvc_measured = c(3.8, 2.4)
#' )
#' result <- pft_interpret(patient)
#' pft_long(result)
#'
#' # Carry identifier columns through
#' patient$mrn   <- c("A001", "A002")
#' patient$visit <- as.Date(c("2026-01-05", "2026-02-10"))
#' result <- pft_interpret(patient)
#' pft_long(result, id = mrn)
#' pft_long(result, id = c(mrn, visit))
#'
#' @export
pft_long <- function(x, id = NULL, ...) {
  if (!is.data.frame(x)) {
    stop("`x` must be a data frame.", call. = FALSE)
  }

  id_cols <- resolve_column_names(rlang::enquo(id), "id")
  missing_id <- setdiff(id_cols, colnames(x))
  if (length(missing_id) > 0) {
    stop(sprintf(
      "pft_long(): `id` column(s) not found in `x`: %s.",
      paste0("'", missing_id, "'", collapse = ", ")
    ), call. = FALSE)
  }
  out_cols <- c(".patient", "measure", "year", "pred", "lln", "uln",
                "measured", "zscore", "pctpred", "severity")
  clash <- intersect(id_cols, out_cols)
  if (length(clash) > 0) {
    stop(sprintf(
      "pft_long(): `id` column(s) clash with output column names: %s.",
      paste0("'", clash, "'", collapse = ", ")
    ), call. = FALSE)
  }
  # Plain list of the id columns, so pft_result / tibble subsetting
  # methods don't get involved and the original types are kept.
  id_vals <- as.list(x)[id_cols]

  empty <- tibble::tibble(
    !!!lapply(id_vals, function(v) v[0]),
    .patient = integer(),
    measure  = character(),
    year     = character(),
    pred     = double(),
    lln      = double(),
    uln      = double(),
    measured = double(),
    zscore   = double(),
    pctpred  = double(),
    severity = character()
  )
  if (nrow(x) == 0) return(empty)

  cols <- colnames(x)
  pred_cols <- grep("_pred(?:_[0-9]+)?$", cols, value = TRUE, perl = TRUE)
  if (length(pred_cols) == 0) return(empty)

  parts <- lapply(pred_cols, function(pcol) {
    m <- regmatches(pcol, regexec("^(.+)_pred(?:_([0-9]+))?$", pcol))[[1]]
    meas     <- m[2]
    year_str <- if (length(m) >= 3) m[3] else ""
    yr       <- if (nzchar(year_str)) year_str else NA_character_
    suf      <- if (!is.na(yr)) paste0("_", yr) else ""

    # Precompute column names and values OUTSIDE the tibble() call so the
    # tibble data mask cannot shadow `meas` / `yr` with the column being
    # built (which would recycle them to length nrow(x) and break the
    # %in% lookup).
    col_or_na <- function(name, type = "numeric") {
      if (name %in% cols) return(x[[name]])
      if (type == "character") rep(NA_character_, nrow(x)) else rep(NA_real_, nrow(x))
    }
    pred_vals     <- as.numeric(col_or_na(paste0(meas, "_pred",     suf)))
    lln_vals      <- as.numeric(col_or_na(paste0(meas, "_lln",      suf)))
    uln_vals      <- as.numeric(col_or_na(paste0(meas, "_uln",      suf)))
    measured_vals <- as.numeric(col_or_na(paste0(meas, "_measured")))
    zscore_vals   <- as.numeric(col_or_na(paste0(meas, "_zscore",   suf)))
    pctpred_vals  <- as.numeric(col_or_na(paste0(meas, "_pctpred",  suf)))
    severity_vals <- as.character(col_or_na(paste0(meas, "_severity", suf), "character"))

    tibble::tibble(
      !!!id_vals,
      .patient = seq_len(nrow(x)),
      measure  = meas,
      year     = yr,
      pred     = pred_vals,
      lln      = lln_vals,
      uln      = uln_vals,
      measured = measured_vals,
      zscore   = zscore_vals,
      pctpred  = pctpred_vals,
      severity = severity_vals
    )
  })

  do.call(rbind, parts)
}


# broom S3 method. Dispatches only when broom is installed; the
# underlying pft_long() is always available regardless. Roxygen emits
# S3method(broom::tidy, pft_result) into NAMESPACE.

#' @exportS3Method broom::tidy pft_result
tidy.pft_result <- function(x, ...) pft_long(x, ...)


# dplyr S3 method. Called by dplyr verbs (filter, mutate, select,
# summarise, count, ...) to decide what class the result should
# carry. Keep the pft_result class only when the column shape still
# looks like a pft_interpret() output (presence of `_pred` or
# `_zscore` columns); otherwise demote to a plain tibble so that
# print.pft_result doesn't try to render a non-PFT shape as a
# clinical report. Registered conditionally so the package does not
# hard-depend on dplyr.

#' @exportS3Method dplyr::dplyr_reconstruct pft_result
dplyr_reconstruct.pft_result <- function(data, template) {
  class(data) <- setdiff(class(data), "pft_result")
  has_pft_cols <- any(grepl("_pred(?:_[0-9]+)?$", colnames(data))) ||
                  any(grepl("_zscore(?:_[0-9]+)?$", colnames(data)))
  if (has_pft_cols) {
    return(new_pft_result(data, attr(template, "pft_demog_cols", exact = TRUE)))
  }
  # Demote to a plain tibble. Some dplyr verbs (summarise, count) hand
  # us a bare data.frame here -- normalise so the caller still gets a
  # tibble.
  if (!inherits(data, "tbl_df")) data <- tibble::as_tibble(data)
  data
}
