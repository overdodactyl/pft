# pft

Compute ATS / ERS-compliant reference values, lower/upper limits of
normal, and interpretive pattern classifications for pulmonary function
tests in R.

## Status

> **Research and education use only.** This package is not a regulated
> medical device. The reference equations it implements come from
> published clinical standards, but the package itself has not been
> validated for diagnostic decision-making. All outputs require
> interpretation by a qualified clinician.

## Implemented standards

Each function implements a specific, dated standard:

| Area | Standard |
|----|----|
| Routine interpretation ([`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md), [`pft_severity()`](https://overdodactyl.github.io/pft/reference/pft_severity.md), [`pft_bdr()`](https://overdodactyl.github.io/pft/reference/pft_bdr.md), [`pft_prism()`](https://overdodactyl.github.io/pft/reference/pft_prism.md), [`pft_change()`](https://overdodactyl.github.io/pft/reference/pft_change.md)) | ERS/ATS 2022 (Stanojevic et al.) |
| Spirometry reference equations | GLI 2012 (Quanjer et al.) or GLI Global 2022 (Bowerman et al.) |
| Static lung-volume reference equations | GLI 2021 (Hall et al.) |
| Diffusion (TLCO/DLCO) reference equations | GLI 2017 (Stanojevic et al.), with the 2020 author correction |
| Spirometry session grade ([`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md)) | Graham et al. 2019 (ATS/ERS), Table 10 |
| Spirometric airflow-limitation grade ([`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md)) | GOLD 2026 report, Figure 2.10 |

ERS/ATS 2022 is the most recent ERS/ATS interpretive standard as of this
release. The predecessor Pellegrino et al. 2005 standard remains
available
([`pft_severity_2005()`](https://overdodactyl.github.io/pft/reference/pft_severity_2005.md),
[`pft_bdr_2005()`](https://overdodactyl.github.io/pft/reference/pft_bdr_2005.md),
and `standard = "2005"` on
[`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md)
/
[`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md))
so users can reclassify or compare across eras. Standards are never
updated silently or by calendar date: any future ERS/ATS, GLI, or GOLD
revision would be introduced in a new, versioned `pft` release (see
[Maintenance and reproducibility](#maintenance-and-reproducibility)).

## Installation

Install the released version from CRAN:

``` r

install.packages("pft")
```

Or the development version from GitHub:

``` r

# install.packages("remotes")
remotes::install_github("overdodactyl/pft")
```

## What it does

`pft` computes reference values and routine interpretation for pulmonary
function tests. Reference values come from the GLI family of equations
(GLI 2012 and GLI Global 2022 spirometry, GLI 2021 static lung volumes,
GLI 2017 TLCO with the 2020 author correction). Interpretive primitives
implement the ERS/ATS 2022 technical standard (Stanojevic et al. 2022)
for pattern classification, severity grading, bronchodilator response,
PRISm, conditional-change z-scores and longitudinal slopes; the
Pellegrino et al. 2005 predecessor standard is retained for
reclassification and cross-standard comparison. The package also
computes the GOLD 2026 spirometric airflow-limitation grade, the Graham
2019 spirometry session grade from maneuvers already judged acceptable,
the Hughes & Pride diffusion category, lung age, GLI 2012 vs GLI Global
2022 reclassification, and ggplot2-based single-patient and cohort
figures.

All outputs describe physiologic patterns and reference-based
comparisons. `pft` does not diagnose disease, does not assess maneuver
acceptability from raw curves, and does not screen measured values for
physiologic plausibility; see
[`vignette("input-format")`](https://overdodactyl.github.io/pft/articles/input-format.md).

### Reference value functions

| Function | Computes | Source standard |
|----|----|----|
| [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md) | FEV1, FVC, FEV1/FVC, FEF25-75, FEF75 | GLI 2012 (Quanjer) or GLI Global 2022 (Bowerman) |
| [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md) | FRC, TLC, RV, RV/TLC, ERV, IC, VC | GLI 2021 static lung volumes (Hall) |
| [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md) | TLCO/DLCO, KCO, VA (SI or traditional units) | GLI 2017 TLCO (Stanojevic, corrected 2020) |

Each reference function emits `<measure>_pred`, `<measure>_lln`,
`<measure>_uln`. If a `<measure>_measured` column is also present,
`<measure>_zscore` and `<measure>_pctpred` are appended automatically.

Spirometry outputs additionally carry a four-digit GLI-year suffix
(e.g. `fev1_pred_2012`, `fev1_pred_2022`) so a single result frame can
hold the GLI 2012 and GLI Global 2022 columns side-by-side, and so the
suffix isn’t ambiguous when the default `year` changes in a future
release. Lung-volume (Hall 2021) and diffusion (GLI 2017) outputs stay
unsuffixed because only one standard currently ships for each — the same
suffixing convention will be adopted there if competing standards
emerge.

### Interpretation functions

| Function | Purpose | Source |
|----|----|----|
| [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md) | One-call research workflow auto-running the reference-value and routine 2022 interpretive stages (see [`?pft_interpret`](https://overdodactyl.github.io/pft/reference/pft_interpret.md) for the exact list; standalone helpers are not run) | Stanojevic 2022 |
| [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md) | Normal / Non-specific / Obstructed / Restricted / Mixed | Stanojevic 2022 Fig 8, Tables 5/8 |
| [`pft_volume_subpattern()`](https://overdodactyl.github.io/pft/reference/pft_volume_subpattern.md) | Six lung-volume sub-patterns (Hyperinflation, Simple/Complex restriction, etc.) | Stanojevic 2022 Fig 10 |
| [`pft_severity()`](https://overdodactyl.github.io/pft/reference/pft_severity.md) | normal / mild / moderate / severe per measure z-score | Stanojevic 2022 |
| [`pft_diffusion_interpret()`](https://overdodactyl.github.io/pft/reference/pft_diffusion_interpret.md) | Parenchymal / Volume loss / Vascular / Mixed / Elevated KCO category | Hughes & Pride 2012 |
| [`pft_bdr()`](https://overdodactyl.github.io/pft/reference/pft_bdr.md) | \>10% of predicted change in FEV1 or FVC | Stanojevic 2022 (BDR section) |
| [`pft_prism()`](https://overdodactyl.github.io/pft/reference/pft_prism.md) | Preserved Ratio Impaired Spirometry flag | Stanojevic 2022 |
| [`pft_change()`](https://overdodactyl.github.io/pft/reference/pft_change.md) | Conditional change z-score for two-point serial measurements | Stanojevic 2022 |
| [`pft_fev1q()`](https://overdodactyl.github.io/pft/reference/pft_fev1q.md) | FEV1Q adult-mortality index | Stanojevic 2022 Box 3 |
| [`pft_dlco_hb_correct()`](https://overdodactyl.github.io/pft/reference/pft_dlco_hb_correct.md) | Hemoglobin correction for DLCO/TLCO | Cotes 1972 / Stanojevic 2017 |
| [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md) | Graham 2019 session grade (A-F) from maneuvers already judged acceptable† | Graham 2019 Table 10 |
| [`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md) | GOLD 2026 spirometric airflow-limitation grade (GOLD 1-4) from post-bronchodilator FEV1 % predicted; does not diagnose COPD | GOLD 2026 Fig 2.10 |
| [`pft_plot()`](https://overdodactyl.github.io/pft/reference/pft_plot.md) | Single-patient z-score lollipop with severity bands | — |
| [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md) | Wide → long pivot; [`broom::tidy`](https://generics.r-lib.org/reference/tidy.html) dispatches to it | — |

†
[`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md)
assumes every value it receives comes from a maneuver that a trained
technologist or reviewer has **already judged acceptable** from the full
flow-volume and volume-time curves. It cannot assess acceptability
(start/end of test, cough, glottic closure, leak, effort, etc.); its
grade supplements, and does not replace, technical review of the
session. FEV1 and FVC, and pre- and post-bronchodilator sets, are graded
separately.

[`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md)
never labels restriction from a low FVC alone: `Restricted` and `Mixed`
both require a measured TLC below its LLN.

Most reference-value and interpretive functions take a data frame and
return a data frame with new columns appended, so they compose with
`dplyr` pipelines. Exceptions:
[`pft_change()`](https://overdodactyl.github.io/pft/reference/pft_change.md),
[`pft_severity()`](https://overdodactyl.github.io/pft/reference/pft_severity.md),
[`pft_severity_2005()`](https://overdodactyl.github.io/pft/reference/pft_severity_2005.md),
[`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md),
[`pft_fev1q()`](https://overdodactyl.github.io/pft/reference/pft_fev1q.md),
and
[`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md)
take vector or paired inputs rather than a data frame, and
[`pft_plot()`](https://overdodactyl.github.io/pft/reference/pft_plot.md)
returns a `ggplot` object.

## Quick start

``` r

library(pft)
library(dplyr)

# Demographics for two patients
patients <- data.frame(
  sex    = c("M", "F"),
  age    = c(45,  60),
  height = c(178, 165),
  race   = c("Caucasian", "AfrAm")
)

# Compute spirometry, lung volume, and diffusion reference values
patients |>
  pft_spirometry(year = 2022) |>
  pft_volumes() |>
  pft_diffusion(SI.units = TRUE)

# Add measured values to also get z-scores and percent predicted
patients$fev1_measured <- c(3.2, 2.1)
patients$fvc_measured  <- c(4.5, 2.8)
pft_spirometry(patients, year = 2022)
# -> adds fev1_pred_2022, fev1_lln_2022, fev1_uln_2022,
#         fev1_zscore_2022, fev1_pctpred_2022, and equivalents for fvc.
```

To classify a patient’s pattern, attach their measured values plus LLNs
and pipe through
[`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md):

``` r

patient <- data.frame(
  fev1 = 2.5,  fev1_lln = 3.0,
  fvc  = 3.8,  fvc_lln  = 3.5,
  fev1fvc = 0.66, fev1fvc_lln = 0.70,
  tlc = 6.2,   tlc_lln = 5.0
)
pft_classify(patient)
#>   fev1 fev1_lln  fvc fvc_lln fev1fvc fev1fvc_lln tlc tlc_lln ats_classification ats_pattern_combination
#> 1  2.5      3.0  3.8     3.5    0.66        0.70 6.2     5.0         Obstructed                    ANAN
```

### End-to-end pipeline

For the canonical “interpret → visualise” workflow on a cohort:

``` r

cohort <- data.frame(
  sex    = c("M", "F"),
  age    = c(45,  60),
  height = c(178, 165),
  race   = c("Caucasian", "AfrAm"),
  fev1_measured = c(3.2, 1.8),
  fvc_measured  = c(4.5, 2.4),
  tlc_measured  = c(7.0, 4.8)
)

result <- pft_interpret(cohort)   # spirometry + volumes + classify + severity
pft_plot(result[1, ])             # per-patient z-score figure
```

## Common workflows

### Cohort analysis with broom-style tidiers

``` r

result <- pft_interpret(cohort)
result |> pft_long()              # one row per (patient, measure)
```

## Reference equations

Reference data is built reproducibly from official ERS / ATS source
documents. The `data-raw/build_*.R` scripts read the published
lookup-table workbooks (or, where unavailable, the equation tables
printed in the article PDFs) and regenerate the package’s internal data.
The source documents are copyrighted and not included in this
repository; obtain them from the publishers if you want to regenerate
the data.

| Package data | Build script | Source |
|----|----|----|
| GLI 2012 spirometry | `data-raw/build_gli_2012.R` | ERS DC1 supplement workbook |
| GLI Global 2022 spirometry | `data-raw/build_gli_2022.R` | ERS supplement workbook |
| GLI 2021 lung volumes | `data-raw/build_gli_2021_volumes.R` | ERS supplement workbook + paper Table 3 |
| GLI 2017 TLCO | `data-raw/build_gli_2017_diffusion.R` | ERS supplement workbooks + paper Table 2 (corrected) |

**Source populations.** The GLI Global 2022 spirometry equations are
race-neutral. The GLI 2021 static lung-volume equations were derived
from participants of European ancestry (7,190 observations, ages 5-80),
with insufficient non-European data for multi-ethnic equations. The GLI
2017 TLCO/DLCO equations are described by their source publication as
being for Caucasians, again because non-Caucasian data were
insufficient. Consider whether each source population is appropriate for
your study population.

**Diffusion units.**
[`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md)
uses traditional units by default (`SI.units = FALSE`: DLCO in
mL/min/mmHg); `SI.units = TRUE` selects SI units (TLCO in mmol/min/kPa).
Measured diffusion columns must already be in the selected unit system;
units are not inferred from numeric magnitude.

The validation tests anchor predicted, LLN, and ULN outputs against
ground truth from the official GLI web calculator at
[gli-calculator.ersnet.org](http://gli-calculator.ersnet.org).

## Citations

To cite `pft` in publications, please use the SoftwareX article:

- **Johnson PW, Helgeson SA.** pft: An R package for reference values
  and interpretation of pulmonary function tests. *SoftwareX.*
  2026;36:103217.
  [doi:10.1016/j.softx.2026.103217](https://doi.org/10.1016/j.softx.2026.103217)

To cite a specific version of the software, use its Zenodo DOI. The
tagged v1.1.0 source release is archived on Zenodo at
[doi:10.5281/zenodo.24944446](https://doi.org/10.5281/zenodo.24944446).
The Zenodo concept DOI
[10.5281/zenodo.21196107](https://doi.org/10.5281/zenodo.21196107) is
version-agnostic and always resolves to the latest archived release. Use
the version-specific DOI when citing a specific version of the software;
use the concept DOI when a version-agnostic reference is preferred.
`citation("pft")` returns the SoftwareX article, the version-specific
Zenodo entry, and the reference standards below.

Reference equations:

- **Quanjer PH, Stanojevic S, Cole TJ, et al.** Multi-ethnic reference
  values for spirometry for the 3-95-yr age range: the global lung
  function 2012 equations. *Eur Respir J.* 2012;40(6):1324-1343.
  [doi:10.1183/09031936.00080312](https://doi.org/10.1183/09031936.00080312)
- **Bowerman C, Bhakta NR, Brazzale D, et al.** A race-neutral approach
  to the interpretation of lung function measurements. *Am J Respir Crit
  Care Med.* 2023;207(6):768-774.
  [doi:10.1164/rccm.202205-0963OC](https://doi.org/10.1164/rccm.202205-0963OC)
- **Hall GL, Filipow N, Ruppel G, et al.** Official ERS technical
  standard: Global Lung Function Initiative reference values for static
  lung volumes in individuals of European ancestry. *Eur Respir J.*
  2021;57(3):2000289.
  [doi:10.1183/13993003.00289-2020](https://doi.org/10.1183/13993003.00289-2020)
- **Stanojevic S, Graham BL, Cooper BG, et al.** Official ERS technical
  standards: Global Lung Function Initiative reference values for the
  carbon monoxide transfer factor for Caucasians. *Eur Respir J.*
  2017;50(3):1700010.
  [doi:10.1183/13993003.00010-2017](https://doi.org/10.1183/13993003.00010-2017)
  (Author correction:
  [doi:10.1183/13993003.50010-2017](https://doi.org/10.1183/13993003.50010-2017))

Pattern interpretation:

- **Stanojevic S, Kaminsky DA, Miller MR, et al.** ERS/ATS technical
  standard on interpretive strategies for routine lung function tests.
  *Eur Respir J.* 2022;60(1):2101499.
  [doi:10.1183/13993003.01499-2021](https://doi.org/10.1183/13993003.01499-2021)
- **Pellegrino R, Viegi G, Brusasco V, et al.** Interpretative
  strategies for lung function tests. *Eur Respir J.*
  2005;26(5):948-968.
  [doi:10.1183/09031936.05.00035205](https://doi.org/10.1183/09031936.05.00035205)

Use `citation("pft")` to retrieve the package and dependent reference
list as a `bibentry` for your own publications.

## Maintenance and reproducibility

- **Small dependency footprint.** `pft` is pure R with two runtime
  imports, `rlang` and `tibble`; everything else is optional.
- **Automated checks.** Every change runs the `testthat` suite and
  `R CMD check` on multiple operating systems and R versions via GitHub
  Actions, with coverage tracked on Codecov. A scheduled weekly run of
  the same checks surfaces upstream dependency changes even between
  releases.
- **Dependency changes.** If an imported dependency changes incompatibly
  or becomes obsolete, it will be updated or replaced while preserving
  the public `pft` API where practical, and the change will ship as a
  new versioned release.
- **Versioned standards.** Guideline and reference-equation updates are
  introduced only in new versioned releases, with tests and
  documentation, and never change the behaviour of an existing release.
- **Archival.** Every release is tagged in git and archived on Zenodo
  under a version-specific DOI, so an analysis can always identify and
  retrieve the exact implementation it used. The `data-raw/` scripts
  regenerate the internal reference tables from the source documents,
  and `renv.lock` records a reproducible development environment.
- **Community.** Issues and contributions are welcome through the public
  GitHub repository (see `CONTRIBUTING.md`).

## License

MIT. See `LICENSE`. The MIT license is a permissive open-source license:
it allows anyone to use, modify, and redistribute the software,
including in other projects, provided the copyright and license notice
are retained. The software is provided without warranty. `LICENSE`
contains the full legal text.

The numerical reference values reproduced inside this package are facts
derived from published statistical models and are not themselves
copyrightable. The source publications are © their respective
publishers; copies are not redistributed with this package.

## Contributing

Bugs, feature requests, and clinical-validation feedback welcome via the
issue tracker. For changes that affect classification logic or reference
equation implementations, please include a citation to the relevant
standards document in the PR description.
