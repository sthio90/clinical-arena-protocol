# Clinical AI Arena: shared functions for the data checks and the analysis.
# Follows the statistical analysis plan v1.0
# (clinical_arena_analysis_plan_v1.0.docx). Sourced by 01_data_checks.Rmd,
# 02_flow_chart.R and 03_analysis.R, which load the packages (tidyverse,
# lmerTest, ordinal) before sourcing this file.

# ---- Design constants -------------------------------------------------------
TOPICS <- c("multimorbidity", "cap", "aki", "hypertension", "asthma",
            "depression", "t2dm")
VIGNETTES <- c(
  "mltc_t2dm_ckd_htn", "mltc_t2dm_htn_lipids",
  "cap_penicillin_allergy", "cap_high_severity",
  "aki_dehydration", "aki_postop_contrast",
  "hypertension_diabetes", "hypertension_afrocaribbean",
  "asthma_child_stepup", "asthma_adult_uncontrolled",
  "depression_first_moderate", "depression_mild_preference",
  "t2dm_hf_ckd", "t2dm_second_line")
NI_MARGIN <- 0.67   # accuracy non-inferiority margin, odds ratio AI vs manual
COVARIATES <- c("years_experience", "setting", "role")

# ---- Read and prepare -------------------------------------------------------
read_arena <- function(path) {
  read_csv(path, show_col_types = FALSE)
}

# Adds the analysis versions of the variables; keeps the originals.
prepare_data <- function(arena_data) {
  arena_data |>
    mutate(
      clinician    = factor(clinician),
      arm_label    = factor(if_else(ai_c > 0, "AI", "Manual"),
                            levels = c("AI", "Manual")),
      period       = factor(period, levels = 1:2),
      topic        = factor(topic, levels = TOPICS),
      vignette     = factor(vignette, levels = VIGNETTES),
      setting      = factor(setting),
      role         = factor(role),
      log_time     = log(time_sec),
      time_min     = time_sec / 60,
      accuracy_ordered   = factor(accuracy, levels = 0:2, ordered = TRUE),
      confidence_ordered = factor(confidence, levels = 1:5, ordered = TRUE),
      # 1 = multimorbidity topic, 0 = single-condition topics
      multimorbidity = as.numeric(topic == "multimorbidity"),
      # 1 = fully correct answer (accuracy 2), 0 = accuracy 0 or 1
      fully_correct  = as.numeric(accuracy == 2)
    )
}

# The analysis populations, from the prepared data. 02_flow_chart.R counts them
# and 03_analysis.R analyses them, so both use this one definition.
make_populations <- function(arena_data) {
  list(
    main         = filter(arena_data, in_analysis_set == 1),
    low_effort   = filter(arena_data, in_analysis_set == 1,
                          low_effort_participant == 0),
    per_protocol = filter(arena_data, in_analysis_set == 1, per_protocol == 1),
    correct_only = filter(arena_data, in_analysis_set == 1, accuracy == 2)
  )
}

# ---- Data checks ------------------------------------------------------------
# Returns one row per check: check, pass, n_failing, detail, action
# (action "stop" = the analysis must not run; "note" = report only).
run_checks <- function(arena_data) {
  check_list <- list()
  add_check <- function(check, failing_rows, action = "stop", detail = "") {
    n_failing <- sum(failing_rows, na.rm = TRUE)
    check_list[[length(check_list) + 1]] <<- tibble(
      check = check, pass = n_failing == 0, n_failing = n_failing,
      detail = detail, action = action)
  }
  not_binary <- function(values, allow_missing = FALSE) {
    if (allow_missing) !is.na(values) & !values %in% c(0, 1)
    else is.na(values) | !values %in% c(0, 1)
  }
  in_analysis <- arena_data$in_analysis_set == 1

  add_check("ai_c is +0.5 or -0.5",
            is.na(arena_data$ai_c) | !arena_data$ai_c %in% c(-0.5, 0.5))
  add_check("period is 1 or 2",
            is.na(arena_data$period) |
              !as.character(arena_data$period) %in% c("1", "2"))
  add_check("topic is one of the 7 topics", is.na(arena_data$topic))
  add_check("vignette is one of the 14 vignettes", is.na(arena_data$vignette))
  vignettes_in_two_topics <- arena_data |> distinct(vignette, topic) |>
    count(vignette) |> filter(n > 1)
  add_check("each vignette belongs to one topic",
            rep(TRUE, nrow(vignettes_in_two_topics)),
            detail = paste(vignettes_in_two_topics$vignette, collapse = ", "))
  add_check("in_analysis_set is 0/1", not_binary(arena_data$in_analysis_set))
  add_check("per_protocol is 0/1", not_binary(arena_data$per_protocol))
  add_check("low_effort_participant is 0/1",
            not_binary(arena_data$low_effort_participant))
  clinicians_varying_low_effort <- arena_data |>
    distinct(clinician, low_effort_participant) |> count(clinician) |>
    filter(n > 1)
  add_check("low_effort_participant constant within clinician",
            rep(TRUE, nrow(clinicians_varying_low_effort)),
            detail = paste(clinicians_varying_low_effort$clinician, collapse = ", "))
  add_check("safe is 0/1 (or missing)",
            not_binary(arena_data$safe, allow_missing = TRUE))
  add_check("accuracy is 0, 1, 2 (or missing)",
            !is.na(arena_data$accuracy) & !arena_data$accuracy %in% 0:2)
  add_check("confidence is 1-5 (or missing)",
            !is.na(arena_data$confidence) & !arena_data$confidence %in% 1:5)
  add_check("time_sec missing where time_flag is heartbeat_fault",
            arena_data$time_flag %in% "heartbeat_fault" &
              !is.na(arena_data$time_sec))
  add_check("time_sec positive (or missing)",
            !is.na(arena_data$time_sec) & arena_data$time_sec <= 0)
  for (covariate in COVARIATES)
    add_check(paste(covariate, "not missing in the analysis set"),
              in_analysis & is.na(arena_data[[covariate]]))
  clinicians_varying_covariates <- arena_data |>
    distinct(clinician, years_experience, setting, role) |>
    count(clinician) |> filter(n > 1)
  add_check("covariates constant within clinician",
            rep(TRUE, nrow(clinicians_varying_covariates)),
            detail = paste(clinicians_varying_covariates$clinician, collapse = ", "))
  duplicate_rows <- arena_data |> count(clinician, vignette) |> filter(n > 1)
  add_check("one row per clinician and vignette", rep(TRUE, nrow(duplicate_rows)),
            detail = paste(duplicate_rows$clinician, duplicate_rows$vignette,
                           collapse = "; "))
  repeated_arm_rows <- arena_data |> count(clinician, topic, ai_c) |>
    filter(n > 1)
  add_check("at most one vignette per arm within clinician and topic",
            rep(TRUE, nrow(repeated_arm_rows)))

  # Per-protocol: a non-compliant AI vignette (no AI query) and its matched
  # manual vignette (same clinician and topic) must both be excluded.
  noncompliant_pairs <- arena_data |> filter(ai_c > 0, ai_messages %in% 0) |>
    distinct(clinician, topic) |> mutate(noncompliant_pair = TRUE)
  data_with_pairs <- arena_data |>
    left_join(noncompliant_pairs, by = c("clinician", "topic")) |>
    mutate(noncompliant_pair = coalesce(noncompliant_pair, FALSE))
  add_check("per protocol: no AI vignette without an AI query is kept",
            arena_data$ai_c > 0 & arena_data$ai_messages %in% 0 &
              arena_data$per_protocol == 1)
  add_check("per protocol: manual vignette matched to a non-compliant AI vignette is dropped",
            data_with_pairs$ai_c < 0 & data_with_pairs$noncompliant_pair &
              data_with_pairs$per_protocol == 1)
  add_check("per protocol: no AI vignette with missing ai_messages",
            arena_data$ai_c > 0 & is.na(arena_data$ai_messages) & in_analysis,
            action = "note")
  add_check("per protocol: other exclusions (analysis-set rows dropped with no non-compliant pair)",
            data_with_pairs$in_analysis_set == 1 &
              data_with_pairs$per_protocol == 0 &
              !data_with_pairs$noncompliant_pair,
            action = "note", detail = "see per_protocol_excluded_reason")
  add_check("per protocol rows are all in the analysis set",
            arena_data$per_protocol == 1 & arena_data$in_analysis_set == 0,
            action = "note")

  bind_rows(check_list)
}

stop_if_checks_fail <- function(checks) {
  failed_checks <- checks |> filter(!pass, action == "stop")
  if (nrow(failed_checks) > 0)
    stop("Data checks failed:\n",
         paste0("  - ", failed_checks$check, " (", failed_checks$n_failing,
                " rows) ", failed_checks$detail, collapse = "\n"),
         call. = FALSE)
  invisible(TRUE)
}

# ---- Model fitting -----------------------------------------------------------
# Each model is written out in 03_analysis.R and fitted once, as specified in
# the plan. The plan's non-convergence steps are not run here: a model that
# fails is flagged (converged = FALSE) so the fallback can be added later. A
# model that errors stops the script.
# Plan "Non-convergence": not converged = convergence failure reported,
# Hessian not positive definite, or standard errors cannot be estimated.
# A singular fit is NOT non-convergence.

# Fits a model and checks convergence. Warnings are kept (not printed) and
# returned with the model. target: the term(s) whose standard errors must exist.
# Usage: fit_checked(lmer(...)), fit_checked(clmm(...), target = "ai_c")
fit_checked <- function(model_call, target = "ai_c") {
  warning_messages <- character()
  model <- withCallingHandlers(
    suppressMessages(model_call),
    warning = function(warning_condition) {
      warning_messages <<- c(warning_messages,
                             conditionMessage(warning_condition))
      invokeRestart("muffleWarning")
    })
  converged <- if (inherits(model, "clmm")) {
    !conv_problems_clmm(model, target, warning_messages)
  } else {
    !conv_problems_lme4(model, target)
  }
  list(model = model, converged = converged, singular = is_singular(model),
       warnings = unique(warning_messages))
}

conv_problems_lme4 <- function(model, target) {
  convergence_messages <- c(model@optinfo$conv$lme4$messages,
                            model@optinfo$warnings |> unlist())
  convergence_messages <- convergence_messages[
    !grepl("singular", convergence_messages, ignore.case = TRUE)]
  has_failure_message <- grepl(
    "failed to converge|degenerate|Hessian|negative eigenvalue",
    convergence_messages, ignore.case = TRUE)
  std_errors <- tryCatch(sqrt(diag(as.matrix(vcov(model)))),
                         error = function(error) NA)
  # terms lme4 dropped are not checked
  std_errors <- std_errors[intersect(target, names(std_errors))]
  any(has_failure_message) || model@optinfo$conv$opt != 0 ||
    any(!is.finite(std_errors))
}

# clmm reports a failure of its inner loop (updating the random effects) only
# as a warning, so the warnings are checked too.
conv_problems_clmm <- function(model, target, warning_messages) {
  hessian_eigenvalues <- tryCatch(
    eigen(model$Hessian, only.values = TRUE)$values,
    error = function(error) NA)
  std_errors <- tryCatch(
    suppressWarnings(summary(model))$coefficients[target, "Std. Error"],
    error = function(error) NA)
  inner_loop_failed <- any(grepl("iteration limit|step factor",
                                 warning_messages, ignore.case = TRUE))
  model$optRes$convergence != 0 || inner_loop_failed ||
    any(!is.finite(hessian_eigenvalues)) || any(hessian_eigenvalues <= 0) ||
    any(!is.finite(std_errors))
}

is_singular <- function(model) {
  if (inherits(model, "merMod")) return(lme4::isSingular(model))
  variances <- unlist(lapply(model$ST, function(std_dev) std_dev^2))
  any(variances < 1e-4)
}

# ---- Extract the AI vs manual effect -----------------------------------------
# Both take one or more terms and return one row per term: term, estimate,
# lower, upper, p_value on the reported (exponentiated) scale.

# Linear mixed model on log time: Kenward-Roger t interval and p-value, as in
# the plan's code. Gives a ratio of geometric mean times.
kr_ratio <- function(model, terms) {
  coefficients <- summary(model, ddf = "Kenward-Roger")$coefficients[
    terms, , drop = FALSE]
  half_width <- qt(0.975, coefficients[, "df"]) * coefficients[, "Std. Error"]
  tibble(term = terms,
         estimate = exp(unname(coefficients[, "Estimate"])),
         lower = exp(unname(coefficients[, "Estimate"] - half_width)),
         upper = exp(unname(coefficients[, "Estimate"] + half_width)),
         p_value = unname(coefficients[, "Pr(>|t|)"]))
}

# The sum of several terms of a linear mixed model on log time, for example
# arm + interaction (the AI effect where the 1-or-0 flag is 1), with a
# Kenward-Roger interval and p-value. Returns one row, as kr_ratio does.
kr_ratio_sum <- function(model, terms) {
  weights <- setNames(numeric(length(lme4::fixef(model))),
                      names(lme4::fixef(model)))
  weights[terms] <- 1
  combination <- lmerTest::contest(model, weights, joint = FALSE,
                                   ddf = "Kenward-Roger", confint = TRUE)
  tibble(term = paste(terms, collapse = " + "),
         estimate = exp(combination$Estimate),
         lower = exp(combination$lower),
         upper = exp(combination$upper),
         p_value = combination[["Pr(>|t|)"]])
}

# Logistic or proportional odds mixed model: Wald interval and p-value. Gives
# an odds ratio.
wald_ratio <- function(model, terms) {
  coefficients <- suppressWarnings(summary(model))$coefficients[
    terms, , drop = FALSE]
  half_width <- qnorm(0.975) * coefficients[, "Std. Error"]
  tibble(term = terms,
         estimate = exp(unname(coefficients[, "Estimate"])),
         lower = exp(unname(coefficients[, "Estimate"] - half_width)),
         upper = exp(unname(coefficients[, "Estimate"] + half_width)),
         p_value = unname(coefficients[, "Pr(>|z|)"]))
}

# ---- Model log --------------------------------------------------------------
# Appends one model to the model log: a header (name, convergence, warnings),
# the model summary as R prints it (Kenward-Roger for the linear mixed models,
# to match the reported results), then every fixed effect except the intercept
# (and, for ordinal models, the cut-points) on the reported scale.
write_model_log <- function(fit, name, path) {
  model <- fit$model
  old_options <- options(width = 100)
  on.exit(options(old_options))
  if (inherits(model, "lmerMod")) {
    model_summary <- summary(model, ddf = "Kenward-Roger")
    effects <- kr_ratio(model, setdiff(names(lme4::fixef(model)),
                                       "(Intercept)"))
    scale_text <- paste("Time ratios (exponentiated coefficients),",
                        "Kenward-Roger 95% confidence intervals")
  } else {
    model_summary <- suppressWarnings(summary(model))
    effect_terms <- if (inherits(model, "clmm")) names(model$beta) else
      setdiff(names(lme4::fixef(model)), "(Intercept)")
    effects <- wald_ratio(model, effect_terms)
    scale_text <- paste("Odds ratios (exponentiated coefficients),",
                        "Wald 95% confidence intervals")
  }
  effects_text <- effects |>
    mutate(across(c(estimate, lower, upper), ~ sprintf("%.3f", .x)),
           p_value = if_else(p_value < 0.001, "<0.001",
                             sprintf("%.3f", p_value)))
  warnings_text <- if (length(fit$warnings) == 0) "none" else
    paste(gsub("\\s+", " ", fit$warnings), collapse = " | ")
  log_lines <- c(
    strrep("=", 78), name, strrep("=", 78),
    sprintf("Converged: %s. Singular fit: %s.", fit$converged, fit$singular),
    paste("Warnings:", warnings_text), "",
    # lme4's "correlation matrix not shown" note is a message: dropped
    suppressMessages(capture.output(print(model_summary))), "",
    scale_text,
    capture.output(print(as.data.frame(effects_text), row.names = FALSE)),
    "", "")
  cat(log_lines, file = path, sep = "\n", append = TRUE)
}

# ---- Data source ------------------------------------------------------------
# Which file the analysis used: full path, date last modified, MD5 checksum
# (a fingerprint that changes if any byte of the file changes), rows and
# clinicians. Returns a named character vector.
describe_data_source <- function(path, data) {
  c(data_file = normalizePath(path),
    data_modified = format(file.mtime(path), "%Y-%m-%d %H:%M"),
    data_md5 = unname(tools::md5sum(path)),
    data_rows = as.character(nrow(data)),
    data_clinicians = as.character(n_distinct(data$clinician)))
}

# Predicted typical (geometric mean) time per arm in minutes, averaged over the
# data as in the plan's code.
predicted_minutes <- function(model, data) {
  if (is.null(model)) return(tibble(pred_min_ai = NA_real_,
                                    pred_min_manual = NA_real_,
                                    pred_min_diff = NA_real_))
  typical_minutes <- sapply(c(manual = -0.5, ai = 0.5), function(arm_value) {
    new_data <- data
    new_data$ai_c <- arm_value
    exp(mean(predict(model, newdata = new_data, re.form = NA))) / 60
  })
  tibble(pred_min_ai = typical_minutes[["ai"]],
         pred_min_manual = typical_minutes[["manual"]],
         pred_min_diff = typical_minutes[["manual"]] - typical_minutes[["ai"]])
}

# ---- Participant flow --------------------------------------------------------
# Responses and clinicians by arm for one row of the flow table. A clinician
# is counted in an arm if they have at least one response in it; the total
# counts each clinician once.
count_arms <- function(data, step, kind) {
  tibble(step = step, kind = kind,
         ai_clinicians = n_distinct(data$clinician[data$ai_c > 0]),
         ai_responses = sum(data$ai_c > 0),
         manual_clinicians = n_distinct(data$clinician[data$ai_c < 0]),
         manual_responses = sum(data$ai_c < 0),
         total_clinicians = n_distinct(data$clinician),
         total_responses = nrow(data))
}

# One count_arms() row per value of a column (for example the exclusion
# reason). labels renames values; other values are shown as they are.
count_arms_by <- function(data, column, step_prefix, kind, labels = c()) {
  values <- coalesce(as.character(data[[column]]), "not recorded")
  map(sort(unique(values)), function(value) {
    label <- if (value %in% names(labels)) labels[[value]] else value
    count_arms(data[values == value, ], paste0(step_prefix, label), kind)
  }) |> bind_rows()
}

# Clinicians in before with no responses at all in after (after is a subset
# of before). Total only: the arm columns are left blank.
count_lost <- function(before, after) {
  tibble(step = "Clinicians with no responses left", kind = "detail",
         total_clinicians = n_distinct(before$clinician) -
           n_distinct(after$clinician))
}

# ---- Descriptives per arm ----------------------------------------------------
# One row, one column per value, prefixed ai_ / manual_.
describe_arms <- function(data, outcome) {
  summarise_arm <- function(arm_data) {
    if (outcome == "time") {
      minutes <- arm_data$time_min
      return(tibble(median_min = median(minutes),
                    q1_min = quantile(minutes, 0.25, names = FALSE),
                    q3_min = quantile(minutes, 0.75, names = FALSE)))
    }
    if (outcome == "safety")
      return(tibble(n_safe = sum(arm_data$safe == 1),
                    pct_safe = 100 * mean(arm_data$safe == 1)))
    score_levels <- if (outcome == "accuracy") 0:2 else 1:5
    scores <- if (outcome == "accuracy") arm_data$accuracy else arm_data$confidence
    level_counts <- list()
    for (score in score_levels) {
      level_counts[[paste0("n_", score)]] <- sum(scores == score)
      level_counts[[paste0("pct_", score)]] <- 100 * mean(scores == score)
    }
    as_tibble(level_counts)
  }
  ai_summary <- summarise_arm(filter(data, ai_c > 0))
  manual_summary <- summarise_arm(filter(data, ai_c < 0))
  bind_cols(tibble(n_ai = sum(data$ai_c > 0), n_manual = sum(data$ai_c < 0),
                   n_clinicians = n_distinct(data$clinician)),
            rename_with(ai_summary, ~ paste0("ai_", .x)),
            rename_with(manual_summary, ~ paste0("manual_", .x)))
}

# ---- One row of results_raw.csv ----------------------------------------------
# fit: from fit_checked(); estimate: from kr_ratio() or wald_ratio();
# data: the responses analysed; predictions: from predicted_minutes(), or NULL.
result_row <- function(analysis, population, outcome, effect, fit, data,
                       estimate, predictions = NULL) {
  tibble(analysis = analysis, outcome = outcome, population = population,
         effect = effect) |>
    bind_cols(estimate, describe_arms(data, outcome),
              predictions %||% tibble(.rows = 1)) |>
    mutate(converged = fit$converged, singular = fit$singular,
           # errors now stop the script; column kept for 04_results_tables.Rmd
           fit_error = NA_character_,
           model_formula = deparse1(formula(fit$model)),
           warnings = paste(gsub("\\s+", " ", fit$warnings), collapse = " | "))
}
