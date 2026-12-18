# Clinical AI Arena: simulated dataset with the same variables and coding as
# 1_analysis-dataset_with-covariates.csv, for testing the analysis code only.
# Usage, from the project folder:
#   Rscript code/00_simulate_data.R [output_csv] [n_clinicians] [seed]
# Writes to simulated/ in the project folder, outside code/ and apart from
# the real results in output/.

library(tidyverse)

command_args <- commandArgs(trailingOnly = TRUE)
output_path  <- if (length(command_args) >= 1) command_args[1] else
  "simulated/simulated_analysis_dataset.csv"
n_clinicians <- if (length(command_args) >= 2) as.integer(command_args[2]) else 120
seed         <- if (length(command_args) >= 3) as.integer(command_args[3]) else 2026
set.seed(seed)

# Vignette sets: one vignette of each topic per set
set_a <- c(multimorbidity = "mltc_t2dm_ckd_htn", cap = "cap_penicillin_allergy",
           aki = "aki_dehydration", hypertension = "hypertension_diabetes",
           asthma = "asthma_child_stepup", depression = "depression_first_moderate",
           t2dm = "t2dm_hf_ckd")
set_b <- c(multimorbidity = "mltc_t2dm_htn_lipids", cap = "cap_high_severity",
           aki = "aki_postop_contrast", hypertension = "hypertension_afrocaribbean",
           asthma = "asthma_adult_uncontrolled", depression = "depression_mild_preference",
           t2dm = "t2dm_second_line")
single_topics <- setdiff(names(set_a), "multimorbidity")

# Clinicians: group (arm order x set), covariates, random effects
clinicians <- tibble(
  clinician = sprintf("C%03d", seq_len(n_clinicians)),
  group = sample(rep(1:4, length.out = n_clinicians)),
  years_experience = pmax(0, round(rgamma(n_clinicians, shape = 2, scale = 5))),
  setting = sample(c("GP", "Non-GP"), n_clinicians, TRUE, prob = c(0.7, 0.3)),
  intercept_time       = rnorm(n_clinicians, 0, 0.35),
  arm_slope_time       = rnorm(n_clinicians, 0, 0.15),
  intercept_accuracy   = rnorm(n_clinicians, 0, 0.8),
  arm_slope_accuracy   = rnorm(n_clinicians, 0, 0.3),
  intercept_confidence = rnorm(n_clinicians, 0, 1),
  arm_slope_confidence = rnorm(n_clinicians, 0, 0.3),
  low_effort_participant = rbinom(n_clinicians, 1, 0.05),
  n_answered = sample(c(6, 6, 6, 6, 6, 6, 5, 4, 3, 2), n_clinicians, TRUE)
) |>
  mutate(role = if_else(years_experience >= 8 | runif(n()) < 0.2,
                        "Qualified GP or consultant", "In training"),
         ai_first = group %in% c(1, 2),
         set_first = if_else(group %in% c(1, 3), "A", "B"))

response_rows <- clinicians |>
  rowwise() |>
  reframe(clinician, group, years_experience, setting, role,
          intercept_time, arm_slope_time, intercept_accuracy,
          arm_slope_accuracy, intercept_confidence, arm_slope_confidence,
          low_effort_participant, n_answered,
          tibble(period = rep(1:2, each = 3),
                 # same 3 topics in each block, multimorbidity last
                 topic = {topics_drawn <- sample(single_topics, 2)
                          c(topics_drawn, "multimorbidity",
                            sample(topics_drawn), "multimorbidity")},
                 vignette_set = if (set_first == "A") rep(c("A", "B"), each = 3)
                                else rep(c("B", "A"), each = 3),
                 ai_c = if (ai_first) rep(c(0.5, -0.5), each = 3)
                        else rep(c(-0.5, 0.5), each = 3),
                 position = 1:6)) |>
  ungroup()
response_rows <- response_rows |>
  filter(position <= n_answered) |>
  mutate(vignette = if_else(vignette_set == "A", set_a[topic], set_b[topic]),
         arm = if_else(ai_c > 0, "AI", "Manual"))

vignette_effect <- setNames(rnorm(14, 0, 0.25), c(set_a, set_b))
n_rows <- nrow(response_rows)
sim_data <- response_rows |>
  mutate(
    item_id = row_number(),
    # time: log-normal, AI about 25% faster
    log_time_true = log(300) + vignette_effect[vignette] +
      0.4 * (topic == "multimorbidity") + intercept_time +
      (-0.3 + arm_slope_time) * ai_c - 0.05 * (period == 2) +
      0.01 * years_experience + rnorm(n_rows, 0, 0.45),
    time_sec_uncorrected = round(exp(log_time_true), 1),
    time_flag = sample(c("unadjusted", "adjusted_resumption", "heartbeat_fault"),
                       n_rows, TRUE, prob = c(0.85, 0.03, 0.12)),
    time_sec = if_else(time_flag == "heartbeat_fault", NA_real_,
                       time_sec_uncorrected),
    # accuracy 0-2, confidence 1-5: latent logistic
    accuracy_latent = 0.8 + vignette_effect[vignette] + intercept_accuracy +
      (0.1 + arm_slope_accuracy) * ai_c + rlogis(n_rows),
    accuracy = as.integer(cut(accuracy_latent, c(-Inf, -0.5, 1.2, Inf))) - 1L,
    confidence_latent = intercept_confidence +
      (0.4 + arm_slope_confidence) * ai_c + rlogis(n_rows),
    confidence = as.integer(cut(confidence_latent,
                                c(-Inf, -2.5, -1, 0.8, 2.5, Inf))),
    safe = rbinom(n_rows, 1, 0.93),
    ai_messages = if_else(ai_c > 0,
                          rpois(n_rows, 2.5) * rbinom(n_rows, 1, 0.9), 0L),
    tab_switch_count = rpois(n_rows, 3),
    answer_words = pmax(1L, rpois(n_rows,
                                  if_else(low_effort_participant == 1, 2, 35))),
    one_word = as.integer(answer_words == 1),
    clinician_low_effort = low_effort_participant,
    # non-answers excluded from the analysis set
    in_analysis_set = rbinom(n_rows, 1, 0.97),
    excluded_reason = if_else(in_analysis_set == 0, "non_answer", NA_character_),
    accuracy = if_else(in_analysis_set == 0, NA_integer_, accuracy),
    safe = if_else(in_analysis_set == 0, NA_integer_, safe),
    mark_source = "annotator",
    method_criteria_met = 1L,
    device_type = sample(c("desktop", "mobile"), n_rows, TRUE, prob = c(0.8, 0.2)),
    role_as_registered = role, institution = "Sim", designation = "Sim",
    speciality = if_else(setting == "GP", "General practice", "Other"),
    ai_usage_frequency = sample(c("Never", "Monthly", "Weekly", "Daily"),
                                n_rows, TRUE)
  )

# Per protocol: drop an AI vignette with no AI query and its matched manual
# vignette (same clinician and topic)
noncompliant_pairs <- sim_data |> filter(ai_c > 0, ai_messages == 0) |>
  distinct(clinician, topic) |> mutate(noncompliant_pair = TRUE)
sim_data <- sim_data |>
  left_join(noncompliant_pairs, by = c("clinician", "topic")) |>
  mutate(noncompliant_pair = coalesce(noncompliant_pair, FALSE),
         per_protocol = as.integer(in_analysis_set == 1 & !noncompliant_pair),
         per_protocol_excluded_reason = case_when(
           in_analysis_set == 0 ~ "not in analysis set",
           noncompliant_pair ~ "AI not used in pair", TRUE ~ NA_character_))

output_columns <- c(
  "clinician", "item_id", "in_analysis_set", "per_protocol",
  "excluded_reason", "per_protocol_excluded_reason", "vignette", "topic",
  "arm", "ai_c", "period", "vignette_set", "time_sec", "time_flag",
  "time_sec_uncorrected", "confidence", "accuracy", "safe", "mark_source",
  "one_word", "clinician_low_effort", "low_effort_participant",
  "ai_messages", "tab_switch_count", "method_criteria_met", "device_type",
  "years_experience", "setting", "role", "role_as_registered",
  "institution", "designation", "speciality", "ai_usage_frequency",
  "answer_words")
dir.create(dirname(output_path), showWarnings = FALSE, recursive = TRUE)
write_csv(select(sim_data, all_of(output_columns)), output_path, na = "")
message("Wrote ", nrow(sim_data), " rows for ", n_clinicians,
        " clinicians to ", output_path)
