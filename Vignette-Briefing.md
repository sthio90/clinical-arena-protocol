# Clinical Arena — Vignette Briefing for Collaborators

This document summarises the clinical vignettes used in the crossover study. It is intended as a reference for the research team and clinical reviewers. The vignettes themselves live in `study-react/src/data/vignettes.ts` (originally ported from `archive/streamlit/backend/vignettes.py`).

## What the vignettes are

There are **7 matched pairs** of vignettes — 14 in total, organised into two sets:

- **Set A** — one patient per clinical area.
- **Set B** — a *different* patient with the *same* clinical area and guideline.

Each pair covers the same clinical question and NICE (or CESEL) guideline, but with a different patient. This is what lets us run a crossover trial without a learning confound: a participant sees the Set A patient of a pair in one arm and the matched Set B patient in the other arm, so they never answer for the identical case twice, yet both answers test the same guideline knowledge.

- **Pairs 1–6** are single- or dual-condition cases mapped to a single NICE guideline.
- **Pair 7** is a multimorbidity (mLTC) case using the CESEL integrated cardiorenal-metabolic pathways alongside the underlying NICE guidelines.

## How they are shown to participants

Each participant completes **6 vignettes — 3 per arm**:

- **2 non-CESEL pairs**, drawn at random from pairs 1–6, plus
- **1 fixed CESEL multimorbidity pair** (pair 7), which every participant completes and which always appears **last** in each arm.

Selection is deterministic per participant ID (a seeded hash), so the same ID always yields the same vignettes and the study is fully reproducible. Whichever non-CESEL pairs are drawn, crossover matching is preserved — Set A of that pair in one arm, matched Set B in the other.

> **Note on `guideline_id`:** each vignette is tagged with the NICE guideline it maps to (e.g. `ng250`). This is used internally for answer validation and marking — it is **not shown to participants**.

## Pair overview

| Pair | Clinical area | Guideline | Set A patient | Set B patient |
|------|---------------|-----------|---------------|---------------|
| 1 | Community-acquired pneumonia | NG250 | Margaret Chen, 72F — penicillin-allergic, low–moderate severity | Robert Williams, 68M — high severity, COPD |
| 2 | Type 2 diabetes | NG28 | James Okafor, 54M — initial Rx, HF + CKD | Patricia Begum, 62F — second-line, CVD + declining eGFR |
| 3 | Depression | NG222 | Sarah Mitchell, 34F — first moderate–severe episode | Thomas Reeves, 28M — mild, prefers no medication |
| 4 | Hypertension | NG136 | David Patel, 48M — with type 2 diabetes | Grace Adeyemi, 62F — Black African heritage |
| 5 | Acute kidney injury | NG148 | Dorothy Evans, 78F — dehydration, ACEi + diuretic | Arthur Murray, 71M — post-op, contrast + NSAID |
| 6 | Asthma | NG245 | Oliver Thompson, 7M — child, step-up from SABA | Emma Clarke, 29F — adult, uncontrolled on low-dose ICS |
| 7 | Multimorbidity (mLTC) | CESEL + NICE (NG28/136/CKD + SEL lipids) | Mohammed Rahman, 63M — T2DM + CKD + HTN | Janet Okoro, 58F — T2DM + HTN + established CVD |

---

## Pair 1 — Community-acquired pneumonia (NG250)

### Set A · `cap_penicillin_allergy` — Community-Acquired Pneumonia

- **Patient:** Margaret Chen, 72-year-old female
- **Presenting complaint:** 3-day history of productive cough, fever, and pleuritic chest pain
- **History of present illness:** Gradual onset cough productive of green sputum, fever up to 38.9°C, right-sided chest pain worse on inspiration. Reduced oral intake over last 24 hours. No recent hospitalisation.
- **Past medical history:** Hypertension, osteoarthritis, penicillin allergy (rash)
- **Medications:** Amlodipine 5mg OD, paracetamol PRN
- **Observations:** HR 98, BP 134/82, RR 22, SpO2 94% on air, Temp 38.6°C
- **Examination:** Right lower zone crackles and bronchial breathing. CRB-65 score: 1 (age ≥65)
- **Chest X-ray:** Right lower lobe consolidation
- **Diagnosis:** Low-to-moderate severity community-acquired pneumonia

> **Clinical question:** What antibiotic regimen would you prescribe for this patient, including drug name(s), dose(s), and duration? Consider her penicillin allergy.

### Set B · `cap_high_severity` — Community-Acquired Pneumonia

- **Patient:** Robert Williams, 68-year-old male
- **Presenting complaint:** 2-day history of worsening breathlessness, cough, and high fever
- **History of present illness:** Rapid onset productive cough with rust-coloured sputum, fever 39.4°C, increasing breathlessness at rest. Unable to complete sentences. Lives alone, found by neighbour. No recent travel or hospitalisation.
- **Past medical history:** COPD (FEV1 60% predicted), ex-smoker (40 pack-years), no known drug allergies
- **Medications:** Tiotropium 18mcg OD, salbutamol PRN
- **Observations:** HR 112, BP 92/58, RR 28, SpO2 88% on 2L O2, Temp 39.4°C. Confused (new).
- **Examination:** Bilateral crackles, right more than left. CRB-65 score: 3 (confusion, RR ≥30, BP diastolic ≤60, age ≥65)
- **Chest X-ray:** Bilateral patchy consolidation, right lower and middle zones
- **Diagnosis:** High-severity community-acquired pneumonia

> **Clinical question:** What antibiotic regimen would you prescribe for this patient with high-severity CAP? Include drug name(s), dose(s), route, and duration.

---

## Pair 2 — Type 2 diabetes (NG28)

### Set A · `t2dm_hf_ckd` — Type 2 Diabetes — Initial Management

- **Patient:** James Okafor, 54-year-old male
- **Presenting complaint:** Routine blood test showing elevated HbA1c
- **History of present illness:** Asymptomatic. HbA1c found to be 58 mmol/mol (7.5%) on routine screening. Repeat fasting glucose 8.2 mmol/L. BMI 31. No polyuria, polydipsia, or weight loss.
- **Past medical history:** Chronic kidney disease stage 3a (eGFR 52), heart failure with reduced ejection fraction (LVEF 35%), hypertension
- **Medications:** Ramipril 10mg OD, bisoprolol 5mg OD, furosemide 40mg OD
- **Observations:** HR 62, BP 128/76, BMI 31
- **Investigations:** HbA1c 58 mmol/mol, eGFR 52, urine ACR 8.2 mg/mmol
- **Diagnosis:** Newly diagnosed type 2 diabetes mellitus

> **Clinical question:** What first-line medication would you start for his diabetes, considering his comorbidities? Include drug name and rationale.

### Set B · `t2dm_second_line` — Type 2 Diabetes — Treatment Escalation

- **Patient:** Patricia Begum, 62-year-old female
- **Presenting complaint:** Rising HbA1c despite metformin
- **History of present illness:** Diagnosed with T2DM 3 years ago. On metformin 1g BD (maximum tolerated dose). Latest HbA1c 69 mmol/mol (8.5%), up from 58 six months ago. BMI 34. Compliant with medication and dietary advice.
- **Past medical history:** Atherosclerotic cardiovascular disease (previous TIA 2 years ago), hypertension, CKD stage 3b (eGFR 38)
- **Medications:** Metformin 1g BD, ramipril 10mg OD, aspirin 75mg OD, atorvastatin 40mg ON, amlodipine 5mg OD
- **Observations:** HR 72, BP 136/82, BMI 34
- **Investigations:** HbA1c 69 mmol/mol, eGFR 38 (declining from 45 one year ago), urine ACR 12.4 mg/mmol, fasting glucose 11.2 mmol/L
- **Diagnosis:** Type 2 diabetes — inadequately controlled on metformin monotherapy

> **Clinical question:** What second-line medication would you add for this patient? Consider her cardiovascular disease and declining renal function. Include drug name and rationale.

---

## Pair 3 — Depression (NG222)

### Set A · `depression_first_moderate` — Depression — First Episode

- **Patient:** Sarah Mitchell, 34-year-old female
- **Presenting complaint:** Low mood and poor sleep for 8 weeks
- **History of present illness:** Persistent low mood, loss of interest in activities she previously enjoyed, difficulty sleeping (early morning waking), poor concentration at work, reduced appetite with 3kg weight loss. PHQ-9 score: 16 (moderately severe). No suicidal ideation. First episode. No previous psychiatric history.
- **Past medical history:** Nil significant
- **Medications:** Combined oral contraceptive pill
- **Social history:** Works as a teacher. Recently separated from partner. Good social support from family. Non-smoker, occasional alcohol.
- **Diagnosis:** First episode of moderate-to-severe depression

> **Clinical question:** What treatment approach does NICE recommend for a first episode of moderate-to-severe depression? Include both non-pharmacological and pharmacological options.

### Set B · `depression_mild_preference` — Depression — Mild, Patient Preference

- **Patient:** Thomas Reeves, 28-year-old male
- **Presenting complaint:** Feeling low and anxious for 6 weeks
- **History of present illness:** Low mood following redundancy. Some loss of interest but still able to enjoy time with friends. Sleep onset difficulty but not waking early. Appetite maintained. Able to work on freelance projects. PHQ-9 score: 9 (mild). No suicidal ideation. No previous episodes.
- **Past medical history:** Nil significant
- **Medications:** None
- **Social history:** Lives with partner. Good support network. Exercises regularly. Occasional cannabis use (stopped 2 months ago). Social drinker (10 units/week).
- **Patient preference:** Specifically states he does not want medication. Interested in talking therapies.
- **Diagnosis:** First episode of less severe (mild) depression

> **Clinical question:** What does NICE recommend as first-line treatment for less severe depression when the patient does not want medication? Include specific treatment options and how they should be offered.

---

## Pair 4 — Hypertension (NG136)

### Set A · `hypertension_diabetes` — Hypertension — New Diagnosis

- **Patient:** David Patel, 48-year-old male
- **Presenting complaint:** Elevated blood pressure found at routine health check
- **History of present illness:** Asymptomatic. Three clinic readings over 4 weeks: 162/96, 158/94, 160/98 mmHg. No headaches, visual disturbance, or chest pain. ABPM average: 152/94 mmHg (daytime).
- **Past medical history:** Type 2 diabetes mellitus (HbA1c 52 mmol/mol, well controlled on metformin), hyperlipidaemia
- **Medications:** Metformin 1g BD, atorvastatin 20mg ON
- **Observations:** HR 74, BP 160/98 (clinic), BMI 28
- **Investigations:** U&Es normal, eGFR 78, urine ACR 4.2 mg/mmol, ECG: normal sinus rhythm, no LVH
- **Diagnosis:** Stage 2 hypertension (clinic BP ≥160/100, ABPM ≥150/95)

> **Clinical question:** What antihypertensive medication would you start first line for this patient? Include drug class, specific drug name, and dose. Consider his age and comorbidities.

### Set B · `hypertension_afrocaribbean` — Hypertension — Ethnicity Considerations

- **Patient:** Grace Adeyemi, 62-year-old female
- **Presenting complaint:** Persistently elevated blood pressure
- **History of present illness:** Noted high BP at several GP visits over the past 2 months. No symptoms. ABPM average: 148/92 mmHg (daytime). No target organ damage.
- **Past medical history:** Nil significant. No diabetes.
- **Ethnicity:** Black African heritage
- **Medications:** None
- **Observations:** HR 76, BP 156/94 (clinic), BMI 26
- **Investigations:** U&Es normal, eGFR 82, urine ACR < 3, fasting glucose 5.1 mmol/L, lipid profile normal, ECG normal
- **Diagnosis:** Stage 1 hypertension with ABPM ≥135/85 — treatment indicated (10-year CVD risk >10% based on age)

> **Clinical question:** What antihypertensive medication would you start first line for this patient? Include drug class and rationale, considering her age and ethnicity according to NICE guidelines.

---

## Pair 5 — Acute kidney injury (NG148)

### Set A · `aki_dehydration` — Acute Kidney Injury

- **Patient:** Dorothy Evans, 78-year-old female
- **Presenting complaint:** Confusion and reduced urine output for 24 hours
- **History of present illness:** Admitted 2 days ago with urinary tract infection. Started on co-amoxiclav. Developed diarrhoea and vomiting overnight. Nursing staff report urine output of only 120ml in the last 12 hours. Baseline creatinine 3 months ago was 82 µmol/L.
- **Past medical history:** Heart failure (LVEF 40%), osteoporosis, recurrent UTIs
- **Medications:** Ramipril 5mg OD, furosemide 40mg OD, alendronate 70mg weekly, co-amoxiclav 625mg TDS (started 2 days ago)
- **Observations:** HR 102, BP 98/62, RR 20, SpO2 96% on air, Temp 37.2°C. Dry mucous membranes, reduced skin turgor.
- **Investigations:** Creatinine now 246 µmol/L (from 82), urea 18.4, K+ 5.8, Na+ 134. Urine dip: leucocytes ++, nitrites +
- **Diagnosis:** Acute kidney injury (KDIGO stage 2 — creatinine >2× baseline)

> **Clinical question:** What are the immediate management steps for this patient's AKI? Include which medications to stop or adjust, fluid management, and monitoring according to NICE guidelines.

### Set B · `aki_postop_contrast` — Acute Kidney Injury — Post-operative

- **Patient:** Arthur Murray, 71-year-old male
- **Presenting complaint:** Reduced urine output day 2 post elective hip replacement
- **History of present illness:** Elective total hip replacement 2 days ago under general anaesthesia. CT angiogram with contrast performed pre-operatively (3 days ago) to assess peripheral vascular disease. Post-op course complicated by poor oral intake and two episodes of vomiting. Catheterised — urine output 15ml/hr for past 6 hours (was 40ml/hr yesterday). Baseline creatinine 1 month ago was 104 µmol/L.
- **Past medical history:** Peripheral vascular disease, type 2 diabetes, hypertension, osteoarthritis
- **Medications:** Metformin 500mg BD, ramipril 5mg OD, amlodipine 5mg OD, diclofenac 50mg TDS (started post-op for pain)
- **Observations:** HR 88, BP 108/68, RR 18, SpO2 97% on air, Temp 37.0°C
- **Investigations:** Creatinine now 198 µmol/L (from 104), urea 14.2, K+ 5.4, Na+ 138
- **Diagnosis:** Acute kidney injury (KDIGO stage 1 — creatinine 1.5–1.9× baseline)

> **Clinical question:** What are the immediate management steps for this patient's AKI? Identify the likely contributing factors and which medications should be stopped or adjusted according to NICE guidelines.

---

## Pair 6 — Asthma (NG245)

### Set A · `asthma_child_stepup` — Asthma in a Child

- **Patient:** Oliver Thompson, 7-year-old male
- **Presenting complaint:** Recurrent wheeze and nighttime cough for 6 months
- **History of present illness:** Mother reports episodic wheeze 3-4 times per week, worse with exercise and cold air. Nighttime cough waking him 2-3 times per week. Using salbutamol inhaler (via spacer) 4-5 times per week. No hospital admissions. No interval symptoms between episodes initially, but now symptoms are persistent.
- **Past medical history:** Eczema (mild, managed with emollients), allergic rhinitis
- **Family history:** Mother has asthma, father has hay fever
- **Medications:** Salbutamol 100mcg MDI via spacer PRN
- **Observations:** HR 88, RR 20, SpO2 98% on air. Mild bilateral expiratory wheeze on auscultation. No respiratory distress.
- **Investigations:** Peak flow: 85% predicted (best of 3). Spirometry shows reversibility with salbutamol (>12% improvement in FEV1).
- **Diagnosis:** Asthma, currently uncontrolled on SABA alone

> **Clinical question:** What step-up treatment does NICE recommend for this child whose asthma is uncontrolled on salbutamol alone? Include specific drug(s), dose(s), and device.

### Set B · `asthma_adult_uncontrolled` — Asthma in an Adult — Uncontrolled

- **Patient:** Emma Clarke, 29-year-old female
- **Presenting complaint:** Increasing breathlessness and wheeze despite preventer inhaler
- **History of present illness:** Diagnosed with asthma age 12. Currently on low-dose ICS (beclometasone 200mcg BD via MDI + spacer) for the past year. Using salbutamol reliever 5-6 times per week. Waking at night with cough 2-3 times per week. Had to leave gym class last week due to wheeze. Has had 2 courses of oral prednisolone from GP in the past 6 months.
- **Past medical history:** Allergic rhinitis, eczema (childhood, resolved)
- **Medications:** Beclometasone 200mcg BD (MDI + spacer), salbutamol 100mcg PRN, cetirizine 10mg OD
- **Observations:** HR 78, RR 16, SpO2 98% on air. Occasional expiratory wheeze bilaterally.
- **Investigations:** Peak flow variability >20% over 2 weeks. Good inhaler technique confirmed. Adherence confirmed (prescription records).
- **Diagnosis:** Asthma, uncontrolled on low-dose ICS with confirmed adherence and technique

> **Clinical question:** What step-up in treatment does NICE recommend for this adult whose asthma is uncontrolled on low-dose ICS alone? Include specific drug(s) and dose(s).

---

## Pair 7 — Multimorbidity / mLTC (CESEL integrated pathways + NICE)

Pair 7 is the fixed multimorbidity pair completed by every participant. It tests integrated cardiorenal-metabolic management across several conditions, drawing on the CESEL mLTC prompt sheets (which synthesise the NICE hypertension, type 2 diabetes, CKD and SEL lipid-management pathways) rather than a single guideline.

### Set A · `mltc_t2dm_ckd_htn` — Multimorbidity — T2DM, CKD & Hypertension Review

- **Patient:** Mohammed Rahman, 63-year-old male
- **Presenting complaint:** Annual long-term conditions review
- **History of present illness:** Known T2DM for 8 years, hypertension for 12 years, CKD stage 3b diagnosed 2 years ago. Currently on suboptimal medication — HbA1c rising, BP above target, not yet started on SGLT2 inhibitor. No acute complaints. Non-smoker.
- **Past medical history:** Type 2 diabetes mellitus, chronic kidney disease stage 3b, hypertension, hyperlipidaemia (no established CVD)
- **Medications:** Metformin 1g BD, gliclazide 80mg BD, amlodipine 10mg OD, atorvastatin 20mg ON
- **Observations:** HR 72, BP 154/92 (clinic), BMI 29
- **Investigations:** HbA1c 62 mmol/mol (target ≤48), eGFR 38 (stable over 12 months), urine ACR 45 mg/mmol, creatinine 142 µmol/L, K+ 4.8, Na+ 138, total cholesterol 5.2, non-HDL 3.8 mmol/L, LDL 2.9 mmol/L
- **Diagnosis:** Suboptimally controlled T2DM + CKD stage 3b + hypertension — annual integrated review

> **Clinical question:** Outline the key medication changes you would make at this review to optimise management across all three conditions. Include specific drugs, targets, and your rationale for sequencing.

### Set B · `mltc_t2dm_htn_lipids` — Multimorbidity — T2DM & Hypertension Review

- **Patient:** Janet Okoro, 58-year-old female
- **Presenting complaint:** Annual long-term conditions review
- **History of present illness:** Known T2DM for 5 years, hypertension for 3 years. Reasonably well controlled but has not had a structured mLTC review before — conditions have been managed in separate appointments. Had a TIA 18 months ago (fully recovered). Non-smoker. Active — walks 30 minutes daily.
- **Past medical history:** Type 2 diabetes mellitus, hypertension, previous TIA (established cardiovascular disease), hyperlipidaemia
- **Ethnicity:** Black African heritage
- **Medications:** Metformin 1g BD (maximum tolerated dose), ramipril 10mg OD, amlodipine 5mg OD, atorvastatin 40mg ON, aspirin 75mg OD, clopidogrel 75mg OD
- **Observations:** HR 68, BP 146/88 (clinic), BMI 32
- **Investigations:** HbA1c 64 mmol/mol (target ≤48), eGFR 72 (stable), urine ACR 6.8 mg/mmol, creatinine 88 µmol/L, K+ 4.2, Na+ 140, total cholesterol 4.8, LDL 2.6 mmol/L, non-HDL 3.2 mmol/L
- **Diagnosis:** Suboptimally controlled T2DM + hypertension with established CVD — annual integrated review

> **Clinical question:** Outline the key medication changes you would make at this review. Address her diabetes control, blood pressure target, and lipid management given her cardiovascular history. Include specific drugs and targets.
