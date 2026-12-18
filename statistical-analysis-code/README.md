# Clinical AI Arena: analysis code

R code for the statistical analysis plan v1.0
(`clinical_arena_analysis_plan_v1.0.docx`, in `SAP/` in this repository). Each model is
written out as in the plan's own code and fitted once.

## Project layout

```
clinical-ai-arena/             the project folder
  clinical-ai-arena.Rproj      open this in RStudio
  code/                        code only (statistical-analysis-code/ on GitHub)
  output/                      CSVs, model log, session info (written by 02 and 03)
  results_html/                rendered reports (written by run_all.R)
  simulated/                   simulated data and its test outputs
```

Everything runs with the project folder as the working directory. Paths are set
in `code/config.R`: `output/` and `results_html/` are relative to the project
folder; `data_path` is a full path to the data file.

## How to run

1. Open `clinical-ai-arena.Rproj` in RStudio, so the working directory is the project folder.
2. Check `data_path` in `code/config.R`.
3. Run `source("code/run_all.R")`. It renders the data checks, writes the participant flow, runs the analyses (both stop if any data check fails) and renders the results tables. Outputs go to `output/`, reports to `results_html/`.
4. Read `results_html/01_data_checks.html` first, then `results_html/04_results_tables.html`.

**Don't use the Knit button.** It would write the report into `code/`, so the `.Rmd` files stop with a message if knitted that way.

## Files (in `code/`)

| File | What it does |
|---|---|
| `run_all.R` | Runs everything in order and renders the reports into `results_html/`. Knitting leftovers go to a temporary folder, never into `code/`. |
| `config.R` | Paths used by every script: `data_path` (full path to the analysis dataset), `output_dir` (`output`) and `html_dir` (`results_html`). Reads the test arguments (see "Testing on simulated data"). Stops if the data file doesn't exist. |
| `functions.R` | Shared code, sourced by `01`, `02` and `03`. It doesn't load packages: the scripts do. Contains:<br>• design constants: 7 topics, 14 vignettes, the accuracy non-inferiority margin (odds ratio 0.67) and the clinician covariates;<br>• `read_arena()` and `prepare_data()`, which derive log time, minutes, ordered accuracy and confidence, and the multimorbidity and fully-correct indicators;<br>• `make_populations()`, the analysis populations, used by both `02` and `03` so the flow counts match the analyses;<br>• `run_checks()`, the data checks;<br>• model helpers: `fit_checked()` (fits, records warnings, checks convergence as the plan defines it), `kr_ratio()` (Kenward-Roger time ratios), `kr_ratio_sum()` (the same for a sum of terms, such as arm + interaction), `wald_ratio()` (Wald odds ratios), `predicted_minutes()`, `describe_arms()` and `result_row()`;<br>• `write_model_log()`, which adds one model to the model log;<br>• `describe_data_source()`, which records the data file, its date, checksum, rows and clinicians. |
| `00_simulate_data.R` | Makes a simulated dataset with the same variables and coding as the real one, in `simulated/`. For testing the code only. |
| `01_data_checks.Rmd` | Data checks report: the checks table (any failed "stop" check halts `02` and `03`), exclusions, time flags, responses per clinician, summaries of every analysis variable by arm, arm balance by vignette and period, and a correlation matrix. It shows outcomes by arm. |
| `02_flow_chart.R` | Participant flow: clinicians and responses by arm from the analysis file to each population. Writes `participant_flow.csv` to `output/`. |
| `03_analysis.R` | All analyses in the plan (table below). Writes `results_raw.csv`, `model_log.txt`, `data_checks.csv` and `session_info.txt` to `output/`. A model that errors stops the script. |
| `04_results_tables.Rmd` | Starts with the participant flow table (`participant_flow.csv`). Then formats `results_raw.csv` from `output/` into one table per analysis, with N and descriptives by arm, estimate with 95% confidence interval, and p-value. Under each table are notes on what each estimate means and which direction favours AI, non-inferiority, convergence and exclusions. The data file used is shown at the top. Reads only the output files, not the data. |
| `.gitignore` | Backstop that keeps reports, data and results out of git. |

## Analyses in `03_analysis.R`

All main models have the following parts:
- **Fixed part:** arm (coded +0.5 AI, −0.5 manual), period, vignette (14 levels), years of experience, practice setting and role. The safety model has no clinician covariates.
- **Random part:** a clinician intercept and a clinician arm slope, uncorrelated.

| Analysis (`analysis` in results) | Population | Outcomes | Reported effect |
|---|---|---|---|
| `main` | Analysis set (`in_analysis_set == 1`) | time, accuracy, confidence, safety | time ratio (linear mixed model on log seconds, Kenward-Roger; below 1 favours AI); odds ratio for a higher category (proportional odds mixed model, Wald; above 1 favours AI); odds ratio for a safe answer (logistic mixed model, Wald; above 1 favours AI) |
| `equal_topic` | Analysis set | time | the seven topic-specific time ratios averaged with weight 1/7 each (on the log scale) |
| `multimorbidity` | Analysis set | time | two rows (`subgroup`): the time ratio in the single-condition topics (the arm term) and in the multimorbidity topic (arm + interaction, `kr_ratio_sum()`), each with its own descriptives and no p-value of its own; both carry `p_interaction`, the p-value of the arm by multimorbidity interaction (shown once, in the top row, as p-interaction). The interaction estimate is in the model log only |
| `low_effort` | Analysis set without low-effort participants | all four | as main |
| `per_protocol` | Analysis set without non-compliant AI vignettes (no AI query) and their matched manual vignettes | all four | as main |
| `time_correct` | Responses with accuracy 2 | time | time ratio |
| `time_fully_correct_interaction` | Analysis set with an accuracy mark | time | two rows (`subgroup`), as for `multimorbidity`: the time ratio in answers not fully correct (accuracy 0 or 1) and in fully correct answers (accuracy 2), with `p_interaction` for the arm by fully-correct interaction |

Each response with a missing value for an outcome is left out of that outcome's model only.
Accuracy is non-inferior if the lower 95% confidence limit for the odds ratio is above 0.67.

## Output (`output/`)

- `participant_flow.csv`: clinicians and responses by arm (and in total) at each step from the analysis file to each population:
  - exclusions from the analysis set, by reason;
  - for time, the responses with no time because of the timer fault, other missing times, and the time flags of the times analysed;
  - missing accuracy, confidence and safety;
  - the low-effort, per-protocol (by reason) and time-to-correct-answer populations.
  Exclusion rows count responses only. In population rows a clinician is counted in an arm if they have at least one response in it; the total counts each clinician once. Under each population, "Clinicians with no responses left" counts the clinicians in the section's starting population (the analysis file, then the analysis set) who have no responses in it and so drop out of that analysis (total column only).
- `results_raw.csv`: one row per analysis and outcome, except the multimorbidity and fully-correct interaction analyses, which have two each (`subgroup`), both with the same `p_interaction`. Rows are in report order: main, sensitivity, heterogeneity, supportive. It holds:
  - the term reported, and its estimate, 95% limits and p-value on the reported scale (ratio);
  - for accuracy, the margin and the non-inferiority result;
  - N, clinicians and descriptives by arm, and the responses and clinicians excluded compared with the main analysis;
  - predicted typical minutes by arm, for the main, low-effort, per-protocol, equal-weighting and time-to-correct models;
  - convergence and singular-fit flags, the model formula, and any warnings;
  - the data source: `data_file`, `data_modified`, `data_md5`, `data_rows` and `data_clinicians`.
- `model_log.txt`: the data source, then for each model:
  - a header with its name, convergence, singular fit and warnings;
  - the model summary as R prints it (Kenward-Roger for the time models);
  - every fixed effect except the intercept (and the ordinal cut-points), as time ratios or odds ratios, with 95% confidence intervals and p-values.
- `data_checks.csv`: the checks table.
- `session_info.txt`: R and package versions.

## Checking which data was used

Every output records the data file. The data checks and tables reports show its file name only. `03_analysis.R` prints the full record when it starts, and it appears at the top of `model_log.txt` and in the `data_*` columns of `results_raw.csv`. The record has:
- the file's full path;
- the date it was last modified;
- its MD5 checksum, a fingerprint that changes if any byte of the file changes;
- its numbers of rows and clinicians.

The simulated data has made-up clinicians (`C001`, `C002`, …) and `institution` = "Sim".

## Not yet done

- The plan's non-convergence steps are not run. A model that doesn't converge is flagged `converged = FALSE` in `results_raw.csv`; the fallback steps have to be added by hand.
- No participant flow diagram (the flow table has its numbers), and no listing of times over 30 minutes; both are in the plan.

## Testing on simulated data

Simulated data and its outputs go in `simulated/` in the project folder, never in `output/` or `code/`. From the project folder, in a terminal:

```
Rscript code/00_simulate_data.R simulated/simulated_analysis_dataset.csv 154
Rscript code/run_all.R simulated/simulated_analysis_dataset.csv simulated
```

`config.R` reads the two arguments: the data file, and a folder that gets its own `output/` and `results_html/` (here `simulated/output/` and `simulated/results_html/`). With only the data file, results go to `output/` and overwrite the real ones, so always give both. The data file shown at the top of each report tells you which data it is from.

## On GitHub

This folder is `statistical-analysis-code/` in this repository; locally it is `code/` in the project folder. `.gitignore` keeps data and results out: check `git status` lists only code files before committing, and don't use the GitHub web uploader (it ignores `.gitignore`). `data_path` in `config.R` is a placeholder; set it locally and don't commit your own path.
