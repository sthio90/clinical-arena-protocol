# Clinical AI Arena: participant flow for the statistical analysis plan v1.0.
# Counts clinicians and responses by arm, from the analysis file to each
# analysis population, and writes them to <output_dir>/participant_flow.csv,
# shown at the top of 04_results_tables.Rmd. The populations come from
# make_populations() in functions.R, which 03_analysis.R also uses, so the
# counts match the analyses. Stops if any data check fails.
# Run by code/run_all.R from the project folder (open clinical-ai-arena.Rproj).
# Paths are set in code/config.R.

# ---- Packages ----------------------------------------------------------------
library(tidyverse)

# ---- Paths -------------------------------------------------------------------
if (!file.exists("code/config.R"))
  stop("Run from the project folder: open clinical-ai-arena.Rproj, then ",
       "source(\"code/run_all.R\").")
source("code/config.R")      # paths, and the test arguments if given
source("code/functions.R")

arena_data <- read_arena(data_path) |> prepare_data()
stop_if_checks_fail(run_checks(arena_data))
populations <- make_populations(arena_data)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

# ---- Participant flow --------------------------------------------------------
# Responses and clinicians by arm, from the analysis file to each population.
# Every section after the first starts from the analysis set. Exclusion rows
# count responses only; under each population, "Clinicians with no responses
# left" counts the section's starting clinicians who have none in it (total
# column only). Written to participant_flow.csv and shown at the top of
# 04_results_tables.Rmd.
# kind: "population" (bold in the report), "exclusion" or "detail".
main_data <- populations$main
time_flag_labels <- c(
  ok = "time as recorded (ok)",
  resume_corrected = "time adjusted for an interruption (resume_corrected)",
  streamlit_wallclock = "old wall-clock time (streamlit_wallclock)")

# Clinicians who answered all 3 vignettes in an arm (all 6 for the total)
responses_per_arm <- count(arena_data, clinician, ai_arm = ai_c > 0)
completed_ai <- filter(responses_per_arm, ai_arm, n == 3)$clinician
completed_manual <- filter(responses_per_arm, !ai_arm, n == 3)$clinician
completed_row <- tibble(
  step = "Clinicians who completed all vignettes (3 per arm, 6 in total)",
  kind = "detail", ai_clinicians = length(completed_ai),
  manual_clinicians = length(completed_manual),
  total_clinicians = length(intersect(completed_ai, completed_manual)))

flow_file <- bind_rows(
  count_arms(arena_data, "Responses in the analysis file", "population"),
  completed_row,
  count_arms_by(filter(arena_data, in_analysis_set == 0), "excluded_reason",
                "Excluded: ", "exclusion"),
  count_arms(main_data, "Analysis set", "population"),
  count_lost(arena_data, main_data)) |>
  mutate(section = "Analysis file to analysis set")

timer_fault <- main_data$time_flag %in% "heartbeat_fault"
time_missing <- is.na(main_data$time_sec)
flow_time <- bind_rows(
  count_arms(main_data[timer_fault, ],
             "Time missing: timer fault (responses up to 8 September 2026)",
             "exclusion"),
  count_arms(main_data[time_missing & !timer_fault, ],
             "Time missing: other reasons", "exclusion"),
  count_arms(main_data[!time_missing, ], "Analysed for time", "population"),
  count_arms_by(main_data[!time_missing, ], "time_flag", "of which ",
                "detail", labels = time_flag_labels),
  count_lost(main_data, main_data[!time_missing, ])) |>
  mutate(section = "Main analysis: time to answer")

flow_other_outcomes <- bind_rows(
  count_arms(filter(main_data, is.na(accuracy)), "Accuracy missing",
             "exclusion"),
  count_arms(filter(main_data, !is.na(accuracy)), "Analysed for accuracy",
             "population"),
  count_lost(main_data, filter(main_data, !is.na(accuracy))),
  count_arms(filter(main_data, is.na(confidence)), "Confidence missing",
             "exclusion"),
  count_arms(filter(main_data, !is.na(confidence)), "Analysed for confidence",
             "population"),
  count_lost(main_data, filter(main_data, !is.na(confidence))),
  count_arms(filter(main_data, is.na(safe)), "Safety missing", "exclusion"),
  count_arms(filter(main_data, !is.na(safe)), "Analysed for safety",
             "population"),
  count_lost(main_data, filter(main_data, !is.na(safe)))) |>
  mutate(section = "Main analysis: accuracy, confidence and safety")

flow_low_effort <- bind_rows(
  count_arms(filter(main_data, low_effort_participant == 1),
             "Removed: low-effort participants", "exclusion"),
  count_arms(populations$low_effort, "Low-effort population", "population"),
  count_lost(main_data, populations$low_effort)) |>
  mutate(section = "Sensitivity: low-effort participants excluded")

flow_per_protocol <- bind_rows(
  count_arms_by(filter(main_data, per_protocol == 0),
                "per_protocol_excluded_reason", "Removed: ", "exclusion"),
  count_arms(populations$per_protocol, "Per-protocol population",
             "population"),
  count_lost(main_data, populations$per_protocol)) |>
  mutate(section = "Sensitivity: per protocol (AI used)")

flow_correct <- bind_rows(
  count_arms(filter(main_data, is.na(accuracy) | accuracy < 2),
             "Removed: accuracy below 2 or missing", "exclusion"),
  count_arms(filter(populations$correct_only, is.na(time_sec)),
             "Removed: time missing", "exclusion"),
  count_arms(filter(populations$correct_only, !is.na(time_sec)),
             "Analysed: correct answers with a time", "population"),
  count_lost(main_data, filter(populations$correct_only, !is.na(time_sec)))) |>
  mutate(section = "Supportive: time to correct answer")

participant_flow <- bind_rows(flow_file, flow_time, flow_other_outcomes,
                              flow_low_effort, flow_per_protocol,
                              flow_correct) |>
  mutate(across(ends_with("_clinicians"),
                \(n) if_else(kind == "exclusion", NA, n))) |>
  relocate(section)
write_csv(participant_flow, file.path(output_dir, "participant_flow.csv"),
          na = "")
message("Wrote the participant flow to ", file.path(output_dir, "participant_flow.csv"))
