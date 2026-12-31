# Changelog

## pft (development version)

- [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)
  gains an `id` argument to carry one or more input columns (e.g. a
  patient or visit identifier) into the long output, alongside
  `.patient` ([\#12](https://github.com/overdodactyl/pft/issues/12)).

- [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md)
  (and so
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md))
  now reports which measured diffusion columns it read and in what
  units, and reports a measured column from the other unit system that
  was ignored (e.g. `dlco_measured` under `SI.units = TRUE`), naming the
  column and units expected. Both are classed messages
  (`pft_message_diffusion_units`, `pft_message_diffusion_ignored`);
  computed values are unchanged and units are still not detected or
  converted ([\#14](https://github.com/overdodactyl/pft/issues/14)).

## pft 1.1.0

Minor release with one behaviour change: a bare `"Asian"` race value is
no longer mapped to a GLI 2012 group, which changes results for affected
rows under `year = 2012`. All other computed outputs are unchanged from
1.0.5.

### Behaviour changes

- A bare `"Asian"` race value (any case) is no longer mapped to
  `"NEAsia"`. GLI 2012 has separate North-East and South-East Asian
  equations, and pft does not guess which one a caller means. Such rows
  now get `NA` race, and therefore `NA` GLI 2012 reference values, with
  a warning. Recode them explicitly to `"NEAsia"` or `"SEAsia"`. Only
  `year = 2012` is affected; GLI Global 2022 ignores race. Explicit
  spellings such as `"north east asian"` and `"south east asian"` still
  map.

### Improvements

- [`print.pft_result()`](https://overdodactyl.github.io/pft/reference/print.pft_result.md)
  now prints at most the first 10 rows, like a tibble, followed by a
  note giving the number of remaining rows. Previously it printed every
  row, which was slow and unreadable for large cohorts. Use
  `print(x, n = )` to change the limit, or `print(x, n = Inf)` to print
  all rows. The print method has a new help page,
  [`?print.pft_result`](https://overdodactyl.github.io/pft/reference/print.pft_result.md).

- Input-normalization warning: corrected sex and race values are now
  reported with what they became, e.g.
  `'Other/Mixed'->'Other/mixed' (n=5)`; previously race corrections
  listed only the original values. The unrecognised-race line also lists
  the accepted race values.

### Documentation and citation

- `citation("pft")` now lists the SoftwareX article (Johnson & Helgeson,
  2026,
  [doi:10.1016/j.softx.2026.103217](https://doi.org/10.1016/j.softx.2026.103217))
  as the preferred citation, followed by the version-specific Zenodo
  archive entry. The DESCRIPTION also cites the article.

- `citation("pft")`: the Zenodo software entry now uses the release year
  instead of the year in which the citation is generated.

- [`?pft_quality`](https://overdodactyl.github.io/pft/reference/pft_quality.md):
  the paragraph explaining that Table 10 grade `U` is reported as `"F"`
  was missing from the rendered help page (a line starting with `>=` was
  parsed as a Markdown block quote and dropped). It now renders.

## pft 1.0.5

Patch release addressing user feedback. Computed outputs and public
function signatures are unchanged from 1.0.4. The only behaviour change
is a new message from
[`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
when it skips reference values.

- Documentation:
  [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md),
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md),
  and
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  gain a “Demographic input columns” help section. It lists units
  (height in centimetres, age in years), accepted and auto-normalised
  sex / race values, each function’s age range, and the fact that a
  height in metres gives near-zero reference values without an error.
  The `sex` / `age` / `height` parameter descriptions now state units
  directly. Previously this information was only in
  [`vignette("input-format")`](https://overdodactyl.github.io/pft/articles/input-format.md).
  That vignette also no longer says
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  errors on missing demographics: it skips them with a message.

- [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md):
  if the sex / age / height columns can’t all be found, a message now
  names the missing columns and the arguments for mapping them.
  Previously the reference-value stage was skipped silently, so the
  input came back with no explanation
  ([\#3](https://github.com/overdodactyl/pft/issues/3)). Column names
  are still not guessed, and the remaining stages still run on whatever
  columns are present. Mute the message for deliberate partial runs with
  `suppressMessages(..., classes = "pft_message_reference_skipped")`.

- [`print.pft_result()`](https://overdodactyl.github.io/pft/reference/print.pft_result.md):
  the “Patient:” header now reads the demographic columns passed to
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  (e.g. `age = ageatvisit`, `height = "height_cm"`) instead of columns
  literally named `age`, `sex`, `height`, and `race`. Previously a
  remapped age was left out of the header, and a remapped height could
  be replaced by an unrelated `height` column. Display only: computed
  values are unchanged.

## pft 1.0.4

Documentation and test patch release incorporating peer-review feedback.
No changes to computed outputs; every exported function returns the same
values as in 1.0.3.

- [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md):
  retitled and reframed as computing the Graham et al. 2019 Table 10
  *session grade from maneuvers already judged acceptable*. The docs now
  state that maneuver acceptability must first be established by a
  trained reviewer from the full flow-volume and volume-time curves,
  that the function cannot assess raw-curve criteria, that its grade
  supplements rather than replaces technical review, and that FEV1/FVC
  and pre/post sets are graded separately. The existing `U` -\> `F`
  limitation is explained more precisely.
- [`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md):
  retitled *GOLD 2026 spirometric airflow-limitation grade*, replacing
  the earlier COPD-severity framing. The docs state that the grade is
  based on post-bronchodilator FEV1 % predicted, that `fev1fvc` must be
  the post-bronchodilator ratio, that `pft` does not infer test phase,
  that the GOLD fixed-ratio prerequisite is enforced only when `fev1fvc`
  is supplied, and that the helper is for use within the GOLD COPD
  framework and does not diagnose COPD. No `year` argument was added:
  only the GOLD 2026 grading is implemented.
- [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md):
  new “Restriction requires a low TLC” section. `Restricted` and `Mixed`
  both require TLC below its LLN; a low FVC alone is never labelled
  restriction; rows without TLC are never labelled `Restricted` or
  `Mixed`. New regression tests pin each rule.
- [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md)
  /
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md):
  new Applicability sections stating the GLI 2021 European-ancestry and
  GLI 2017 Caucasian source populations, and that GLI Global 2022
  spirometry does not make these equations race-neutral.
- [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md):
  new Units section. `SI.units` selects the unit system for both outputs
  and measured inputs; units are never inferred from numeric magnitude
  or converted, and measured columns from the other unit system are
  ignored.
- [`pft_bdr()`](https://overdodactyl.github.io/pft/reference/pft_bdr.md),
  [`pft_bdr_2005()`](https://overdodactyl.github.io/pft/reference/pft_bdr_2005.md),
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md):
  `pre` / `post` (and the `*_pre` / `*_post` columns) are defined as the
  baseline value before, and the corresponding value after,
  bronchodilator administration. The caller assigns these labels and
  `pft` does not infer test phase.
- [`vignette("input-format")`](https://overdodactyl.github.io/pft/articles/input-format.md):
  new *Precision and plausibility* section. There is no fixed
  decimal-place requirement; ages outside each equation’s spline range
  return `NA`; `pft` performs no general physiologic plausibility or
  technical QC screening.
- [`vignette("interpretation-guide")`](https://overdodactyl.github.io/pft/articles/interpretation-guide.md):
  fixed the pattern example, whose printed output (row 3 `Mixed`)
  disagreed with the row-by-row prose (row 3 `Restricted`). The example
  now produces all five labels in the order described. The pattern
  bullets now match the implemented lookup.
- README / pkgdown: dated *Implemented standards* table, a *Maintenance
  and reproducibility* section, a plain-language explanation of the MIT
  license, and person-first / phenotype-first wording around airflow
  obstruction. Unqualified “current ATS/ERS” phrasing was replaced with
  explicit standard years.

## pft 1.0.3

Documentation-only patch release. No user-facing behaviour changes. This
release folds in additional refinements from the SoftwareX manuscript
review (round 2):

- [`pft_bdr_2005()`](https://overdodactyl.github.io/pft/reference/pft_bdr_2005.md):
  added an explicit Boundary-convention section to the roxygen docs
  explaining why the implementation follows the Pellegrino 2005
  running-text (strict `>`) formulation over the Table 6
  inclusive-symbol formulation. Vignette (`interpretation-guide`)
  cross-references the note.
- [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  wording sweep: README table now describes the wrapper as a “one-call
  research workflow” that runs only the routine 2022 primitives, and the
  “all functions take a data frame and return a data frame” claim was
  corrected to name the actual exceptions.
- `CITATION.cff` and `inst/CITATION` now use the version-specific Zenodo
  DOI (with the concept DOI called out separately as the
  version-agnostic identifier).
- `inst/benchmarks/pft_interpret_benchmark.R` rewritten to run a warm-up
  plus five measured repetitions and report the median elapsed time, and
  to use the same physiologically constrained synthetic cohort generator
  (FEV1 \<= FVC, TLC \> FVC) that the SoftwareX manuscript now uses for
  its reclassification example.

## pft 1.0.2

Documentation-only patch release. No user-facing behaviour changes. This
release resolves internal inconsistencies flagged during the SoftwareX
manuscript review.

- [`pft_bdr_2005()`](https://overdodactyl.github.io/pft/reference/pft_bdr_2005.md):
  rewrote the description and example to remove “at least 12% / at least
  200 mL” wording, which conflicted with the implementation and tests.
  Both the implementation and the Pellegrino et al. ERJ 2005 source
  (p. 959, “(\>12% of control and \>200 mL)”) use *strictly greater
  than* 12% AND *strictly greater than* 200 mL; the documentation now
  says so, and the example demonstrates a boundary case (12% exactly
  with +300 mL, which is not significant) alongside a clear-significant
  case and a clear-negative case. The behavior tests already covered
  this convention and were not changed; additional boundary-condition
  tests were added for defensiveness.
- [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md):
  replaced “combines every interpretation primitive in this package into
  a complete clinical report” with wording that more accurately
  describes the one-call research workflow, and explicitly noted the
  helpers that are *not* auto-run
  ([`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md),
  [`pft_fev1q()`](https://overdodactyl.github.io/pft/reference/pft_fev1q.md),
  [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md),
  [`pft_change()`](https://overdodactyl.github.io/pft/reference/pft_change.md),
  [`pft_dlco_hb_correct()`](https://overdodactyl.github.io/pft/reference/pft_dlco_hb_correct.md)).
- [`pft_change()`](https://overdodactyl.github.io/pft/reference/pft_change.md)
  documentation: no wording changes were needed, but the SoftwareX
  manuscript no longer describes the function as “scalar-valued”; it
  returns a row-wise tibble with `ccs`, `r_used`, and `is_significant`.
- Reframed package identity to reflect the multi-standard scope. The
  package title, README, `_pkgdown` home block, `CITATION`, Zenodo
  metadata, paper, and top-level vignette openings no longer describe
  `pft` as an “ERS/ATS 2022” implementation; they now present it as
  reference-value and interpretation tooling composing GLI, ATS/ERS, and
  GOLD standards, with the 2022 ATS/ERS interpretive statement called
  out as the most recent standard at the time of the current release.
  Function names, output column suffixes, argument defaults, and
  provenance citations are unchanged.
- Renamed the `_pkgdown` reference-index section “Predecessor 2005
  standard” to “Legacy interpretive primitives”.
- Vignette wording (`pft.Rmd`, `glossary.Rmd`,
  `interpretation-guide.Rmd`) updated so the 2005 BDR criterion is
  quoted as strict `>12% AND >200 mL`, matching implementation and
  tests.

## pft 1.0.1

CRAN release: 2026-07-11

First CRAN release. CRAN pretest fixes; no user-facing behaviour
changes.

- Replaced the Unicode superscript-minus characters in the
  [`pft_dlco_hb_correct()`](https://overdodactyl.github.io/pft/reference/pft_dlco_hb_correct.md)
  docstring with ASCII (`^-1`), so the PDF version of the reference
  manual builds under LaTeX without special Unicode support.
- Declared `R (>= 4.1)` in the `Depends` field to match the fact that
  [`pft_volume_subpattern()`](https://overdodactyl.github.io/pft/reference/pft_volume_subpattern.md)’s
  example uses the base-R pipe (`|>`), introduced in R 4.1.
- Wrapped technical acronyms (`'ATS'`, `'ERS'`, `'GLI'`) in single
  quotes in the DESCRIPTION `Description` field per CRAN convention.

## pft 1.0.0

Initial public release. Baseline feature set implementing routine
pulmonary function test interpretation under the ERS/ATS 2022 technical
standard, with GLI-family reference equations (GLI-2012 and GLI Global
2022 spirometry, GLI-2021 static lung volumes, GLI-2017 diffusion
capacity with the 2020 author correction), the ERS/ATS 2022 pattern
classifier, severity grading, bronchodilator response, PRISm
identification, hemoglobin correction, the FEV1Q survival index, GOLD
1-4 airflow-limitation grading, and Graham 2019 A-F spirometry
acceptability grading. Pellegrino et al. 2005 legacy primitives are
retained for cross-standard reclassification analyses. Detailed change
log for the development history follows.

------------------------------------------------------------------------

### Development history (pre-1.0.0)

### Breaking changes

- The default `year` argument for
  [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md),
  [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md),
  [`pft_prism()`](https://overdodactyl.github.io/pft/reference/pft_prism.md),
  and
  [`pft_volume_subpattern()`](https://overdodactyl.github.io/pft/reference/pft_volume_subpattern.md)
  is now `2022` (the GLI Global / race-neutral equations) — previously
  `2012`. This aligns the package with the current ERS/ATS 2022
  technical-standard recommendation and removes the need for a `race`
  column when callers omit `year`. The combined effect with the
  always-suffixed output convention is that `pft_spirometry(d)` now
  emits `fev1_pred_2022` (was `fev1_pred`), and `pft_classify(d)` looks
  up `fev1_lln_2022` by default (was `fev1_lln`). To reproduce the
  previous behaviour pass `year = 2012` explicitly and include a `race`
  column.

- Spirometry reference outputs from
  [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md)
  /
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  now always carry a four-digit GLI-year suffix: `fev1_pred_2012`,
  `fev1_lln_2012`, `fev1_zscore_2012`, … for GLI 2012, and the existing
  `_2022` columns for GLI 2022. Previously the default

  2012. emitted unsuffixed columns and only 2022 carried a suffix; the
        asymmetry meant flipping a default in the future would silently
        change column names of code written against the unsuffixed
        convention. The always-suffix scheme makes the source equation
        explicit at every column and removes the implicit “unsuffixed ==
        default” rule.

  Lung-volume (Hall 2021) and diffusion (GLI 2017) outputs stay
  unsuffixed for now — each module currently ships a single standard.
  The same suffixing convention will be adopted there when competing
  standards emerge.

  Knock-on changes:

  - [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md),
    [`pft_prism()`](https://overdodactyl.github.io/pft/reference/pft_prism.md),
    and
    [`pft_volume_subpattern()`](https://overdodactyl.github.io/pft/reference/pft_volume_subpattern.md)
    gain a `year` argument (default `2012`) that suffixes the
    spirometry-derived `_lln` defaults. Standalone callers should pass
    the year matching their upstream reference-function call.
  - [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
    threads `year` through the internal pipeline so the helpers above
    receive it automatically.
  - [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)’s
    `year` column is now populated for every spirometry row; volume /
    diffusion rows remain `year = NA` until those modules adopt the
    convention.
  - `print.pft_result` annotates the per-measure rows with the chosen
    GLI year (e.g. “FEV1 (2012)”). When both `_2012` and `_2022` columns
    are present, the highest year is rendered.
  - [`pft_plot()`](https://overdodactyl.github.io/pft/reference/pft_plot.md)
    deduplicates per measure when both years are present, picking the
    highest year so a single lollipop renders one z-score per measure.

  Tests, vignettes, and rendered docs have been updated to the new
  convention. If you wrote code against `fev1_pred` / `fev1_zscore` /
  etc., add the `_2012` suffix to those names (or pass column-name
  overrides to the helpers).

- `pft_compare()`, `print.pft_compare()`, `summary.pft_compare()`, and
  the `pft_plot(type = "compare")` mode have been removed. The GLI 2012
  vs GLI Global 2022 reclassification analysis can still be reproduced
  by calling `pft_interpret(data, year = 2012)` and
  `pft_interpret(data, year = 2022)` and computing deltas on the
  resulting columns directly. Removed for being outside the package’s
  core ATS/ERS reference-value + interpretation mission.

- [`pft_plot()`](https://overdodactyl.github.io/pft/reference/pft_plot.md)
  has been simplified to the single-patient `lollipop` figure; the
  `histogram`, `trajectory`, and `bdr` modes have been removed. The
  signature is now `pft_plot(data)` with no `type` argument. Cohort and
  longitudinal figures are easier to build directly from
  [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)
  output piped into `ggplot2`.

- `pft_cohort_summary()` has been removed. Its outputs (per-measure
  z-score quantiles, ATS pattern frequencies, PRISm prevalence,
  diffusion-category frequencies) are easier expressed as plain
  `dplyr::group_by() |> summarise()` calls on a
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  result, optionally piped through
  [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)
  first.

- [`pft_dlco_hb_correct()`](https://overdodactyl.github.io/pft/reference/pft_dlco_hb_correct.md)
  no longer inspects its `hemoglobin` argument for likely-g/dL inputs
  (the previous behaviour was to warn and multiply by 10 when any value
  was below 30). Unit detection is out of scope for the package; pass
  g/L directly. Callers that were relying on the auto-conversion will
  now get numerically wrong corrections instead of a warning, so audit
  any upstream code that produced this argument.

- `pft_required_columns()` has been removed. It returned a hardcoded
  list of column names per function — documentation written as code,
  which had to be hand-synced with the actual function signatures. The
  same content is now in
  [`vignette("input-format")`](https://overdodactyl.github.io/pft/articles/input-format.md).

- `pft_validate()` has been removed. Most of its checks (sex coding, age
  and height range, race level membership) duplicated warnings already
  emitted by the reference functions’ input normalisation, and the rest
  (positive-value, FEV1 ≤ FVC) would surface naturally as `NaN` z-scores
  from the LMS power transform. Callers can write these checks inline
  against their cohort if they still want them.

- `pft_glance()` and the
  [`broom::glance()`](https://generics.r-lib.org/reference/glance.html)
  S3 method on `pft_result` have been removed. The function returned
  four passthrough columns plus three trivial row-stats (`worst_zscore`,
  `n_below_lln`, `n_above_uln`), all of which are easier computed inline
  from a
  [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)
  result.
  [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)
  and the
  [`broom::tidy()`](https://generics.r-lib.org/reference/tidy.html) S3
  method are kept.

- [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  no longer auto-derives `fev1fvc_measured` from
  `fev1_measured / fvc_measured` (and the analogous `frc_tlc_measured`).
  Trust-the-caller: supply the ratio column explicitly if you want
  pattern classification, PRISm, or the volume sub-pattern stages to
  run. Note that in ATS/ERS “best test” workflows the reported ratio
  comes from a single maneuver and may not equal `fev1 / fvc`
  constructed from best-of-N picks, so the caller’s explicit ratio is
  the safer source.

### New features

- [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md),
  [`pft_prism()`](https://overdodactyl.github.io/pft/reference/pft_prism.md),
  [`pft_volume_subpattern()`](https://overdodactyl.github.io/pft/reference/pft_volume_subpattern.md),
  and
  [`pft_diffusion_interpret()`](https://overdodactyl.github.io/pft/reference/pft_diffusion_interpret.md)
  now accept tidy-eval column-name overrides (bare name, string, or
  `!!var`) for every input column, matching the pattern already used by
  [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md),
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md),
  and
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md).
  Defaults are the canonical pft column names, so callers using the
  convention pass no extra arguments. The error message when a required
  column is absent now reads
  `"required column(s) missing from input: ..."` (was function-specific
  wording).
- [`pft_diffusion_interpret()`](https://overdodactyl.github.io/pft/reference/pft_diffusion_interpret.md)
  gains an `SI.units` argument matching
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md)
  and
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md).
  The previous silent traditional-vs-SI auto-detect is dropped; SI-units
  callers must now pass `SI.units = TRUE` (or override `dlco` / `kco`
  directly). Threaded through
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  so the package-level `SI.units` flag now reaches every stage that
  needs it.
- [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md)
  now tolerates absence of the `tlc` / `tlc_lln` columns: when either is
  missing from `data`, the existing spirometry-only fallback (Stanojevic
  2022 Table 5 / Pellegrino 2005 Fig 2) triggers without raising.
  Previously a caller working from spirometry-only data had to add
  explicit NA TLC columns first.
- [`pft_long()`](https://overdodactyl.github.io/pft/reference/pft_long.md)
  pivots a `pft_result` to long form (one row per `(patient, measure)`).
  The `tidy.pft_result()` S3 method dispatches to it when `broom` is
  installed.
- `pft_diffusion_interpret(data)` assigns a Hughes & Pride 2012 clinical
  category (Normal / Parenchymal / Volume loss / Mixed / Vascular /
  Elevated KCO / Other) from DLCO, VA, KCO z-scores. Run automatically
  by
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  when the diffusion z-scores are present.
- `pft_volume_subpattern(data)` differentiates the six Stanojevic 2022
  Figure 10 lung-volume sub-patterns (Normal lung volumes / Large lungs
  / Hyperinflation / Simple restriction / Complex restriction / Mixed
  disorder). Auto-run by
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  when the requisite ratio columns are present.
- `pft_fev1q(fev1, sex, age)` implements the FEV1Q adult mortality index
  from Stanojevic 2022 Box 3.
- `pft_dlco_hb_correct(dlco, hemoglobin, sex, age)` applies the Cotes
  1972 / Stanojevic 2017 hemoglobin correction. Reference Hb is 146 g/L
  (males ≥ 15) or 134 g/L (females, males \< 15). Hb input must be in
  g/L; the function does not detect or convert g/dL (see the breaking
  change above).

### Bug fixes

- [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md)
  — child age cutoff corrected from `age < 6` to `age <= 6` per Graham
  2019 Table 10; a 6-year-old is now graded as a child.
- [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md)
  — child 10%-of-highest repeatability rule (Graham 2019 Table 10
  footnote) was not applied; now `max(absolute, 0.10 * max(values))` for
  `age <= 6`.
- [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md)
  — sessions with `n >= 2` acceptable maneuvers and best-two diff above
  all A/C/D thresholds were graded F; now correctly graded E (“usable
  but with poor repeatability”). Grade U (“0 acceptable AND ≥ 1 usable”)
  is not implemented because the function takes only acceptable
  maneuvers.
- [`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md)
  — added optional `fev1fvc` argument enforcing the GOLD “FEV1/FVC \<
  0.7” prerequisite (Figure 2.10 header). Default preserves prior
  behaviour for existing callers; passing `fev1fvc_measured` returns
  `NA` for non-obstructed rows instead of a spurious GOLD grade.

### Maintenance

- Minimum R version bumped from 2.10 to 4.0 to match the actual
  transitive dependency floor (`rlang`, `tibble`).
- Test count: 1195 → 1424 (+229).

------------------------------------------------------------------------

### Predecessor 2005 standard

Pellegrino 2005 interpretive primitives are now available so the package
can serve a cross-standard reclassification analysis (comparing
Stanojevic 2022 against the predecessor algorithm on the same cohort).
All constants and decision logic are verified line-by- line against the
source PDF (`papers/pellegrino_2005/`); the extraction is documented in
`papers/pellegrino_2005/verification.md`.

- [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md)
  gains a `standard = c("2022", "2005")` argument. The 2022 path is the
  default and is unchanged. The 2005 path implements the Pellegrino et
  al. ERJ 2005 Figure 2 algorithm: it has four labels (Normal,
  Obstructed, Restricted, Mixed) – no Non-specific category, which was
  introduced after 2005. Cells that 2022 labels “Non-specific” are
  labeled “Restricted” under
  2005. 
- `pft_severity_2005(pctpred)` grades severity from FEV1 percent
  predicted into the five Pellegrino bands (mild / moderate / moderately
  severe / severe / very severe).
- `pft_bdr_2005(pre, post)` applies the dual \>12% AND \>200 mL
  criterion from the 2005 standard (both inequalities strict per
  Pellegrino 2005 p. 959), without needing the patient’s predicted
  value.
- [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  gains a matching `standard = c("2022", "2005")` argument that
  dispatches all three primitives to the 2005 forms in one call. `year`
  (GLI equation year) and `standard` (interpretive rules) are
  independent – you can pair GLI 2022 race-neutral equations with the
  2005 interpretive logic, or any other combination, for nuanced
  reclassification analyses.

### Input contract

- [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md),
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md),
  and
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
  now accept tidyverse-style column references for the demographics
  inputs. Bare names (`sex = Sex`), strings (`sex = "Sex"`), and rlang
  injection (`sex = !!my_var`) are all supported. Defaults match the
  canonical column names, so existing code keeps working unchanged. The
  user’s original column names are preserved in the output.
- New “Input data format” vignette walks through the data-frame
  contract, units and types per column, the override syntax, and common
  errors.

### Input normalization

- **Bug fix (silent-wrong-sex):** any `sex` value other than `"M"` was
  previously treated as `"F"` without warning, so a cohort with `"Male"`
  / `"Female"` / `"male"` etc. silently produced female predictions.
  [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md),
  and
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md)
  now soft-correct common variants (`"male"` -\> `"M"`, `"Female"` -\>
  `"F"`, etc.) with a warning; truly unrecognised values (e.g. `"X"`,
  `"Unknown"`) are set to NA rather than mis-coded.
- `race` values are similarly soft-corrected case-insensitively with
  whitespace and synonym tolerance (`"caucasian"` -\> `"Caucasian"`,
  `"white"` -\> `"Caucasian"`, `"black"` -\> `"AfrAm"`, etc.). All
  normalisation findings roll up into a single consolidated warning per
  call.
- Missing `sex`, `age`, `height` columns (or `race` for GLI 2012) now
  error with a clear message listing the expected names, rather than
  silently producing all-NA output.

### Reference equations

- All internal reference data is now built reproducibly from the
  official ERS / ATS source documents. `data-raw/build_gli_2012.R`,
  `build_gli_2022.R`, `build_gli_2021_volumes.R`, and
  `build_gli_2017_diffusion.R` each read the published lookup-table
  workbook (or, where unavailable, the equation table from the article
  PDF) and regenerate the corresponding `.RData` and CSV artifacts.
- `R/spirometry.R`, `R/lung_volumes.R`, `R/diffusion_capacity.R`, and
  `R/ats_classification.R` now carry `@references` to the source papers
  (and the 2020 author correction for the diffusion equations).
- Removed `data-raw/coeffs_spline_spiro.RData`: an orphan blob holding
  GLI 2012 polynomial coefficients for ages 25-95, which the package
  never used (the lookup-table approach in `R/spirometry.R` interpolates
  directly from spline values instead).

### New clinical extensions

- `pft_quality(values, age)` grades a set of acceptable spirometry
  maneuvers A-F per the Graham et al. ATS/ERS 2019 spirometry
  standardization update (<doi:10.1164/rccm.201908-1590ST>). Tighter
  repeatability thresholds applied for children under 6.
- `pft_gold(fev1_pctpred)` returns the GOLD COPD severity grade (1-4)
  from FEV1 % predicted.

### New interpretation primitives

- `pft_severity(zscore)` returns one of `"normal"`, `"mild"`,
  `"moderate"`, `"severe"` per the Stanojevic et al. ERJ 2022 z-score
  cut points (\>= -1.645, \> -2.5, \> -4, \<= -4).
- `pft_bdr(pre, post, predicted)` classifies BDR per the 2022 criterion
  (\>10% change relative to predicted, replacing the earlier 12%/200 mL
  rule).
- `pft_prism(data)` adds a `prism` logical column flagging Preserved
  Ratio Impaired Spirometry (FEV1 below LLN, FEV1/FVC at or above LLN).
  Requires only spirometry; does not need TLC.
- `pft_change(z1, z2, r)` computes the conditional change z-score
  recommended by Stanojevic 2022 for interpreting serial PFT
  measurements over time. Configurable autocorrelation `r`.

### Workflow wrappers

- `pft_interpret(data)` is a one-call research workflow that
  auto-detects which inputs are present and appends the Stanojevic 2022
  reference values, z-scores, percent predicted, severity grading, ATS
  pattern, PRISm flag, and bronchodilator response for modalities the
  caller supplied. Standalone helpers
  ([`pft_gold()`](https://overdodactyl.github.io/pft/reference/pft_gold.md),
  [`pft_fev1q()`](https://overdodactyl.github.io/pft/reference/pft_fev1q.md),
  [`pft_quality()`](https://overdodactyl.github.io/pft/reference/pft_quality.md),
  [`pft_change()`](https://overdodactyl.github.io/pft/reference/pft_change.md),
  and
  [`pft_dlco_hb_correct()`](https://overdodactyl.github.io/pft/reference/pft_dlco_hb_correct.md))
  are exported for stand-alone use and are not run automatically.
- `pft_plot(result)` generates a clinical-style z-score lollipop plot
  with severity-band shading. Requires `ggplot2` (Suggests).

### New outputs: z-score and percent predicted

- [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md),
  and
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md)
  now optionally compute z-scores and percent predicted. Supply a
  `<measure>_measured` column in the input data frame (e.g.
  `fev1_measured`, `frc_measured`, `dlco_measured`) and the function
  appends `<measure>_zscore` and `<measure>_pctpred` columns alongside
  the existing `<measure>_pred` / `<measure>_lln` / `<measure>_uln`.
  Backwards compatible: callers who only supply demographics continue to
  get the three existing reference-value columns and nothing else.
- z-score uses the LMS formula `((measured/M)^L - 1) / (L*S)`; percent
  predicted is `(measured / M) * 100`. Both propagate `NA` from the
  measured value, the LMS parameters, or the LLN as expected.
- Z-score formula sanity (z = 0 at predicted, ~+/-1.645 at LLN/ULN) is
  tested for every measure across the three functions. The GLI 2022
  oracle CSV at `tests/testthat/gli_2022_oracle.csv` covers z-score and
  percent predicted as well as predicted and LLN, validated at tolerance
  `1e-8`.

### Reference-function robustness

- **Bug fix:**
  [`pft_spirometry()`](https://overdodactyl.github.io/pft/reference/pft_spirometry.md),
  [`pft_volumes()`](https://overdodactyl.github.io/pft/reference/pft_volumes.md),
  and
  [`pft_diffusion()`](https://overdodactyl.github.io/pft/reference/pft_diffusion.md)
  previously crashed with a “missing value where TRUE/FALSE needed”
  error when any row had a missing value (`NA`) in `sex`, `age`, or
  `height`. They now skip such rows and emit `NA` for the reference
  values on that row, matching the behaviour already provided for
  missing `race` (spirometry) and for
  [`pft_classify()`](https://overdodactyl.github.io/pft/reference/pft_classify.md).
  Real clinical PFT data routinely contains missing demographics; the
  prior behaviour required callers to filter `NA`s themselves.

### ATS classification

- **Bug fix (clinically meaningful):** the `ANNN` and `NANN` pattern
  labels were inverted relative to Stanojevic et al. ERJ 2022 Figure 8.
  The classifier now correctly returns:
  - `ANNN` (isolated low FEV1) → “Normal”
  - `NANN` (isolated low FVC) → “Non-specific” Previously these two were
    swapped. The change re-labels patients whose spirometry profile is
    “isolated low FEV1 + everything else normal” (previously
    “Non-specific”, now “Normal”) and vice versa for isolated low FVC.
    See `notes/ats_classification_label_fix.md` for the clinical-review
    memo.
- **Bug fix:** the “all normal” branch was comparing FVC against
  `fev1_lln` instead of `fvc_lln`. Combined with the label-swap above,
  patients with FVC slightly below their FVC LLN but above their FEV1
  LLN are now correctly routed to “Non-specific” rather than being
  silently labelled “Normal”.
- The classifier was expanded to all 16 combinations of (FEV1, FVC,
  FEV1/FVC, TLC) statuses, adding the new `ats_pattern_combination`
  output column. (Initial expansion: previous internal release; bug
  fixes: this release.)

### Tests

- Test coverage grew from 36 to 101 tests across all four test files.
  Additions include predicted-value (median) comparisons against the GLI
  web calculator ground truth, `NA`-propagation tests, out-of-range
  tests, structural / column-contract tests, and a clinical-scenario
  suite for `ats_classification` grounded in Stanojevic 2022 Figure 8 /
  Table 5 / Table 8.
- New GLI 2022 / “GLI Global” oracle: a frozen 30-row ground-truth
  fixture at `tests/testthat/gli_2022_oracle.csv` covering predicted,
  LLN, z-score, and percent predicted for FEV1, FVC, and FEV1/FVC.
  Regenerated via `data-raw/build_gli_2022_oracle.R` (see that script
  for provenance). Only the static CSV ships; no test-time dependency on
  any external package.

### Documentation

- New README with installation, usage, citations, and a research-use
  disclaimer.
- New `inst/CITATION` so `citation("pft")` returns the package and the
  underlying reference papers as `bibentry` objects.
- The MIT license file is now correctly declared in `DESCRIPTION` and
  shipped via `LICENSE` / `LICENSE.md`.
- `notes/ats_classification_label_fix.md` records the rationale and
  clinical-review questions for the ATS pattern-label changes above.

### Internal

- Project now uses `renv` for dependency management.
- Reference paper PDFs and supplement workbooks live under `papers/` but
  are excluded from git and from the `R CMD build` tarball (they are
  copyrighted publisher content).
- `notes/` (clinical-review memos and similar) is also `Rbuildignore`d.
  `docs/` is reserved for the pkgdown-built site (gitignored; built and
  deployed to the `gh-pages` branch by
  `.github/workflows/pkgdown.yaml`).
