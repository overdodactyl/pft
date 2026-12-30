#' @title Compute carbon monoxide diffusion capacity or transfer factor reference values for given demographics
#'
#' @description
#' `pft_diffusion()` computes ATS-compliant upper and lower normal limits
#' for carbon monoxide measured diffusion capacity and European equivalents
#' including DLCO (or TLCO), KCO, and VA.
#'
#' @param data A data frame containing columns for sex ("M","F"),
#'   age (in years, in the range 5-90 per the GLI 2017 spline
#'   tables) and height (in centimeters).
#'   If `data` also contains a `<measure>_measured` column for any of
#'   the active measures (`tlco`, `kco_si`, `va` under SI units;
#'   `dlco`, `kco_tr`, `va` under traditional), the measured value is
#'   used to compute z-score and percent-predicted (see Value).
#'
#' @param SI.units Logical, default `FALSE`. Selects the unit system for
#'   both the reference outputs and any measured inputs (see "Units"
#'   below). `FALSE` (traditional): DLCO in mL/min/mmHg, KCO
#'   (`kco_tr`) in mL/min/mmHg/L, VA in L. `TRUE` (SI): TLCO in
#'   mmol/min/kPa, KCO (`kco_si`) in mmol/min/kPa/L, VA in L.
#'
#' @param sex,age,height Column references for sex (`"M"` / `"F"`), age
#'   (years), and height (**centimetres**). By default `pft_diffusion()`
#'   reads from `sex`, `age`, and `height`. Override via a bare name
#'   (`sex = Sex`), a string (`sex = "Sex"`), or an rlang injection
#'   (`sex = !!my_var`). The user's original column names are preserved
#'   in the output. See "Demographic input columns" for accepted values.
#'
#' @template demographic-columns
#' @templateVar age_range Reference values are computed for ages 5-90; rows outside that range get `NA`.
#' @templateVar race none
#'
#' @return The original data frame with extra columns appended for each
#'   measure:
#'   - `<measure>_pred`: predicted (median) value.
#'   - `<measure>_lln`:  lower limit of normal (5th percentile).
#'   - `<measure>_uln`:  upper limit of normal (95th percentile).
#'   If a `<measure>_measured` column was supplied in `data`, two
#'   additional columns are emitted:
#'   - `<measure>_zscore`:  LMS z-score `((measured/M)^L - 1) / (L*S)`.
#'   - `<measure>_pctpred`: percent predicted `(measured / pred) * 100`.
#'
#' @section Units:
#' The caller selects the unit system with `SI.units`; `pft` does
#' **not** infer the unit system from column names or numeric
#' magnitude, and it does not convert measured values between unit
#' systems. Measured diffusion columns must already be in the selected
#' system:
#'
#' | `SI.units`        | Measured columns read                    | Units                                         |
#' |-------------------|------------------------------------------|-----------------------------------------------|
#' | `FALSE` (default) | `dlco_measured`, `kco_tr_measured`, `va_measured` | mL/min/mmHg, mL/min/mmHg/L, L        |
#' | `TRUE`            | `tlco_measured`, `kco_si_measured`, `va_measured` | mmol/min/kPa, mmol/min/kPa/L, L      |
#'
#' DLCO and TLCO are the same measurement, as are `kco_tr` and
#' `kco_si`: the measured column name is the unit declaration.
#' Measured columns belonging to the other unit system are left
#' untouched and do not produce z-scores (for example, a
#' `dlco_measured` column is ignored when `SI.units = TRUE`). Supplying
#' values in the wrong units under the right column name (for example,
#' SI values in `dlco_measured`) cannot be detected and will produce
#' incorrect z-scores and percent-predicted values.
#'
#' Two classed messages report what was done:
#'
#' * `pft_message_diffusion_units` states which measured DLCO/TLCO and
#'   KCO columns were read and the units they were read as.
#' * `pft_message_diffusion_ignored` is emitted when a measured column
#'   from the other unit system is present and its counterpart for the
#'   selected system is not, naming the column and units expected.
#'
#' Silence either with `suppressMessages(..., classes = )`.
#'
#' @section Applicability (source population):
#' The GLI 2017 source publication describes its TLCO/DLCO reference
#' equations as being for Caucasians: about 85% of the collated data
#' were from Caucasian participants, and the non-Caucasian data were
#' insufficient to derive separate equations (Stanojevic et al. 2017).
#' The race-neutral GLI Global 2022 spirometry equations available in
#' [pft_spirometry()] do **not** make these diffusion equations
#' race-neutral or multi-ethnic. Users should consider whether the
#' source reference population is appropriate for the population under
#' study before interpreting outputs. Ages outside the 5-90 year spline
#' range return `NA` reference values.
#'
#' @references
#' Stanojevic S, Graham BL, Cooper BG, et al. Official ERS technical standards:
#' Global Lung Function Initiative reference values for the carbon monoxide
#' transfer factor for Caucasians. Eur Respir J. 2017;50(3):1700010.
#' \doi{10.1183/13993003.00010-2017}. (Author correction:
#' \doi{10.1183/13993003.50010-2017}, applied here.)
#'
#' @seealso [pft_spirometry()] and [pft_volumes()] for the analogous
#'   reference-value functions. [pft_severity()] grades DLCO impairment
#'   severity from the z-score column produced here. [pft_interpret()]
#'   composes all three reference functions in one call.
#'
#' @examples
#' data <- data.frame(sex=c("M","F"),
#'                    age=c(30,5.1),
#'                    height=c(178,50))
#' pft_diffusion(data)
#'
#' @export
pft_diffusion <- function(data, SI.units = FALSE,
                           sex = sex, age = age, height = height) {

  prep <- pft_normalize_inputs(
    data, requires_race = FALSE,
    sex    = rlang::enquo(sex),
    age    = rlang::enquo(age),
    height = rlang::enquo(height),
    race   = rlang::quo(NULL)
  )
  data <- prep$data
  cols <- prep$cols

  sex_vec    <- data[[cols$sex]]
  age_vec    <- data[[cols$age]]
  height_vec <- data[[cols$height]]
  n <- length(sex_vec)
  n_measures <- 5L

  # Stanojevic 2017 transfer-table column order for males / females.
  male_indices   <- c(1, 3, 5, 7, 9)
  female_indices <- c(2, 4, 6, 8, 10)

  demo_ok <- !is.na(sex_vec) & !is.na(age_vec) & !is.na(height_vec)
  m_rows  <- which(demo_ok & sex_vec == "M")
  f_rows  <- which(demo_ok & sex_vec == "F")

  # Diffusion uses the same covariate form for every measure, so the
  # dispatch helper's `j` argument is unused here.
  fit_group <- function(rows, g, j) {
    if (length(rows) == 0) return(NULL)
    age      <- age_vec[rows]
    log_age  <- log(age)
    log_h    <- log(height_vec[rows])
    sp       <- transfer_splines[[g]]
    si       <- vec_spline_interp(age, sp)
    if (!any(si$valid)) return(NULL)

    keep      <- si$valid
    log_age_v <- log_age[keep]
    log_h_v   <- log_h[keep]

    Mv <- exp(transfer_coeff$Median1[g] +
                transfer_coeff$Median2[g] * log_h_v +
                transfer_coeff$Median3[g] * log_age_v +
                si$Mspline[keep])
    Sv <- exp(transfer_coeff$S1[g] +
                transfer_coeff$S2[g] * log_age_v +
                si$Sspline[keep])
    Lv <- rep(transfer_coeff$L[g], length(log_age_v))
    lims <- lms_limits(Mv, Sv, Lv)

    list(rows = rows[keep], M = Mv, S = Sv, L = Lv,
         lower = lims$lower, upper = lims$upper)
  }

  mat <- lms_matrix_assemble(n, n_measures, m_rows, f_rows,
                              male_indices, female_indices, fit_group)

  # The 5 spline-list columns are TLCO (SI), DLCO (Traditional), KCO_SI,
  # KCO_Tr, VA. Pick the 3 measures that match the requested unit system
  # plus VA (unit-independent).
  if (SI.units) {
    measures  <- c("tlco", "kco_si", "va")
    keep_cols <- c(1, 3, 5)
  } else {
    measures  <- c("dlco", "kco_tr", "va")
    keep_cols <- c(2, 4, 5)
  }

  inform_diffusion_units(colnames(data), SI.units)

  bind_lms_outputs(
    data,
    M = mat$M[, keep_cols, drop = FALSE],
    S = mat$S[, keep_cols, drop = FALSE],
    L = mat$L[, keep_cols, drop = FALSE],
    lower = mat$lower[, keep_cols, drop = FALSE],
    upper = mat$upper[, keep_cols, drop = FALSE],
    measures = measures
  )
}

# Measured diffusion columns whose name declares the unit system, in
# matching order across the two systems. VA is litres in both and so is
# not listed.
DIFFUSION_MEASURED_UNITS <- list(
  traditional = c(dlco_measured   = "mL/min/mmHg",
                  kco_tr_measured = "mL/min/mmHg/L"),
  si          = c(tlco_measured   = "mmol/min/kPa",
                  kco_si_measured = "mmol/min/kPa/L")
)

# Report which measured diffusion columns are read (and as what units)
# and which are ignored because they belong to the other unit system.
# Only reports: units are not detected from the values and nothing is
# converted or renamed. Both messages are classed so they can be muted
# with suppressMessages(..., classes = ).
inform_diffusion_units <- function(data_names, SI.units) {
  active <- DIFFUSION_MEASURED_UNITS[[if (SI.units) "si" else "traditional"]]
  other  <- DIFFUSION_MEASURED_UNITS[[if (SI.units) "traditional" else "si"]]
  flag   <- sprintf("`SI.units = %s`", SI.units)

  read <- names(active) %in% data_names
  if (any(read)) {
    rlang::inform(
      c(
        sprintf(
          "pft_diffusion(): reading %s (%s).",
          paste(sprintf("`%s` as %s", names(active)[read], active[read]),
                collapse = ", "),
          flag
        ),
        i = "Values are used as supplied; units are not detected or converted."
      ),
      class = "pft_message_diffusion_units"
    )
  }

  ignored <- names(other) %in% data_names & !read
  if (any(ignored)) {
    rlang::inform(
      c(
        sprintf(
          "pft_diffusion(): %s ignored under %s.",
          paste(sprintf("`%s`", names(other)[ignored]), collapse = ", "),
          flag
        ),
        i = sprintf(
          "Expected %s.",
          paste(sprintf("`%s` (%s)", names(active)[ignored], active[ignored]),
                collapse = ", ")
        ),
        i = "The measured column name declares the units; see ?pft_diffusion."
      ),
      class = "pft_message_diffusion_ignored"
    )
  }
  invisible(NULL)
}
