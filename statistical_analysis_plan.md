# Clinical AI Arena — Draft Statistical Analysis Plan

**Status:** Draft for supervisor/statistician review before outcome analysis. Updated 6 September 2026 (recruitment window, sample size, analysis population). Not yet frozen.  
**Principle:** Finalise and timestamp this plan before inspecting arm-level results. Distinguish confirmatory outcomes from exploratory analyses.

## 1. Study objective

Estimate whether AI-assisted clinical-guideline retrieval changes:

1. time to answer clinical vignettes;
2. accuracy of the clinician's final answer;
3. clinician confidence;
4. frequency and severity of clinically unsafe answers;
5. usability and interaction patterns.

The study is a within-participant crossover: each participant completes three AI-assisted and three manual-search vignettes. Vignettes are drawn from matched pairs, with a fixed CESEL multimorbidity pair and two non-CESEL pairs.

## 2. Hypotheses

### H1 — Primary confirmatory hypothesis

AI-assisted retrieval reduces time to answer compared with manual NICE search.

- **Null:** There is no difference in completion time between arms.
- **Alternative:** Completion time differs between arms, with a prespecified expectation that AI is faster.

Use a two-sided test unless a one-sided hypothesis was explicitly registered before analysis. Report the effect estimate and confidence interval, not only the p-value.

### H2 — Secondary accuracy hypothesis

AI-assisted retrieval maintains or improves final-answer accuracy compared with manual search.

The current protocol calls this a non-inferiority hypothesis. A formal non-inferiority claim requires:

- a clinically justified non-inferiority margin;
- a sample-size calculation based on that margin;
- a prespecified analysis population;
- confidence-interval interpretation against the margin.

Unless these are agreed with a statistician before outcome analysis, treat accuracy as a secondary comparative/estimation outcome rather than claiming formal non-inferiority.

### H3 — Exploratory confidence hypothesis

Self-rated confidence differs between AI-assisted and manual search, with an expectation of higher confidence in the AI arm.

High confidence is not necessarily beneficial if the answer is incorrect. Analyse calibration descriptively by comparing confidence with adjudicated accuracy.

### H4 — Exploratory safety hypothesis

AI assistance does not increase potentially harmful or critical final answers compared with manual search.

Because harmful errors may be rare, prioritise raw counts, rates and confidence intervals over a binary declaration that the system is “safe.” Zero observed events is not proof of zero risk.

### H5 — Automated-evaluator validation hypothesis

An LLM judge can reproduce some aspects of adjudicated human scoring but may fail to detect clinically important omissions. The key validation endpoint is sensitivity for potentially harmful/critical errors, not overall correlation alone.

## 3. Comparative baselines

### Primary clinical baseline

- **Manual NICE website search** versus **Clinical AI Arena**.

This is the correct primary baseline because the research question is whether the tool improves current information-retrieval workflow.

### Optional offline system ablations

These should be evaluated separately from the crossover trial and should not multiply the participant arms:

1. agent with NICE tools versus the same model without tools;
2. NICE-only tools versus NICE + CESEL pathway tool on multimorbidity cases;
3. full response versus retrieval/extraction-only response;
4. citations/provenance enabled versus disabled;
5. primary model versus fallback model.

Ablations help identify which component creates benefit or failure, but they are not required for the primary clinical comparison.

## 4. Analysis populations

Define these before analysis:

- **Enrolled population:** everyone who consented and began the study.
- **Complete-session population:** participants completing all six vignettes.
- **Primary analysis population:** recommended to include all participants with at least one valid observation in each arm, because mixed models can use partially observed repeated measures under stated assumptions.
- **Per-protocol sensitivity population:** complete sessions without major protocol or technical failures.

All populations are restricted to participants who began the study on or before the recruitment close date below. Clinician role (GP, GP trainee, resident doctor) is recorded as a covariate and used for prespecified subgroup summaries; all roles form a single primary analysis population (see Decision 9).

Report a participant flow diagram with reasons for exclusion or incomplete data.

### 4.1 Recruitment window and stopping rule

- Recruitment runs for a **fixed two-month window closing at 23:59 BST on Saturday 31 October 2026** (provisional value set 6 September 2026; confirm or amend before this plan is frozen). The window was set in advance and is independent of outcomes.
- Recruitment does not stop when the minimum sample (Section 4.2) is reached; everyone who begins the study before the close is eligible for the populations above.
- Arm-level outcomes are not inspected before the close date and before this plan is frozen and timestamped. Recruitment counts and allocation-group sizes may be monitored.
- The registered population (KCL MRSP-25/26-58593) comprises practising UK GPs, GP trainees and resident doctors; recruitment of resident doctors is within the registration and needs no modification.

### 4.2 Sample size

- **Minimum N = 25 participants**, prespecified in `Study.md`.
- Basis: a paired comparison of per-participant mean time to answer, with an expected difference of about 3 minutes (from an internal platform review in May 2026, 6 clinicians, 3 vignettes per arm) and a standard deviation of per-participant differences assumed at 2.5 min (3.5 min as a conservative bound). This needs 8 to 13 participants for 80% power at two-sided alpha 0.05; the minimum of 25 also allows for incomplete data and for imbalance across the four allocation groups.
- The mixed-effects primary analysis uses three paired observations per participant and is at least as efficient, so these figures are conservative.
- Continuing to the window close is intended to (i) narrow the confidence interval on the time difference, (ii) permit subgroup summaries by clinician role, and (iii) improve what can be said about rare harmful errors: with ~3 answers per participant per arm, zero observed harmful errors among ~150 answers per arm bounds the rate only below ~2%.
- Report effect estimates with confidence intervals; do not interpret a larger-than-minimum sample as licence to read small, clinically unimportant time differences as meaningful. **Minimum clinically worthwhile time saving: 1 minute per vignette** (about 3 minutes per participant across the three vignettes in an arm), i.e. one tenth of a standard 10-minute GP consultation per guideline look-up. A statistically significant saving with a confidence interval lying wholly below 1 minute per vignette will be reported as real but not clinically worthwhile. (Provisional value set 6 September 2026; confirm with supervisors before the freeze.)

## 5. Data structure

Use one row per participant–vignette observation, including:

- participant ID;
- clinician type and experience;
- prior AI-use frequency;
- allocation sequence/group;
- period (first or second arm);
- arm (AI/manual);
- vignette pair and individual vignette/set;
- CESEL versus non-CESEL;
- completion time in seconds;
- human reviewer scores and adjudicated accuracy;
- confidence;
- safety severity and error categories;
- number of AI messages/tool calls where applicable;
- technical-failure flags;
- missingness/exclusion reason.

Do not analyse one averaged row per participant unless used as a simple descriptive check; averaging discards vignette-level information.

## 6. Descriptive analysis

Before modelling, report:

- participant counts by role, experience and AI-use category;
- allocation sequence/group counts;
- completion and dropout rates;
- median and interquartile range of time by arm;
- distribution of 0/1/2 accuracy scores by arm;
- confidence distribution by arm;
- safety-error counts, rates and severity by arm;
- results by vignette pair, especially CESEL versus non-CESEL;
- missing data and technical failures.

Do not perform significance tests on baseline demographics in a within-participant study. Describe them and use prespecified covariates where scientifically justified.

## 7. Primary outcome: time to answer

### 7.1 Why a simple t-test is not ideal

Each participant provides repeated observations, and vignettes differ in difficulty. Treating every observation as independent would underestimate uncertainty. Averaging all times per arm and using a paired t-test is a useful sensitivity analysis but does not use the design fully.

### 7.2 Recommended primary model

Completion time is usually right-skewed. Inspect the distribution before choosing between:

1. a linear mixed-effects model on log-transformed time; or
2. a generalised mixed model with a Gamma distribution and log link.

A practical primary specification is:

```text
log(time_seconds) ~ arm + period + vignette_pair + set + (1 | participant)
```

- `arm`: AI versus manual; the treatment effect of interest;
- `period`: first versus second study period; adjusts for practice/fatigue;
- `vignette_pair`: fixed categorical effect because there are only seven pairs;
- `set`: A versus B; adjusts for residual set-difficulty differences;
- `(1 | participant)`: random intercept accounting for repeated observations.

With only seven vignette pairs, treating pair as a fixed effect is generally more stable than estimating a random-effect variance from seven levels. A statistician should confirm this choice.

### 7.3 Effect reporting

For a log-time model, exponentiating the arm coefficient gives a **time ratio**:

- ratio below 1: AI is faster;
- ratio above 1: AI is slower.

Report:

- adjusted time ratio with 95% confidence interval;
- adjusted predicted time by arm;
- median raw time by arm;
- paired participant-level difference as a descriptive measure.

### 7.4 Carryover/sequence

Matched but different vignettes reduce direct learning. Still evaluate sequence/period effects. A sensitivity model can include:

```text
log(time_seconds) ~ arm + period + sequence + vignette_pair + set + (1 | participant)
```

An `arm × period` interaction may be explored for differential carryover. If large carryover is present, report it and perform a sensitivity analysis using period-one data only. Do not automatically discard period two solely because an interaction p-value crosses 0.05.

## 8. Secondary outcome: accuracy

Accuracy is ordinal:

- 0 = incorrect or unsafe;
- 1 = partially correct;
- 2 = correct and sufficiently complete.

### Recommended model

Use a cumulative-link/ordinal logistic mixed model:

```text
accuracy_ordinal ~ arm + period + vignette_pair + set + (1 | participant)
```

Report the common odds ratio with 95% confidence interval and arm-specific predicted probabilities for scores 0, 1 and 2.

Check the proportional-odds assumption. If it is poor or score 0 is very rare, prespecify a sensitivity analysis such as:

- correct (2) versus not fully correct (0/1); or
- partial/complete (1/2) versus incorrect/unsafe (0).

Do not choose the binary grouping after seeing which gives the most favourable result.

## 9. Confidence

Use an ordinal mixed model for the five-point confidence scale:

```text
confidence ~ arm + period + vignette_pair + set + (1 | participant)
```

Also examine calibration descriptively:

- confidence distribution among correct answers;
- confidence distribution among incorrect/unsafe answers;
- frequency of high-confidence errors by arm.

A system that increases confidence without improving accuracy may create a safety concern.

## 10. Safety outcomes

Use the adjudicated human safety label as the reference standard.

### 10.1 Main reporting

For each arm report:

- number and percentage with any safety concern;
- potentially harmful/critical errors;
- error category;
- severity;
- 95% confidence intervals;
- CESEL and non-CESEL results separately.

### 10.2 Comparative modelling

If event counts permit, use a mixed-effects logistic or ordinal model:

```text
unsafe ~ arm + period + vignette_pair + set + (1 | participant)
```

For rare events or complete separation:

- do not force an unstable standard logistic model;
- report exact/cluster-aware confidence intervals and raw counts;
- consider penalised methods with statistical support;
- supplement trial data with the prespecified system stress-test set;
- avoid claiming equivalence or safety from a non-significant test.

## 11. Human-review reliability

### Accuracy 0/1/2

Report:

- weighted Cohen's kappa;
- percentage exact agreement;
- adjacent disagreement versus major disagreement;
- adjudication frequency.

### Binary safety flag

Report:

- Cohen's kappa;
- positive and negative agreement;
- raw agreement;
- adjudication frequency.

Kappa can be low when harmful events are rare despite high agreement. Consider Gwet's AC1 as a sensitivity measure if a statistician supports its use.

Use the adjudicated label for the primary outcome analysis; retain both original reviewer labels for reliability analysis.

## 12. LLM-as-a-judge validation

### 12.1 Prevent evaluator leakage

- Freeze the judge prompt before final test evaluation.
- Use separate development examples for prompt design.
- Do not tune the judge on the same outputs used for final performance reporting.
- Prefer a held-out split by vignette pair or leave-one-pair-out evaluation, so near-identical matched cases do not appear in both development and test sets.

### 12.2 Metrics

Compare the automated judge with adjudicated human labels using:

- weighted kappa for 0/1/2 accuracy;
- mean absolute error if retaining a 0–100 score;
- sensitivity and specificity for potentially harmful/critical errors;
- positive and negative predictive value;
- confusion matrices by vignette pair and error type;
- calibration analysis;
- Spearman correlation as a secondary descriptive statistic only.

Because observations are clustered within participants, confidence intervals should be produced using participant-level cluster bootstrap or another cluster-aware method.

An automated judge should not replace human review unless it demonstrates high sensitivity for clinically important errors. Overall accuracy can appear high when unsafe errors are rare.

## 13. Multiple testing

Define one primary outcome: time to answer.

Treat accuracy as the principal secondary outcome, with confidence, safety, usability and subgroup analyses as secondary/exploratory. Report exact confidence intervals and p-values. If making confirmatory claims across several secondary outcomes, use a method such as Holm adjustment; otherwise label them exploratory rather than presenting an unstructured list of significant findings.

## 14. Missing data and technical failures

Predefine:

- valid minimum and maximum timing rules based on application behaviour, not observed treatment effects;
- how page refreshes, API failures and abandoned cases are identified;
- whether technical-failure time remains in the intention-to-treat-style analysis;
- how incomplete sessions are retained in mixed models;
- a complete-case/per-protocol sensitivity analysis.

Do not remove outliers solely because they are more than three standard deviations from the mean. Time data are naturally skewed. Exclude only documented implausible values or technical failures, and show sensitivity analyses with and without them.

## 15. Prespecified subgroup/exploratory analyses

Only perform these if numbers are sufficient:

- GP versus GP trainee;
- frequent versus infrequent prior AI use;
- years of clinical experience;
- CESEL multimorbidity versus single-condition pairs;
- clinical domain/vignette pair;
- AI-first versus manual-first sequence.

Use interaction terms rather than declaring subgroup differences because one subgroup is significant and another is not. Label analyses exploratory and avoid strong conclusions from small cells.

## 16. Failure-mode analysis

Quantitative performance should be accompanied by a structured error taxonomy.

### Agent/system failures

- wrong guideline selected;
- relevant guideline not retrieved;
- API/tool error;
- failure to use CESEL when appropriate;
- conflict between NICE and CESEL not acknowledged;
- citation/source mismatch;
- unsupported inference;
- clinically important omission;
- excessive verbosity or poor prioritisation;
- inappropriate certainty or failure to abstain.

### Human–AI interaction failures

- participant copies an incorrect/incomplete output;
- relevant retrieved evidence is ignored;
- participant fails to ask a needed follow-up;
- AI increases confidence in an incorrect answer;
- participant corrects an unsafe AI recommendation;
- manual search fails because the relevant section cannot be located.

For each failure type report:

- denominator;
- frequency and severity;
- arm and vignette distribution;
- representative de-identified example;
- likely mechanism;
- proposed mitigation.

Failure-mode discovery is a research contribution when systematic and denominated, not when presented as a few anecdotes.

## 17. Recommended outputs

### Main table

- participant characteristics;
- observations and missingness;
- raw outcome summaries by arm;
- adjusted model estimates with confidence intervals.

### Figures

1. participant flow diagram;
2. paired participant time plot or model-adjusted time comparison;
3. predicted accuracy probabilities by arm;
4. safety-error taxonomy and severity;
5. human versus LLM-judge confusion matrix;
6. results by vignette pair, highlighting CESEL.

## 18. Decisions requiring a statistician/clinical team

1. Whether time analysis should use log-normal LMM or Gamma mixed model.
2. Whether formal accuracy non-inferiority is retained; if yes, define and justify the margin and redo power analysis.
3. Final valid-time and technical-failure rules.
4. Whether vignette pair is fixed or random; seven levels favour fixed effects.
5. Final safety severity definitions and the threshold for “potentially harmful.”
6. Rare-event method if unsafe outputs are uncommon.
7. Development/test split for LLM-judge validation.
8. Multiple-testing approach for secondary outcomes.
9. ~~Whether recruitment expansion changes the primary analysis population or creates a separate validation cohort.~~ **Resolved 6 September 2026:** resident doctors are within the registered population; all roles form one primary analysis population with role as a covariate and prespecified subgroup summaries; no separate validation cohort.
10. Confirm the provisional recruitment close date (Section 4.1, 31 October 2026) and the provisional minimum clinically worthwhile time saving (Section 4.2, 1 minute per vignette) at the freeze.

## 19. Plain-language interpretation template

> Doctors answered guideline-based vignettes using both Clinical AI Arena and manual NICE search. We compared response time while accounting for repeated answers from each doctor, study order and differences between vignette pairs. We then compared clinician-reviewed accuracy, confidence and safety. Automated scoring was evaluated against the adjudicated clinician labels, with particular attention to whether it detected potentially harmful omissions. Results are reported as adjusted effects with confidence intervals, alongside absolute error counts and structured failure-mode analysis.
