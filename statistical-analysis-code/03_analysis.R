# Clinical AI Arena: analyses from the statistical analysis plan v1.0.
# Writes one row per analysis and outcome (two for the multimorbidity and
# fully-correct interaction analyses: one per subgroup) to
# <output_dir>/results_raw.csv,
# with the AI vs manual parameter of interest, per-arm N and descriptives,
# whether the model converged, any warnings, and the data file used. Writes
# each model's full output to <output_dir>/model_log.txt. Each model is written
# out below, as in the plan's code, and fitted once; the plan's
# non-convergence steps are not run. A model that errors stops the script.
# The participant flow is in 02_flow_chart.R; both scripts take their
# populations from make_populations() in functions.R.
# Run by code/run_all.R from the project folder (open clinical-ai-arena.Rproj).
# Paths are set in code/config.R.

# ---- Packages ----------------------------------------------------------------
library(tidyverse)
library(lmerTest)   # loads lme4; Kenward-Roger via pbkrtest
library(ordinal)

# ---- Paths -------------------------------------------------------------------
if (!file.exists("code/config.R"))
  stop("Run from the project folder: open clinical-ai-arena.Rproj, then ",
       "source(\"code/run_all.R\").")
source("code/config.R")      # paths, and the test arguments if given
source("code/functions.R")

arena_data <- read_arena(data_path) |> prepare_data()
checks <- run_checks(arena_data)
stop_if_checks_fail(checks)

# ---- Data source and model log ---------------------------------------------
# Printed now and recorded in the model log, results_raw.csv and the tables,
# so every output says which file it came from.
data_source <- describe_data_source(data_path, arena_data)
message(paste0(names(data_source), ": ", data_source, collapse = "\n"))
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
model_log_path <- file.path(output_dir, "model_log.txt")
writeLines(c("Clinical AI Arena: model log",
             paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M")),
             paste0(names(data_source), ": ", data_source), "", ""),
           model_log_path)

# ---- Populations -------------------------------------------------------------
# make_populations() in functions.R: the same populations 02_flow_chart.R counts.
populations <- make_populations(arena_data)

# This order is used for the output: main, sensitivity, heterogeneity, then
# supportive (the interaction analysis before the accuracy-2-only analysis).
analysis_labels <- c(
  main           = "Main analysis",
  equal_topic    = "Sensitivity: equal weighting of topics",
  low_effort     = "Sensitivity: low-effort participants excluded",
  per_protocol   = "Sensitivity: per protocol (AI used)",
  multimorbidity = "Heterogeneity: multimorbidity vs single-condition topics",
  time_fully_correct_interaction =
    "Supportive: arm by fully-correct-answer interaction",
  time_correct   = "Supportive: time to correct answer (accuracy 2 only)")

results <- tibble()

# ---- Main models: time, accuracy, confidence, safety -------------------------
# The same four models in three populations: the main analysis and the
# low-effort and per-protocol sensitivity analyses.
# Fixed part: arm (ai_c, +0.5 AI, -0.5 manual), period, vignette (14),
# years of experience, setting, role. Random part: clinician intercept and
# clinician arm slope, uncorrelated.
for (population_name in c("main", "low_effort", "per_protocol")) {
  population_data <- populations[[population_name]]

  # Time to answer: linear mixed model on log seconds, REML, Kenward-Roger
  time_data <- filter(population_data, !is.na(time_sec))
  
  # fit checked defined in functions
  m_time <- fit_checked(lmerTest::lmer(
    log_time ~ ai_c + period + vignette + years_experience + setting + role +
      (1 + ai_c || clinician),
    data = time_data, REML = TRUE))
  write_model_log(m_time, paste0(analysis_labels[[population_name]],
                                 ": time to answer"), model_log_path)

  results <- bind_rows(results, result_row(
    analysis = population_name, population = population_name,
    outcome = "time", effect = "Time ratio (AI / manual)",
    fit = m_time, data = time_data,
    estimate = kr_ratio(m_time$model, "ai_c"),
    predictions = predicted_minutes(m_time$model, time_data)))

  # Answer accuracy (0, 1, 2): proportional odds mixed model, Laplace, Wald
  accuracy_data <- filter(population_data, !is.na(accuracy))
  m_accuracy <- fit_checked(ordinal::clmm(
    accuracy_ordered ~ ai_c + period + vignette + years_experience + setting +
      role + (1 | clinician) + (0 + ai_c | clinician),
    data = accuracy_data, link = "logit", nAGQ = 1))
  write_model_log(m_accuracy, paste0(analysis_labels[[population_name]],
                                     ": answer accuracy"), model_log_path)
  results <- bind_rows(results, result_row(
    analysis = population_name, population = population_name,
    outcome = "accuracy",
    effect = "Odds ratio, higher category (AI vs manual)",
    fit = m_accuracy, data = accuracy_data,
    estimate = wald_ratio(m_accuracy$model, "ai_c")))

  # Confidence (1-5): proportional odds mixed model, Laplace, Wald
  confidence_data <- filter(population_data, !is.na(confidence))
  m_confidence <- fit_checked(ordinal::clmm(
    confidence_ordered ~ ai_c + period + vignette + years_experience +
      setting + role + (1 | clinician) + (0 + ai_c | clinician),
    data = confidence_data, link = "logit", nAGQ = 1))
  write_model_log(m_confidence, paste0(analysis_labels[[population_name]],
                                       ": confidence"), model_log_path)
  results <- bind_rows(results, result_row(
    analysis = population_name, population = population_name,
    outcome = "confidence",
    effect = "Odds ratio, higher category (AI vs manual)",
    fit = m_confidence, data = confidence_data,
    estimate = wald_ratio(m_confidence$model, "ai_c")))

  # Safe answer (1 = safe): logistic mixed model, Laplace, Wald. No clinician
  # covariates (low event rate), per the plan.
  safety_data <- filter(population_data, !is.na(safe))
  m_safety <- fit_checked(lme4::glmer(
    safe ~ ai_c + period + vignette + (1 + ai_c || clinician),
    data = safety_data, family = binomial, nAGQ = 1,
    control = lme4::glmerControl(optimizer = "bobyqa",
                           optCtrl = list(maxfun = 1e5))))
  write_model_log(m_safety, paste0(analysis_labels[[population_name]],
                                   ": safe answer"), model_log_path)
  results <- bind_rows(results, result_row(
    analysis = population_name, population = population_name,
    outcome = "safety", effect = "Odds ratio, safe answer (AI vs manual)",
    fit = m_safety, data = safety_data,
    estimate = wald_ratio(m_safety$model, "ai_c")))
}

# The remaining analyses are of time to answer only.
main_time_data <- filter(populations$main, !is.na(time_sec))

# ---- Sensitivity: equal weighting of topics ----------------------------------
# Main time model with the arm term replaced by one AI effect per topic (no
# overall arm term). The overall effect is the simple average of the seven,
# weight 1/7 each, with a Kenward-Roger interval and p-value.
m_time_topic <- fit_checked(lmerTest::lmer(
  log_time ~ ai_c:topic + period + vignette + years_experience + setting +
    role + (1 + ai_c || clinician),
  data = main_time_data, REML = TRUE),
  target = paste0("ai_c:topic", TOPICS))

write_model_log(m_time_topic, paste0(analysis_labels[["equal_topic"]],
                                     ": time to answer"), model_log_path)

fixed_effect_names <- names(lme4::fixef(m_time_topic$model))
topic_weights <- setNames(numeric(length(fixed_effect_names)),
                          fixed_effect_names)
topic_terms <- grep("^ai_c:topic", fixed_effect_names)
stopifnot(length(topic_terms) == 7)
topic_weights[topic_terms] <- 1 / 7
equal_weight <- lmerTest::contest(m_time_topic$model, topic_weights,
                                  joint = FALSE, ddf = "Kenward-Roger",
                                  confint = TRUE)
results <- bind_rows(results, result_row(
  analysis = "equal_topic", population = "main",
  outcome = "time", effect = "Time ratio (AI / manual)",
  fit = m_time_topic, data = main_time_data,
  estimate = tibble(term = "ai_c:topic, equal-weight average",
                    estimate = exp(equal_weight$Estimate),
                    lower = exp(equal_weight$lower),
                    upper = exp(equal_weight$upper),
                    p_value = equal_weight[["Pr(>|t|)"]]),
  predictions = predicted_minutes(m_time_topic$model, main_time_data)))

# ---- Heterogeneity: multimorbidity vs single-condition topics ----------------
# Main time model plus arm x multimorbidity (1 = CESEL topic, 0 = the six
# single-condition topics). The multimorbidity main effect is absorbed by the
# vignette effects. Two rows, one per subgroup, each with descriptives for its
# own responses:
# - single-condition topics: the AI effect is the arm term (multimorbidity = 0);
# - multimorbidity topic: the AI effect is arm + interaction, a linear
#   combination with a Kenward-Roger interval.
# Neither has its own p-value. Both carry p_interaction, the Kenward-Roger
# p-value of the interaction term. The interaction estimate itself is in the
# model log only.
m_time_multimorbidity <- fit_checked(lmerTest::lmer(
  log_time ~ ai_c+ ai_c:multimorbidity + period + vignette + years_experience + setting + role  + (1 + ai_c || clinician),
  data = main_time_data, REML = TRUE),
  target = c("ai_c", "ai_c:multimorbidity"))

write_model_log(m_time_multimorbidity,
                paste0(analysis_labels[["multimorbidity"]], ": time to answer"),
                model_log_path)
multimorbidity_model <- m_time_multimorbidity$model
multimorbidity_p <- kr_ratio(multimorbidity_model,
                             "ai_c:multimorbidity")$p_value
results <- bind_rows(
  results,
  result_row(
    analysis = "multimorbidity", population = "main", outcome = "time",
    effect = "Time ratio (AI / manual) in single-condition topics",
    fit = m_time_multimorbidity,
    data = filter(main_time_data, multimorbidity == 0),
    estimate = kr_ratio(multimorbidity_model, "ai_c") |>
      mutate(p_value = NA_real_)) |>
    mutate(subgroup = "Single-condition topics",
           p_interaction = multimorbidity_p),
  result_row(
    analysis = "multimorbidity", population = "main", outcome = "time",
    effect = "Time ratio (AI / manual) in the multimorbidity topic",
    fit = m_time_multimorbidity,
    data = filter(main_time_data, multimorbidity == 1),
    estimate = kr_ratio_sum(multimorbidity_model,
                            c("ai_c", "ai_c:multimorbidity")) |>
      mutate(p_value = NA_real_)) |>
    mutate(subgroup = "Multimorbidity topic",
           p_interaction = multimorbidity_p))

# ---- Supportive: time to correct answer --------------------------------------
# Main time model, responses with accuracy 2 only.
correct_time_data <- filter(populations$correct_only, !is.na(time_sec))
m_time_correct <- fit_checked(lmerTest::lmer(
  log_time ~ ai_c + period + vignette + years_experience + setting + role +
    (1 + ai_c || clinician),
  data = correct_time_data, REML = TRUE))
write_model_log(m_time_correct,
                paste0(analysis_labels[["time_correct"]], ": time to answer"),
                model_log_path)
results <- bind_rows(results, result_row(
  analysis = "time_correct", population = "correct_only",
  outcome = "time", effect = "Time ratio (AI / manual)",
  fit = m_time_correct, data = correct_time_data,
  estimate = kr_ratio(m_time_correct$model, "ai_c"),
  predictions = predicted_minutes(m_time_correct$model, correct_time_data)))

# ---- Supportive: arm by fully-correct-answer interaction ---------------------
# Main time model plus fully correct (accuracy 2 vs 0 or 1) and its interaction
# with arm, on responses with an accuracy mark. Two rows, one per subgroup,
# as for multimorbidity:
# - not fully correct: the AI effect is the arm term (fully_correct = 0);
# - fully correct: the AI effect is arm + interaction.
# Both carry p_interaction; the interaction estimate is in the model log only.
fully_correct_data <- filter(main_time_data, !is.na(accuracy))
m_time_fully_correct <- fit_checked(lmerTest::lmer(
  log_time ~ ai_c + period + vignette + years_experience + setting + role +
    fully_correct + ai_c:fully_correct + (1 + ai_c || clinician),
  data = fully_correct_data, REML = TRUE),
  target = c("ai_c", "ai_c:fully_correct"))
write_model_log(m_time_fully_correct,
                paste0(analysis_labels[["time_fully_correct_interaction"]],
                       ": time to answer"), model_log_path)
fully_correct_model <- m_time_fully_correct$model
fully_correct_p <- kr_ratio(fully_correct_model, "ai_c:fully_correct")$p_value
results <- bind_rows(
  results,
  result_row(
    analysis = "time_fully_correct_interaction", population = "main",
    outcome = "time",
    effect = "Time ratio (AI / manual) in answers not fully correct",
    fit = m_time_fully_correct,
    data = filter(fully_correct_data, fully_correct == 0),
    estimate = kr_ratio(fully_correct_model, "ai_c") |>
      mutate(p_value = NA_real_)) |>
    mutate(subgroup = "Not fully correct (accuracy 0 or 1)",
           p_interaction = fully_correct_p),
  result_row(
    analysis = "time_fully_correct_interaction", population = "main",
    outcome = "time",
    effect = "Time ratio (AI / manual) in fully correct answers",
    fit = m_time_fully_correct,
    data = filter(fully_correct_data, fully_correct == 1),
    estimate = kr_ratio_sum(fully_correct_model,
                            c("ai_c", "ai_c:fully_correct")) |>
      mutate(p_value = NA_real_)) |>
    mutate(subgroup = "Fully correct (accuracy 2)",
           p_interaction = fully_correct_p))

# ---- Combine -----------------------------------------------------------------
# Non-inferiority (accuracy only): lower 95% limit above the margin.
# Exclusions: responses and clinicians in the main analysis of the same
# outcome that are not in this analysis.
results <- results |>
  mutate(analysis_label = unname(analysis_labels[analysis]),
         .after = analysis) |>
  arrange(factor(analysis, levels = names(analysis_labels))) |>
  relocate(subgroup, .after = effect) |>
  relocate(p_interaction, .after = p_value) |>
  mutate(ni_margin = if_else(outcome == "accuracy", NI_MARGIN, NA_real_),
         non_inferior = if_else(outcome == "accuracy", lower > NI_MARGIN, NA),
         .after = p_value) |>
  group_by(outcome) |>
  mutate(excl_resp_ai = n_ai[analysis == "main"] - n_ai,
         excl_resp_manual = n_manual[analysis == "main"] - n_manual,
         excl_clinicians = n_clinicians[analysis == "main"] - n_clinicians,
         .before = pred_min_ai) |>
  ungroup() |>
  mutate(!!!as.list(data_source))   # data file, date, checksum, rows, clinicians

write_csv(results, file.path(output_dir, "results_raw.csv"), na = "")
write_csv(checks, file.path(output_dir, "data_checks.csv"), na = "")
writeLines(capture.output(sessionInfo()),
           file.path(output_dir, "session_info.txt"))
message("Wrote ", nrow(results), " rows to ",
        file.path(output_dir, "results_raw.csv"), " and the model log to ",
        model_log_path)
