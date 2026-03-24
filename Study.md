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
| Vignettes | 12 total: 6 matched pairs across clinical areas |
| Randomisation | Deterministic hash-based, 4 groups (arm order × vignette set) |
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

Participants never see the same patient twice. Knowing the answer to "pneumonia with penicillin allergy" does not help with "high-severity pneumonia in a COPD patient" — both require the same guideline but different sections.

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

This is reproducible (same ID always gets the same group) and does not require a central randomisation service. For a definitive study, block randomisation with allocation concealment would be preferred.

**Limitation:** With small sample sizes, hash-based allocation may produce imbalanced groups. Monitor group sizes during recruitment and consider re-assigning if severe imbalance occurs.

## Population

### Inclusion criteria
- Registered General Practitioners (GPs) working in UK primary care
- Currently practising (at least 1 clinical session per week)

### Exclusion criteria
- GP trainees or medical students (different baseline knowledge)
- GPs who have previously used AI-assisted clinical guideline tools

### Why GPs?
- Encounter the widest range of clinical conditions across all vignette areas
- Are the primary users of NICE guidelines in everyday clinical practice
- Represent the largest single group of potential users of this technology
- Recruiting from one profession reduces between-subject variability, improving statistical power
- Results are directly actionable — if AI helps GPs find guidelines faster, it has immediate practical implications

### Sampling strategy
**Convenience sampling** from GP practices and professional networks. This limits generalizability but is practical for a pilot study. Record years of experience and practice setting as covariates.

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

### Assumptions
- Expected time difference: ~3 minutes (AI faster)
- SD of paired time differences: ~2.5 minutes
- Cohen's d: ~1.2 (large effect)
- Alpha: 0.05 (two-tailed)
- Desired power: 80%

### Calculation
For a paired t-test with d=1.2:
- **N = 10** participants for 80% power
- **N = 13** for 90% power

However, using a mixed-effects model (recommended — see analysis plan) with 6 vignettes per participant:
- Each participant contributes 6 paired observations
- The effective sample size is larger than N but less than N×6 due to within-subject correlation
- **N = 20** provides excellent power (>95%) even for moderate effects (d=0.5)

### Recruitment target
**N = 25** (accounting for ~20% dropout/incomplete data)

This gives:
- 25 × 6 = 150 paired observations per arm
- ~6 participants per randomisation group
- Sufficient power for primary analysis and exploratory subgroup analyses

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
Arm 1 (6 vignettes):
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
Arm 2 (6 matched vignettes, other method):
    Same procedure as Arm 1
    │
    ▼
Summary screen → Download results JSON
    │
    ▼
Post-study debrief questionnaire (optional)
```

Estimated total time: **45-60 minutes per participant** (including reading, searching, and writing answers for 12 vignettes).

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
4. **Hash-based randomisation** — not allocation-concealed; acceptable for pilot but not definitive trial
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
| Streamlit | Web-based study interface |
| LiteLLM + Claude Haiku | AI guideline assistant (tool-calling agent) |
| NICE Syndication API | Guideline content retrieval |
| Python | Backend (agent, API client, vignette definitions) |
| JSON export | Data collection for analysis |
