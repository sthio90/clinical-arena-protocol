# Clinical Arena: protocol, analysis plan, analysis code, vignettes and rubrics

This repository holds the study documents for Clinical Arena, a randomised crossover study that compared an artificial intelligence guideline assistant with manual search of national (NICE) and local (CESEL) clinical guidelines by doctors in the United Kingdom.

It is the public record of what was planned and when. It also holds the code for the statistical analysis. It does not contain the study website code or participant data.

## Contents

| Path | What it is |
| --- | --- |
| `Study.md` | The study protocol |
| `SAP/clinical_arena_analysis_plan_v1.0.docx` | Statistical analysis plan, version 1.0 |
| `study-react/src/data/vignettes.ts` | The 14 vignettes as shown to participants on the study website |
| `Vignette-Briefing.md` | The same 14 vignettes in a form that is easier to read |
| `rubrics/rubrics_v0.4.json` | The marking rubrics used for all final marks |
| `statistical-analysis-code/` | R code for the statistical analysis (code only, no data or results) |

## Dates

The commit history keeps the original date of every change.

| Date | Change |
| --- | --- |
| 24 March 2026 | Protocol first committed |
| 14 July 2026 | Protocol updated for the design with six vignettes for each participant |
| 3 and 5 August 2026 | One line changed: the model provider for the assistant |
| 14 September 2026 | Protocol text updated: eligibility section completed (the criteria did not change, see the note below); sample size section rewritten; first draft of the analysis plan added |
| 20 September 2026 | File paths and software names updated after the website was rebuilt |
| 2 December 2026 | Statistical analysis plan version 1.0 added; the earlier draft removed |
| 16 December 2026 | This README and the rubrics added; an old copy of the vignettes removed from the current files |
| 17 December 2026 | One digit corrected in the ethics reference number in the protocol; note on the eligibility criteria added to this README |
| 18 December 2026 | Statistical analysis code added |

## Note on the eligibility criteria

The eligibility criteria did not change during recruitment. General practitioners, general practice trainees and resident doctors practising in the United Kingdom were eligible throughout, as `Study.md` states. The earlier protocol text left out trainees and resident doctors.

## How this repository was made

The study was developed in a private repository that also holds the website code. This repository is a copy of that history, filtered to the files listed above. The dates, authors and messages of the commits are unchanged. Filtering changes the commit identifiers, so they differ from those in the private repository. Some commit messages describe changes to website code that is not included here.

Earlier versions of the vignettes (`backend/vignettes.py` and later paths) and the first draft of the analysis plan (`statistical_analysis_plan.md`) remain in the history.

## Rubrics

`rubrics/rubrics_v0.4.json` is the version used for all final marks. The markers' internal working notes have been removed from this public copy. Nothing else is changed. The paper's supplementary appendix gives the same rubrics next to each vignette.

## Analysis code

`statistical-analysis-code/` holds the R code for the analyses in statistical analysis plan version 1.0. It was written by the trial statistician, Gordon Forbes, and was added to this repository after the analysis was done. It contains code only: no participant data and no results. Its own README explains how to run it, and `00_simulate_data.R` makes a simulated dataset with the same variables for testing.

## Contact

Samuel Thio, King's College London: samuel.j.thio@kcl.ac.uk
