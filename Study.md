# Clinical Arena — Study Design

## Research Question

Does AI-assisted clinical guideline retrieval reduce the time to find evidence-based recommendations compared to manual search of the NICE website, while maintaining answer accuracy?

## Hypotheses

- **H1 (primary):** AI-assisted search is faster than manual NICE website search for answering clinical questions based on NICE guidelines.
- **H2:** Answer accuracy is non-inferior with AI-assisted search compared to manual search.
- **H3 (exploratory):** Participant confidence is higher when using the AI assistant.

## Study Design

**Randomised, counterbalanced, crossover trial** with matched clinical vignettes.

| Design element | Description |
|----------------|-------------|
| Type | Within-subjects crossover (AB/BA) |
| Arms | AI-assisted guideline search vs Manual NICE website search |
| Vignettes | 14 in the bank (7 matched pairs). Each participant sees **6** — 3 per arm (2 randomly selected non-CESEL pairs + 1 fixed CESEL mLTC pair) |
| Randomisation | Deterministic hash-based: 4 groups (arm order × vignette set) plus per-participant selection of which non-CESEL pairs are shown |
| Primary outcome | Time to answer (seconds) |
| Secondary outcomes | Answer accuracy, self-rated confidence |

### Why crossover?

Each participant completes both arms, serving as their own control. This eliminates between-subject variability (clinical experience, familiarity with NICE, search speed) which would otherwise require a much larger sample size in a parallel-group design.

### Matched vignette pairs

A standard crossover with the same vignettes in both arms introduces a **learning confound** — participants who see a pneumonia case in Arm 1 already know the answer when they encounter it again in Arm 2. This artificially inflates performance in the second arm regardless of method.

To eliminate this, we use **matched vignette pairs**. Each pair covers the same clinical area and guideline but with a different patient:

| Pair | Set A (patient) | Set B (patient) | Guideline |
|------|----------------|----------------|-----------|
| 1 | CAP — penicillin allergy, low-moderate severity | CAP — high severity, COPD | NG250 |
| 2 | T2DM — new diagnosis, HF + CKD | T2DM — second-line, CVD + declining eGFR | NG28 |
| 3 | Depression — first moderate-severe episode | Depression — mild, prefers no medication | NG222 |
| 4 | Hypertension — with diabetes, age 48 | Hypertension — Black African heritage, age 62 | NG136 |
| 5 | AKI — dehydration, ACEi + diuretics | AKI — post-op, contrast + NSAID | NG148 |
| 6 | Asthma child — step-up from SABA | Asthma adult — uncontrolled on low-dose ICS | NG245 |
| 7 | mLTC — T2DM + CKD + HTN review | mLTC — T2DM + HTN + established CVD | CESEL mLTC (NG28/136/CKD + SEL lipids) |

Participants never see the same patient twice. Knowing the answer to "pneumonia with penicillin allergy" does not help with "high-severity pneumonia in a COPD patient" — both require the same guideline but different sections.

### Per-participant vignette selection

Showing all 7 pairs to every participant would make each session too long (14 vignettes). Instead, each participant is shown **3 pairs per arm (6 vignettes total)**:

- **2 non-CESEL pairs**, drawn at random from the pool of 6 (pairs 1–6), and
- **1 fixed CESEL multimorbidity pair** (pair 7), which every participant completes and which always appears **last** in each arm.

Selection is **deterministic per participant ID** (seeded hash), so the same ID always yields the same pairs and the study is fully reproducible. Crossover matching is preserved: whichever non-CESEL pairs are drawn, the participant sees Set A of that pair in one arm and the matched Set B in the other — same clinical domain, different patient. This spreads coverage of the 6 non-CESEL clinical areas across the sample while guaranteeing that every participant contributes data on the integrated multimorbidity (CESEL) case.

### Why include a CESEL multimorbidity pair?

Pairs 1–6 test single-condition guideline retrieval. Real primary care is increasingly about **multiple long-term conditions (mLTC)**, where guidance must be synthesised across several NICE guidelines. Pair 7 uses the **Clinical Effectiveness South East London (CESEL) mLTC prompt sheets**, which integrate the NICE hypertension, type 2 diabetes, CKD and SEL lipid-management pathways into a single cardiorenal-metabolic review. In the AI arm the assistant can call a dedicated CESEL pathway tool; in the manual arm participants must reconcile the underlying guidelines themselves. Fixing this pair for all participants ensures the multimorbidity comparison is powered.

### Counterbalancing (4 groups)

Participants are assigned to one of 4 groups to balance both arm order and vignette set allocation:

| Group | Arm 1 | Vignette set | Arm 2 | Vignette set |
|-------|-------|-------------|-------|-------------|
| 1 | AI | Set A | Manual | Set B |
| 2 | Manual | Set A | AI | Set B |
| 3 | AI | Set B | Manual | Set A |
| 4 | Manual | Set B | AI | Set A |

This controls for:
- **Period effect** (fatigue, practice) — balanced by arm order
- **Set difficulty** — balanced by which set pairs with which arm
- **Learning effect** — eliminated by matched pairs (different patients across arms)

### Randomisation method

Group assignment is deterministic based on participant ID:

```
group = MD5(participant_id) mod 4
```

A second, independent hash of the participant ID selects **which 2 of the 6 non-CESEL pairs** that participant is shown (the CESEL pair is always included). Both steps are reproducible (same ID always gets the same group and the same pairs) and do not require a central randomisation service. For a definitive study, block randomisation with allocation concealment would be preferred.

**Limitation:** With small sample sizes, hash-based allocation may produce imbalanced groups. Monitor group sizes during recruitment and consider re-assigning if severe imbalance occurs.

## Population

### Inclusion criteria
- General Practitioners (GPs), GP trainees and resident doctors practising in the UK — the
  registered population under KCL minimal-risk registration MRSP-25/26-585933 and the primary
  population of interest (updated 31 August 2026; an earlier draft restricted inclusion to
  registered GPs and wrongly excluded trainees)
- Currently practising (at least 1 clinical session per week)

### Exclusion criteria
- Medical students (different baseline knowledge)
- Doctors who have previously used AI-assisted clinical guideline tools

### Why GPs?
- Encounter the widest range of clinical conditions across all vignette areas
- Are the primary users of NICE guidelines in everyday clinical practice
- Represent the largest single group of potential users of this technology
- Recruiting from one profession reduces between-subject variability, improving statistical power
- Results are directly actionable — if AI helps GPs find guidelines faster, it has immediate practical implications

### Sampling strategy
**Convenience sampling** from GP practices and professional networks. This limits generalisability; record clinician role, years of experience and practice setting as covariates and report subgroup results by role.

## Outcome Measures

### Primary: Time to answer
- Measured in seconds from clicking "Begin" (after reading the vignette) to clicking "Submit Answer"
- Includes time spent searching/chatting, reading guidelines, and writing the answer
- Clock runs continuously — no pausing

### Secondary: Answer accuracy
- Free-text answers assessed by two independent clinical reviewers against a marking rubric
- Rubric based on the NICE guideline recommendation for each vignette
- Scored on a scale: 0 (incorrect/unsafe), 1 (partially correct), 2 (correct and complete)
- Inter-rater reliability assessed with Cohen's kappa

### Secondary: Confidence
- Self-rated on a 5-point ordinal scale: Very unsure → Very confident
- Collected immediately after each answer

### Exploratory: Chat interaction patterns (AI arm only)
- Number of messages sent to the AI
- Types of questions asked
- Whether participants rephrase or follow up
- Stored in the results JSON for qualitative analysis

## Sample Size Justification

### Source of the assumptions
An internal review of the study platform in May 2026 (6 clinicians of 5–16 years' experience, 3 vignettes per arm, 36 completed scenarios; `archive/streamlit/evals/2026-05-17/`) recorded mean total completion time of 5.0 min with the agent versus 8.0 min with manual search. That ~3-minute per-participant difference is the expected effect below. The spread of per-participant differences was not estimated from that review; 2.5 min is an assumption and 3.5 min is used as a conservative upper bound.

### Assumptions
- Expected per-participant time difference (mean over the 3 vignettes in each arm): ~3 minutes (AI faster)
- SD of per-participant paired differences: 2.5 min (assumed) to 3.5 min (conservative)
- Standardised effect: d ≈ 1.2 down to d ≈ 0.85
- Alpha: 0.05 (two-tailed); target power: 80%

### Calculation (paired comparison of per-participant mean times)
- d = 1.2 (SD 2.5 min): **N = 8** for 80% power; N = 10 gives ~92%
- d = 0.85 (SD 3.5 min): **N = 13** for 80% power
- For reference, a moderate effect (d = 0.5) would need N ≈ 34, and d = 0.4 would need N ≈ 52

The primary analysis is a mixed-effects model on vignette-level times (see analysis plan). Each participant contributes 3 paired observations; the mixed model is at least as efficient as the paired comparison above, so these figures are conservative for the primary analysis.

### Minimum sample and recruitment rule
**Minimum N = 25**, which covers the primary comparison under either spread assumption, allows for incomplete data (~20%) and for imbalance across the four hash-based allocation groups (~6 per group).

Recruitment does **not** stop at the minimum. It runs for a **fixed two-month window closing in October 2026** (provisionally 31 October 2026; see `statistical_analysis_plan.md` §4.1), set in advance and independent of outcomes. Arm-level outcomes are not inspected until the analysis plan is frozen. Continuing beyond the minimum is deliberate because:
- precision on the time difference improves (95% CI half-width ≈ ±1.0 min at N = 25 vs ≈ ±0.7 min at N = 51, assuming SD 2.5 min);
- subgroup analyses by clinician role (GP, GP trainee, resident doctor) need the extra participants;
- safety errors are rare: with 3 answers per participant per arm, N = 51 gives ~153 answers per arm, for which zero observed harmful errors bounds the rate only below ~2%. More participants are needed to say anything useful about harmful-error frequency.

Every participant contributes the fixed CESEL multimorbidity pair plus 2 of the 6 non-CESEL pairs, so each non-CESEL clinical area is covered by roughly a third of the sample.

## Statistical Analysis Plan

### Primary analysis

Linear mixed-effects model:

```
time ~ arm + period + (1 | participant) + (1 | vignette_pair)
```

- `arm` (fixed): AI vs Manual — **the treatment effect of interest**
- `period` (fixed): first arm vs second arm — controls for learning/fatigue across the study
- `(1 | participant)` (random): accounts for individual differences in speed
- `(1 | vignette_pair)` (random): accounts for some clinical areas being harder than others

The coefficient for `arm` estimates the average time difference between AI and manual search, adjusted for period and individual/vignette variability.

### Carryover test

Add an `arm × period` interaction to check for differential carryover:

```
time ~ arm * period + (1 | participant) + (1 | vignette_pair)
```

If significant, the crossover design assumptions are violated and results should be interpreted with caution (analyse period 1 data only as a parallel comparison).

### Secondary analyses

**Accuracy:** Ordinal logistic mixed-effects model (0/1/2 scoring)
```
accuracy ~ arm + period + (1 | participant) + (1 | vignette_pair)
```

**Confidence:** Ordinal logistic mixed-effects model (5-point scale)
```
confidence ~ arm + period + (1 | participant) + (1 | vignette_pair)
```

### Sensitivity analyses
- Exclude participants with incomplete data
- Analyse with and without outlier times (>3 SD from mean)
- Per-vignette-pair analysis to check if the AI advantage varies by clinical area

## Study Procedure

```
Recruitment → Informed consent → Demographic questionnaire
    │
    ▼
Welcome screen (study instructions)
    │
    ▼
Arm 1 (3 vignettes: 2 non-CESEL pairs + CESEL pair last):
    For each vignette:
        1. Read patient record and clinical question
        2. Click "Begin" → timer starts
        3. Find answer using assigned method (AI chat or NICE website)
        4. Write free-text answer
        5. Rate confidence
        6. Click "Submit Answer" → timer stops
    │
    ▼
Crossover break (rest, instructions for next arm)
    │
    ▼
Arm 2 (3 matched vignettes, other method — CESEL pair last):
    Same procedure as Arm 1
    │
    ▼
Summary screen → Download results JSON
    │
    ▼
Post-study debrief questionnaire (optional)
```

Estimated total time: **25-35 minutes per participant** (including reading, searching, and writing answers for 6 vignettes).

## Ethical Considerations

- No patient data is used — all vignettes are synthetic
- No clinical decisions affect real patients
- Participant data (answers, times) is pseudonymised via participant ID
- API keys for the AI system are not exposed to participants
- Informed consent obtained before participation
- Participants can withdraw at any time
- Study data stored securely and only accessible to the research team

**Ethics approval:** Required from institutional review board before recruiting participants.

## Limitations

1. **Convenience sampling** — results may not generalise to all GPs
2. **Simulated environment** — answering vignettes differs from real clinical practice (no time pressure from patients, no interruptions, no EHR context)
3. **Hawthorne effect** — participants may search more carefully knowing they are being timed
4. **Hash-based randomisation** — deterministic and reproducible but not allocation-concealed; group sizes may be imbalanced with small samples
5. **Single session** — does not capture learning effects over time (do GPs get faster with AI after repeated use?)
6. **Vignette matching** — pairs are matched by clinical area but may differ in difficulty; mitigated by counterbalancing set order
7. **Answer accuracy** — assessed by human reviewers, introducing subjectivity; mitigated by dual review with kappa agreement

## Data Output

Each participant generates a JSON file containing:

```json
{
  "participant_id": "P001",
  "arm_order": ["ai", "manual"],
  "set_order": ["A", "B"],
  "results": [
    {
      "vignette_id": "cap_penicillin_allergy",
      "vignette_title": "Community-Acquired Pneumonia",
      "arm": "ai",
      "answer": "Doxycycline 200mg on day 1, then 100mg OD for 4 days...",
      "confidence": "Confident",
      "elapsed_seconds": 142.3
    }
  ]
}
```

## Tools and Technology

| Component | Purpose |
|-----------|---------|
| React + Hono (`study-react/`) | Web-based study interface |
| Claude Haiku 4.5 via OpenRouter, with Gemini 3.6 Flash fallback | AI guideline assistant — tool-calling agent (4 tools) |
| NICE Syndication API | Guideline content retrieval |
| CESEL mLTC pathways | Local South East London multimorbidity prompt sheets, exposed via a dedicated agent tool for pair 7 |
| TypeScript/Node | Backend (agent, API client, vignette definitions) |
| PostgreSQL | Data collection for analysis |
