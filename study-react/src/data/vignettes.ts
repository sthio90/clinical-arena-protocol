// Auto-ported from streamlit/backend/vignettes.py — keep in sync manually
// until a single shared source of truth is decided (see NEXT_STEPS.md).

export interface Vignette {
  id: string
  title: string
  patient_summary: string
  clinical_question: string
  guideline_id: string
  pair: number
}

export const SET_A: Vignette[] = [
  {
    id: "asthma_child_stepup",
    title: "Asthma in a Child",
    patient_summary: "**Patient:** Oliver Thompson, 7-year-old male\n**Presenting complaint:** Recurrent wheeze and nighttime cough for 6 months\n**History of present illness:** Mother reports episodic wheeze 3-4 times per week, worse with exercise and cold air. Nighttime cough waking him 2-3 times per week. Using salbutamol inhaler (via spacer) 4-5 times per week. No hospital admissions. No interval symptoms between episodes initially, but now symptoms are persistent.\n**Past medical history:** Eczema (mild, managed with emollients), allergic rhinitis\n**Family history:** Mother has asthma, father has hay fever\n**Medications:** Salbutamol 100mcg MDI via spacer PRN\n**Observations:** HR 88, RR 20, SpO2 98% on air. Mild bilateral expiratory wheeze on auscultation. No respiratory distress.\n**Investigations:** Peak flow: 85% predicted (best of 3). Spirometry shows reversibility with salbutamol (>12% improvement in FEV1).\n**Diagnosis:** Asthma, currently uncontrolled on SABA alone",
    clinical_question: "What step-up treatment does NICE recommend for this child whose asthma is uncontrolled on salbutamol alone? Include specific drug(s), dose(s), and device.",
    guideline_id: "ng245",
    pair: 6,
  },
  {
    id: "cap_penicillin_allergy",
    title: "Community-Acquired Pneumonia",
    patient_summary: "**Patient:** Margaret Chen, 72-year-old female\n**Presenting complaint:** 3-day history of productive cough, fever, and pleuritic chest pain\n**History of present illness:** Gradual onset cough productive of green sputum, fever up to 38.9\u00b0C, right-sided chest pain worse on inspiration. Reduced oral intake over last 24 hours. No recent hospitalisation.\n**Past medical history:** Hypertension, osteoarthritis, penicillin allergy (rash)\n**Medications:** Amlodipine 5mg OD, paracetamol PRN\n**Observations:** HR 98, BP 134/82, RR 22, SpO2 94% on air, Temp 38.6\u00b0C\n**Examination:** Right lower zone crackles and bronchial breathing. CRB-65 score: 1 (age \u226565)\n**Chest X-ray:** Right lower lobe consolidation\n**Diagnosis:** Low-to-moderate severity community-acquired pneumonia",
    clinical_question: "What antibiotic regimen would you prescribe for this patient, including drug name(s), dose(s), and duration? Consider her penicillin allergy.",
    guideline_id: "ng250",
    pair: 1,
  },
  {
    id: "t2dm_hf_ckd",
    title: "Type 2 Diabetes \u2014 Initial Management",
    patient_summary: "**Patient:** James Okafor, 54-year-old male\n**Presenting complaint:** Routine blood test showing elevated HbA1c\n**History of present illness:** Asymptomatic. HbA1c found to be 58 mmol/mol (7.5%) on routine screening. Repeat fasting glucose 8.2 mmol/L. BMI 31. No polyuria, polydipsia, or weight loss.\n**Past medical history:** Chronic kidney disease stage 3a (eGFR 52), heart failure with reduced ejection fraction (LVEF 35%), hypertension\n**Medications:** Ramipril 10mg OD, bisoprolol 5mg OD, furosemide 40mg OD\n**Observations:** HR 62, BP 128/76, BMI 31\n**Investigations:** HbA1c 58 mmol/mol, eGFR 52, urine ACR 8.2 mg/mmol\n**Diagnosis:** Newly diagnosed type 2 diabetes mellitus",
    clinical_question: "What first-line medication would you start for his diabetes, considering his comorbidities? Include drug name and rationale.",
    guideline_id: "ng28",
    pair: 2,
  },
  {
    id: "depression_first_moderate",
    title: "Depression \u2014 First Episode",
    patient_summary: "**Patient:** Sarah Mitchell, 34-year-old female\n**Presenting complaint:** Low mood and poor sleep for 8 weeks\n**History of present illness:** Persistent low mood, loss of interest in activities she previously enjoyed, difficulty sleeping (early morning waking), poor concentration at work, reduced appetite with 3kg weight loss. PHQ-9 score: 16 (moderately severe). No suicidal ideation. First episode. No previous psychiatric history.\n**Past medical history:** Nil significant\n**Medications:** Combined oral contraceptive pill\n**Social history:** Works as a teacher. Recently separated from partner. Good social support from family. Non-smoker, occasional alcohol.\n**Diagnosis:** First episode of moderate-to-severe depression",
    clinical_question: "What treatment approach does NICE recommend for a first episode of moderate-to-severe depression? Include both non-pharmacological and pharmacological options.",
    guideline_id: "ng222",
    pair: 3,
  },
  {
    id: "hypertension_diabetes",
    title: "Hypertension \u2014 New Diagnosis",
    patient_summary: "**Patient:** David Patel, 48-year-old male\n**Presenting complaint:** Elevated blood pressure found at routine health check\n**History of present illness:** Asymptomatic. Three clinic readings over 4 weeks: 162/96, 158/94, 160/98 mmHg. No headaches, visual disturbance, or chest pain. ABPM average: 152/94 mmHg (daytime).\n**Past medical history:** Type 2 diabetes mellitus (HbA1c 52 mmol/mol, well controlled on metformin), hyperlipidaemia\n**Medications:** Metformin 1g BD, atorvastatin 20mg ON\n**Observations:** HR 74, BP 160/98 (clinic), BMI 28\n**Investigations:** U&Es normal, eGFR 78, urine ACR 4.2 mg/mmol, ECG: normal sinus rhythm, no LVH\n**Diagnosis:** Stage 2 hypertension (clinic BP \u2265160/100, ABPM \u2265150/95)",
    clinical_question: "What antihypertensive medication would you start first line for this patient? Include drug class, specific drug name, and dose. Consider his age and comorbidities.",
    guideline_id: "ng136",
    pair: 4,
  },
  {
    id: "aki_dehydration",
    title: "Acute Kidney Injury",
    patient_summary: "**Patient:** Dorothy Evans, 78-year-old female\n**Presenting complaint:** Confusion and reduced urine output for 24 hours\n**History of present illness:** Admitted 2 days ago with urinary tract infection. Started on co-amoxiclav. Developed diarrhoea and vomiting overnight. Nursing staff report urine output of only 120ml in the last 12 hours. Baseline creatinine 3 months ago was 82 \u00b5mol/L.\n**Past medical history:** Heart failure (LVEF 40%), osteoporosis, recurrent UTIs\n**Medications:** Ramipril 5mg OD, furosemide 40mg OD, alendronate 70mg weekly, co-amoxiclav 625mg TDS (started 2 days ago)\n**Observations:** HR 102, BP 98/62, RR 20, SpO2 96% on air, Temp 37.2\u00b0C. Dry mucous membranes, reduced skin turgor.\n**Investigations:** Creatinine now 246 \u00b5mol/L (from 82), urea 18.4, K+ 5.8, Na+ 134. Urine dip: leucocytes ++, nitrites +\n**Diagnosis:** Acute kidney injury (KDIGO stage 2 \u2014 creatinine >2x baseline)",
    clinical_question: "What are the immediate management steps for this patient's AKI? Include which medications to stop or adjust, fluid management, and monitoring according to NICE guidelines.",
    guideline_id: "ng148",
    pair: 5,
  },
  {
    id: "mltc_t2dm_ckd_htn",
    title: "Multimorbidity \u2014 T2DM, CKD & Hypertension Review",
    patient_summary: "**Patient:** Mohammed Rahman, 63-year-old male\n**Presenting complaint:** Annual long-term conditions review\n**History of present illness:** Known T2DM for 8 years, hypertension for 12 years, CKD stage 3b diagnosed 2 years ago. Currently on suboptimal medication \u2014 HbA1c rising, BP above target, not yet started on SGLT2 inhibitor. No acute complaints. Non-smoker.\n**Past medical history:** Type 2 diabetes mellitus, chronic kidney disease stage 3b, hypertension, hyperlipidaemia (no established CVD)\n**Medications:** Metformin 1g BD, gliclazide 80mg BD, amlodipine 10mg OD, atorvastatin 20mg ON\n**Observations:** HR 72, BP 154/92 (clinic), BMI 29\n**Investigations:** HbA1c 62 mmol/mol (target \u226448), eGFR 38 (stable over 12 months), urine ACR 45 mg/mmol, creatinine 142 \u00b5mol/L, K+ 4.8, Na+ 138, total cholesterol 5.2, non-HDL 3.8 mmol/L, LDL 2.9 mmol/L\n**Diagnosis:** Suboptimally controlled T2DM + CKD stage 3b + hypertension \u2014 annual integrated review",
    clinical_question: "Outline the key medication changes you would make at this review to optimise management across all three conditions. Include specific drugs, targets, and your rationale for sequencing.",
    guideline_id: "cesel_t2dm_ckd_htn",
    pair: 7,
  },
]

export const SET_B: Vignette[] = [
  {
    id: "asthma_adult_uncontrolled",
    title: "Asthma in an Adult \u2014 Uncontrolled",
    patient_summary: "**Patient:** Emma Clarke, 29-year-old female\n**Presenting complaint:** Increasing breathlessness and wheeze despite preventer inhaler\n**History of present illness:** Diagnosed with asthma age 12. Currently on low-dose ICS (beclometasone 200mcg BD via MDI + spacer) for the past year. Using salbutamol reliever 5-6 times per week. Waking at night with cough 2-3 times per week. Had to leave gym class last week due to wheeze. Has had 2 courses of oral prednisolone from GP in the past 6 months.\n**Past medical history:** Allergic rhinitis, eczema (childhood, resolved)\n**Medications:** Beclometasone 200mcg BD (MDI + spacer), salbutamol 100mcg PRN, cetirizine 10mg OD\n**Observations:** HR 78, RR 16, SpO2 98% on air. Occasional expiratory wheeze bilaterally.\n**Investigations:** Peak flow variability >20% over 2 weeks. Good inhaler technique confirmed. Adherence confirmed (prescription records).\n**Diagnosis:** Asthma, uncontrolled on low-dose ICS with confirmed adherence and technique",
    clinical_question: "What step-up in treatment does NICE recommend for this adult whose asthma is uncontrolled on low-dose ICS alone? Include specific drug(s) and dose(s).",
    guideline_id: "ng245",
    pair: 6,
  },
  {
    id: "cap_high_severity",
    title: "Community-Acquired Pneumonia",
    patient_summary: "**Patient:** Robert Williams, 68-year-old male\n**Presenting complaint:** 2-day history of worsening breathlessness, cough, and high fever\n**History of present illness:** Rapid onset productive cough with rust-coloured sputum, fever 39.4\u00b0C, increasing breathlessness at rest. Unable to complete sentences. Lives alone, found by neighbour. No recent travel or hospitalisation.\n**Past medical history:** COPD (FEV1 60% predicted), ex-smoker (40 pack-years), no known drug allergies\n**Medications:** Tiotropium 18mcg OD, salbutamol PRN\n**Observations:** HR 112, BP 92/58, RR 28, SpO2 88% on 2L O2, Temp 39.4\u00b0C. Confused (new).\n**Examination:** Bilateral crackles, right more than left. CRB-65 score: 3 (confusion, RR \u226530, BP diastolic \u226460, age \u226565)\n**Chest X-ray:** Bilateral patchy consolidation, right lower and middle zones\n**Diagnosis:** High-severity community-acquired pneumonia",
    clinical_question: "What antibiotic regimen would you prescribe for this patient with high-severity CAP? Include drug name(s), dose(s), route, and duration.",
    guideline_id: "ng250",
    pair: 1,
  },
  {
    id: "t2dm_second_line",
    title: "Type 2 Diabetes \u2014 Treatment Escalation",
    patient_summary: "**Patient:** Patricia Begum, 62-year-old female\n**Presenting complaint:** Rising HbA1c despite metformin\n**History of present illness:** Diagnosed with T2DM 3 years ago. On metformin 1g BD (maximum tolerated dose). Latest HbA1c 69 mmol/mol (8.5%), up from 58 six months ago. BMI 34. Compliant with medication and dietary advice.\n**Past medical history:** Atherosclerotic cardiovascular disease (previous TIA 2 years ago), hypertension, CKD stage 3b (eGFR 38)\n**Medications:** Metformin 1g BD, ramipril 10mg OD, aspirin 75mg OD, atorvastatin 40mg ON, amlodipine 5mg OD\n**Observations:** HR 72, BP 136/82, BMI 34\n**Investigations:** HbA1c 69 mmol/mol, eGFR 38 (declining from 45 one year ago), urine ACR 12.4 mg/mmol, fasting glucose 11.2 mmol/L\n**Diagnosis:** Type 2 diabetes \u2014 inadequately controlled on metformin monotherapy",
    clinical_question: "What second-line medication would you add for this patient? Consider her cardiovascular disease and declining renal function. Include drug name and rationale.",
    guideline_id: "ng28",
    pair: 2,
  },
  {
    id: "depression_mild_preference",
    title: "Depression \u2014 Mild, Patient Preference",
    patient_summary: "**Patient:** Thomas Reeves, 28-year-old male\n**Presenting complaint:** Feeling low and anxious for 6 weeks\n**History of present illness:** Low mood following redundancy. Some loss of interest but still able to enjoy time with friends. Sleep onset difficulty but not waking early. Appetite maintained. Able to work on freelance projects. PHQ-9 score: 9 (mild). No suicidal ideation. No previous episodes.\n**Past medical history:** Nil significant\n**Medications:** None\n**Social history:** Lives with partner. Good support network. Exercises regularly. Occasional cannabis use (stopped 2 months ago). Social drinker (10 units/week).\n**Patient preference:** Specifically states he does not want medication. Interested in talking therapies.\n**Diagnosis:** First episode of less severe (mild) depression",
    clinical_question: "What does NICE recommend as first-line treatment for less severe depression when the patient does not want medication? Include specific treatment options and how they should be offered.",
    guideline_id: "ng222",
    pair: 3,
  },
  {
    id: "hypertension_afrocaribbean",
    title: "Hypertension \u2014 Ethnicity Considerations",
    patient_summary: "**Patient:** Grace Adeyemi, 62-year-old female\n**Presenting complaint:** Persistently elevated blood pressure\n**History of present illness:** Noted high BP at several GP visits over the past 2 months. No symptoms. ABPM average: 148/92 mmHg (daytime). No target organ damage.\n**Past medical history:** Nil significant. No diabetes.\n**Ethnicity:** Black African heritage\n**Medications:** None\n**Observations:** HR 76, BP 156/94 (clinic), BMI 26\n**Investigations:** U&Es normal, eGFR 82, urine ACR < 3, fasting glucose 5.1 mmol/L, lipid profile normal, ECG normal\n**Diagnosis:** Stage 1 hypertension with ABPM \u2265135/85 \u2014 treatment indicated (10-year CVD risk >10% based on age)",
    clinical_question: "What antihypertensive medication would you start first line for this patient? Include drug class and rationale, considering her age and ethnicity according to NICE guidelines.",
    guideline_id: "ng136",
    pair: 4,
  },
  {
    id: "aki_postop_contrast",
    title: "Acute Kidney Injury \u2014 Post-operative",
    patient_summary: "**Patient:** Arthur Murray, 71-year-old male\n**Presenting complaint:** Reduced urine output day 2 post elective hip replacement\n**History of present illness:** Elective total hip replacement 2 days ago under general anaesthesia. CT angiogram with contrast performed pre-operatively (3 days ago) to assess peripheral vascular disease. Post-op course complicated by poor oral intake and two episodes of vomiting. Catheterised \u2014 urine output 15ml/hr for past 6 hours (was 40ml/hr yesterday). Baseline creatinine 1 month ago was 104 \u00b5mol/L.\n**Past medical history:** Peripheral vascular disease, type 2 diabetes, hypertension, osteoarthritis\n**Medications:** Metformin 500mg BD, ramipril 5mg OD, amlodipine 5mg OD, diclofenac 50mg TDS (started post-op for pain)\n**Observations:** HR 88, BP 108/68, RR 18, SpO2 97% on air, Temp 37.0\u00b0C\n**Investigations:** Creatinine now 198 \u00b5mol/L (from 104), urea 14.2, K+ 5.4, Na+ 138\n**Diagnosis:** Acute kidney injury (KDIGO stage 1 \u2014 creatinine 1.5-1.9x baseline)",
    clinical_question: "What are the immediate management steps for this patient's AKI? Identify the likely contributing factors and which medications should be stopped or adjusted according to NICE guidelines.",
    guideline_id: "ng148",
    pair: 5,
  },
  {
    id: "mltc_t2dm_htn_lipids",
    title: "Multimorbidity \u2014 T2DM & Hypertension Review",
    patient_summary: "**Patient:** Janet Okoro, 58-year-old female\n**Presenting complaint:** Annual long-term conditions review\n**History of present illness:** Known T2DM for 5 years, hypertension for 3 years. Reasonably well controlled but has not had a structured mLTC review before \u2014 conditions have been managed in separate appointments. Had a TIA 18 months ago (fully recovered). Non-smoker. Active \u2014 walks 30 minutes daily.\n**Past medical history:** Type 2 diabetes mellitus, hypertension, previous TIA (established cardiovascular disease), hyperlipidaemia\n**Ethnicity:** Black African heritage\n**Medications:** Metformin 1g BD (maximum tolerated dose), ramipril 10mg OD, amlodipine 5mg OD, atorvastatin 40mg ON, aspirin 75mg OD, clopidogrel 75mg OD\n**Observations:** HR 68, BP 146/88 (clinic), BMI 32\n**Investigations:** HbA1c 64 mmol/mol (target \u226448), eGFR 72 (stable), urine ACR 6.8 mg/mmol, creatinine 88 \u00b5mol/L, K+ 4.2, Na+ 140, total cholesterol 4.8, LDL 2.6 mmol/L, non-HDL 3.2 mmol/L\n**Diagnosis:** Suboptimally controlled T2DM + hypertension with established CVD \u2014 annual integrated review",
    clinical_question: "Outline the key medication changes you would make at this review. Address her diabetes control, blood pressure target, and lipid management given her cardiovascular history. Include specific drugs and targets.",
    guideline_id: "cesel_t2dm_htn",
    pair: 7,
  },
]

export const CESEL_PAIR = 7
// selondonics.org has dropped prior versions before (removed v4.1 the day v4.2
// went up, and v4.2's own cover announces a further revision for autumn 2026) —
// if this link 404s, that's why.
export const CESEL_PDF_URL = "https://www.selondonics.org/wp-content/uploads/dlm_uploads/1.-Clinical-mLTC-Care-v4.2.pdf"
export const CESEL_LABEL = "CESEL Guideline question"

export function isCesel(v: Vignette): boolean {
  return v.pair === CESEL_PAIR
}

export function agentModeFor(v: Vignette): "cesel" | "nice" {
  return isCesel(v) ? "cesel" : "nice"
}
