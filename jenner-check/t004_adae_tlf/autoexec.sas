/* t004_adae_tlf autoexec
 *
 * Provides mock adam.adsl and adam.adae datasets that adaeT1.sas reads.
 * 20 ADSL subjects evenly split across the 4 dose arms (TRT01AN 1-4) plus
 * 50 AE event rows so PROC SQL INTO: counts, the PROC FREQ x-tabs, and
 * PROC TRANSPOSE end up with realistic non-zero values.
 */
options obs=200;

data ADSL;
  length USUBJID $40 TRT01A $20 SAFFL $1;
  input USUBJID $ TRT01A $ TRT01AN SAFFL $;
  datalines;
SUB-001 50_mg_QD  1 Y
SUB-002 50_mg_QD  1 Y
SUB-003 50_mg_QD  1 Y
SUB-004 50_mg_QD  1 Y
SUB-005 50_mg_QD  1 Y
SUB-006 100_mg_QD 2 Y
SUB-007 100_mg_QD 2 Y
SUB-008 100_mg_QD 2 Y
SUB-009 100_mg_QD 2 Y
SUB-010 100_mg_QD 2 Y
SUB-011 250_mg_QD 3 Y
SUB-012 250_mg_QD 3 Y
SUB-013 250_mg_QD 3 Y
SUB-014 250_mg_QD 3 Y
SUB-015 250_mg_QD 3 Y
SUB-016 450_mg_QD 4 Y
SUB-017 450_mg_QD 4 Y
SUB-018 450_mg_QD 4 Y
SUB-019 450_mg_QD 4 Y
SUB-020 450_mg_QD 4 Y
;
run;

data ADAE;
  length USUBJID $40 TRTA $20 TRTP $20 SAFFL $1 AEBODSYS $50 AEDECOD $50;
  input USUBJID $ TRTA $ TRTAN TRTP $ TRTPN SAFFL $ AEBODSYS $ AEDECOD $;
  datalines;
SUB-001 50_mg_QD  1 50_mg_QD  1 Y Nervous_system Headache
SUB-001 50_mg_QD  1 50_mg_QD  1 Y GI_disorders Nausea
SUB-002 50_mg_QD  1 50_mg_QD  1 Y Nervous_system Dizziness
SUB-003 50_mg_QD  1 50_mg_QD  1 Y GI_disorders Nausea
SUB-004 50_mg_QD  1 50_mg_QD  1 Y Nervous_system Headache
SUB-005 50_mg_QD  1 50_mg_QD  1 Y Skin_disorders Rash
SUB-006 100_mg_QD 2 100_mg_QD 2 Y Nervous_system Headache
SUB-006 100_mg_QD 2 100_mg_QD 2 Y GI_disorders Diarrhea
SUB-007 100_mg_QD 2 100_mg_QD 2 Y GI_disorders Nausea
SUB-007 100_mg_QD 2 100_mg_QD 2 Y Nervous_system Insomnia
SUB-008 100_mg_QD 2 100_mg_QD 2 Y Skin_disorders Rash
SUB-009 100_mg_QD 2 100_mg_QD 2 Y Nervous_system Headache
SUB-009 100_mg_QD 2 100_mg_QD 2 Y Cardiac_disorders Palpitations
SUB-010 100_mg_QD 2 100_mg_QD 2 Y GI_disorders Vomiting
SUB-011 250_mg_QD 3 250_mg_QD 3 Y Nervous_system Headache
SUB-011 250_mg_QD 3 250_mg_QD 3 Y Nervous_system Dizziness
SUB-011 250_mg_QD 3 250_mg_QD 3 Y GI_disorders Nausea
SUB-012 250_mg_QD 3 250_mg_QD 3 Y Skin_disorders Pruritus
SUB-012 250_mg_QD 3 250_mg_QD 3 Y GI_disorders Diarrhea
SUB-013 250_mg_QD 3 250_mg_QD 3 Y Nervous_system Headache
SUB-013 250_mg_QD 3 250_mg_QD 3 Y Cardiac_disorders Tachycardia
SUB-014 250_mg_QD 3 250_mg_QD 3 Y GI_disorders Vomiting
SUB-014 250_mg_QD 3 250_mg_QD 3 Y Nervous_system Headache
SUB-015 250_mg_QD 3 250_mg_QD 3 Y Skin_disorders Rash
SUB-015 250_mg_QD 3 250_mg_QD 3 Y Skin_disorders Pruritus
SUB-015 250_mg_QD 3 250_mg_QD 3 Y Nervous_system Somnolence
SUB-016 450_mg_QD 4 450_mg_QD 4 Y Nervous_system Headache
SUB-016 450_mg_QD 4 450_mg_QD 4 Y Nervous_system Dizziness
SUB-016 450_mg_QD 4 450_mg_QD 4 Y GI_disorders Nausea
SUB-016 450_mg_QD 4 450_mg_QD 4 Y GI_disorders Diarrhea
SUB-017 450_mg_QD 4 450_mg_QD 4 Y Cardiac_disorders Palpitations
SUB-017 450_mg_QD 4 450_mg_QD 4 Y Cardiac_disorders Tachycardia
SUB-017 450_mg_QD 4 450_mg_QD 4 Y Nervous_system Headache
SUB-018 450_mg_QD 4 450_mg_QD 4 Y Skin_disorders Rash
SUB-018 450_mg_QD 4 450_mg_QD 4 Y Skin_disorders Pruritus
SUB-018 450_mg_QD 4 450_mg_QD 4 Y GI_disorders Vomiting
SUB-019 450_mg_QD 4 450_mg_QD 4 Y Nervous_system Insomnia
SUB-019 450_mg_QD 4 450_mg_QD 4 Y Nervous_system Headache
SUB-019 450_mg_QD 4 450_mg_QD 4 Y Cardiac_disorders Hypertension
SUB-020 450_mg_QD 4 450_mg_QD 4 Y GI_disorders Diarrhea
SUB-020 450_mg_QD 4 450_mg_QD 4 Y Skin_disorders Rash
SUB-020 450_mg_QD 4 450_mg_QD 4 Y Nervous_system Headache
SUB-020 450_mg_QD 4 450_mg_QD 4 Y GI_disorders Constipation
;
run;
