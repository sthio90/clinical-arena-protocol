"""Clinical vignettes for the study — each simulates an EHR-style patient presentation."""

from dataclasses import dataclass


@dataclass
class Vignette:
    id: str
    title: str
    patient_summary: str
    clinical_question: str
    guideline_id: str  # for validation — not shown to participant


VIGNETTES = [
    Vignette(
        id="cap_adult",
        title="Community-Acquired Pneumonia",
        patient_summary="""\
**Patient:** Margaret Chen, 72-year-old female
**Presenting complaint:** 3-day history of productive cough, fever, and pleuritic chest pain
**History of present illness:** Gradual onset cough productive of green sputum, fever up to 38.9°C, right-sided chest pain worse on inspiration. Reduced oral intake over last 24 hours. No recent hospitalisation.
**Past medical history:** Hypertension, osteoarthritis, penicillin allergy (rash)
**Medications:** Amlodipine 5mg OD, paracetamol PRN
**Observations:** HR 98, BP 134/82, RR 22, SpO2 94% on air, Temp 38.6°C
**Examination:** Right lower zone crackles and bronchial breathing. CRB-65 score: 1 (age ≥65)
**Chest X-ray:** Right lower lobe consolidation
**Diagnosis:** Low-to-moderate severity community-acquired pneumonia""",
        clinical_question="What antibiotic regimen would you prescribe for this patient, including drug name(s), dose(s), and duration?",
        guideline_id="ng250",
    ),
    Vignette(
        id="t2dm_initial",
        title="Type 2 Diabetes — Initial Management",
        patient_summary="""\
**Patient:** James Okafor, 54-year-old male
**Presenting complaint:** Routine blood test showing elevated HbA1c
**History of present illness:** Asymptomatic. HbA1c found to be 58 mmol/mol (7.5%) on routine screening. Repeat fasting glucose 8.2 mmol/L. BMI 31. No polyuria, polydipsia, or weight loss.
**Past medical history:** Chronic kidney disease stage 3a (eGFR 52), heart failure with reduced ejection fraction (LVEF 35%), hypertension
**Medications:** Ramipril 10mg OD, bisoprolol 5mg OD, furosemide 40mg OD
**Observations:** HR 62, BP 128/76, BMI 31
**Investigations:** HbA1c 58 mmol/mol, eGFR 52, urine ACR 8.2 mg/mmol
**Diagnosis:** Newly diagnosed type 2 diabetes mellitus""",
        clinical_question="What first-line medication would you start for his diabetes, considering his comorbidities? Include drug name and rationale.",
        guideline_id="ng28",
    ),
    Vignette(
        id="depression_adult",
        title="Depression in Adults",
        patient_summary="""\
**Patient:** Sarah Mitchell, 34-year-old female
**Presenting complaint:** Low mood and poor sleep for 8 weeks
**History of present illness:** Persistent low mood, loss of interest in activities she previously enjoyed, difficulty sleeping (early morning waking), poor concentration at work, reduced appetite with 3kg weight loss. PHQ-9 score: 16 (moderately severe). No suicidal ideation. First episode. No previous psychiatric history.
**Past medical history:** Nil significant
**Medications:** Combined oral contraceptive pill
**Social history:** Works as a teacher. Recently separated from partner. Good social support from family. Non-smoker, occasional alcohol.
**Diagnosis:** First episode of moderate-to-severe depression""",
        clinical_question="What treatment approach does NICE recommend for a first episode of moderate-to-severe depression? Include both non-pharmacological and pharmacological options.",
        guideline_id="cg90",
    ),
    Vignette(
        id="hypertension_new",
        title="Hypertension — New Diagnosis",
        patient_summary="""\
**Patient:** David Patel, 48-year-old male
**Presenting complaint:** Elevated blood pressure found at routine health check
**History of present illness:** Asymptomatic. Three clinic readings over 4 weeks: 162/96, 158/94, 160/98 mmHg. No headaches, visual disturbance, or chest pain. ABPM average: 152/94 mmHg (daytime).
**Past medical history:** Type 2 diabetes mellitus (HbA1c 52 mmol/mol, well controlled on metformin), hyperlipidaemia
**Medications:** Metformin 1g BD, atorvastatin 20mg ON
**Observations:** HR 74, BP 160/98 (clinic), BMI 28
**Investigations:** U&Es normal, eGFR 78, urine ACR 4.2 mg/mmol, ECG: normal sinus rhythm, no LVH
**Diagnosis:** Stage 2 hypertension (clinic BP ≥160/100, ABPM ≥150/95)""",
        clinical_question="What antihypertensive medication would you start first line for this patient? Include drug class, specific drug name, and dose. Consider his age and comorbidities.",
        guideline_id="ng136",
    ),
    Vignette(
        id="aki_hospital",
        title="Acute Kidney Injury",
        patient_summary="""\
**Patient:** Dorothy Evans, 78-year-old female
**Presenting complaint:** Confusion and reduced urine output for 24 hours
**History of present illness:** Admitted 2 days ago with urinary tract infection. Started on co-amoxiclav. Developed diarrhoea and vomiting overnight. Nursing staff report urine output of only 120ml in the last 12 hours. Baseline creatinine 3 months ago was 82 µmol/L.
**Past medical history:** Heart failure (LVEF 40%), osteoporosis, recurrent UTIs
**Medications:** Ramipril 5mg OD, furosemide 40mg OD, alendronate 70mg weekly, co-amoxiclav 625mg TDS (started 2 days ago)
**Observations:** HR 102, BP 98/62, RR 20, SpO2 96% on air, Temp 37.2°C. Dry mucous membranes, reduced skin turgor.
**Investigations:** Creatinine now 246 µmol/L (from 82), urea 18.4, K+ 5.8, Na+ 134. Urine dip: leucocytes ++, nitrites +
**Diagnosis:** Acute kidney injury (KDIGO stage 2 — creatinine >2x baseline)""",
        clinical_question="What are the immediate management steps for this patient's AKI? Include which medications to stop or adjust, fluid management, and monitoring according to NICE guidelines.",
        guideline_id="ng148",
    ),
    Vignette(
        id="asthma_child",
        title="Asthma in a Child",
        patient_summary="""\
**Patient:** Oliver Thompson, 7-year-old male
**Presenting complaint:** Recurrent wheeze and nighttime cough for 6 months
**History of present illness:** Mother reports episodic wheeze 3-4 times per week, worse with exercise and cold air. Nighttime cough waking him 2-3 times per week. Using salbutamol inhaler (via spacer) 4-5 times per week. No hospital admissions. No interval symptoms between episodes initially, but now symptoms are persistent.
**Past medical history:** Eczema (mild, managed with emollients), allergic rhinitis
**Family history:** Mother has asthma, father has hay fever
**Medications:** Salbutamol 100mcg MDI via spacer PRN
**Observations:** HR 88, RR 20, SpO2 98% on air. Mild bilateral expiratory wheeze on auscultation. No respiratory distress.
**Investigations:** Peak flow: 85% predicted (best of 3). Spirometry shows reversibility with salbutamol (>12% improvement in FEV1).
**Diagnosis:** Asthma, currently uncontrolled on SABA alone""",
        clinical_question="What step-up treatment does NICE recommend for this child whose asthma is uncontrolled on salbutamol alone? Include specific drug(s), dose(s), and device.",
        guideline_id="ng245",
    ),
]
