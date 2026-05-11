/* t007_pgi_means autoexec
 *
 * Provides mock adam.adpgi and adam.adsl datasets that PGIT1.sas reads
 * from libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT".
 *
 * ADSL: 4 subjects per arm across 4 arms (16 total).
 * ADPGI: 16 subjects x 4 visits = 64 PGI measurement rows for the
 * PROC MEANS to summarise. AVAL values vary realistically by arm and
 * visit so the summary table differentiates per cell.
 */
options obs=200;

data ADSL;
  length USUBJID $20 TRT01A $20 SAFFL $1;
  input USUBJID $ TRT01A $ TRT01AN SAFFL $;
  datalines;
SUB-001 50_mg_QD  1 Y
SUB-002 50_mg_QD  1 Y
SUB-003 50_mg_QD  1 Y
SUB-004 50_mg_QD  1 Y
SUB-005 100_mg_QD 2 Y
SUB-006 100_mg_QD 2 Y
SUB-007 100_mg_QD 2 Y
SUB-008 100_mg_QD 2 Y
SUB-009 250_mg_QD 3 Y
SUB-010 250_mg_QD 3 Y
SUB-011 250_mg_QD 3 Y
SUB-012 250_mg_QD 3 Y
SUB-013 450_mg_QD 4 Y
SUB-014 450_mg_QD 4 Y
SUB-015 450_mg_QD 4 Y
SUB-016 450_mg_QD 4 Y
;
run;

data ADPGI;
  length USUBJID $20 TRTA $20 PARAMCD $8 PARAM $30 AVISIT $20 ANL01FL $1 SAFFL $1;
  input USUBJID $ TRTA $ TRTAN PARAMCD $ PARAM $ AVISITN AVISIT $ AVAL ANL01FL $ SAFFL $;
  datalines;
SUB-001 50_mg_QD  1 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-001 50_mg_QD  1 PGITOT PGI_Total 2 Day_15   2.5 Y Y
SUB-001 50_mg_QD  1 PGITOT PGI_Total 3 Day_29   2.0 Y Y
SUB-001 50_mg_QD  1 PGITOT PGI_Total 4 Day_43   2.0 Y Y
SUB-002 50_mg_QD  1 PGITOT PGI_Total 1 Baseline 3.5 Y Y
SUB-002 50_mg_QD  1 PGITOT PGI_Total 2 Day_15   3.0 Y Y
SUB-002 50_mg_QD  1 PGITOT PGI_Total 3 Day_29   2.5 Y Y
SUB-002 50_mg_QD  1 PGITOT PGI_Total 4 Day_43   2.5 Y Y
SUB-003 50_mg_QD  1 PGITOT PGI_Total 1 Baseline 2.5 Y Y
SUB-003 50_mg_QD  1 PGITOT PGI_Total 2 Day_15   2.0 Y Y
SUB-003 50_mg_QD  1 PGITOT PGI_Total 3 Day_29   1.5 Y Y
SUB-003 50_mg_QD  1 PGITOT PGI_Total 4 Day_43   1.5 Y Y
SUB-004 50_mg_QD  1 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-004 50_mg_QD  1 PGITOT PGI_Total 2 Day_15   2.0 Y Y
SUB-004 50_mg_QD  1 PGITOT PGI_Total 3 Day_29   2.0 Y Y
SUB-004 50_mg_QD  1 PGITOT PGI_Total 4 Day_43   1.5 Y Y
SUB-005 100_mg_QD 2 PGITOT PGI_Total 1 Baseline 3.5 Y Y
SUB-005 100_mg_QD 2 PGITOT PGI_Total 2 Day_15   2.5 Y Y
SUB-005 100_mg_QD 2 PGITOT PGI_Total 3 Day_29   2.0 Y Y
SUB-005 100_mg_QD 2 PGITOT PGI_Total 4 Day_43   1.5 Y Y
SUB-006 100_mg_QD 2 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-006 100_mg_QD 2 PGITOT PGI_Total 2 Day_15   2.0 Y Y
SUB-006 100_mg_QD 2 PGITOT PGI_Total 3 Day_29   2.0 Y Y
SUB-006 100_mg_QD 2 PGITOT PGI_Total 4 Day_43   1.5 Y Y
SUB-007 100_mg_QD 2 PGITOT PGI_Total 1 Baseline 4.0 Y Y
SUB-007 100_mg_QD 2 PGITOT PGI_Total 2 Day_15   2.5 Y Y
SUB-007 100_mg_QD 2 PGITOT PGI_Total 3 Day_29   2.0 Y Y
SUB-007 100_mg_QD 2 PGITOT PGI_Total 4 Day_43   1.5 Y Y
SUB-008 100_mg_QD 2 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-008 100_mg_QD 2 PGITOT PGI_Total 2 Day_15   2.0 Y Y
SUB-008 100_mg_QD 2 PGITOT PGI_Total 3 Day_29   1.5 Y Y
SUB-008 100_mg_QD 2 PGITOT PGI_Total 4 Day_43   1.0 Y Y
SUB-009 250_mg_QD 3 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-009 250_mg_QD 3 PGITOT PGI_Total 2 Day_15   2.0 Y Y
SUB-009 250_mg_QD 3 PGITOT PGI_Total 3 Day_29   1.5 Y Y
SUB-009 250_mg_QD 3 PGITOT PGI_Total 4 Day_43   1.0 Y Y
SUB-010 250_mg_QD 3 PGITOT PGI_Total 1 Baseline 3.5 Y Y
SUB-010 250_mg_QD 3 PGITOT PGI_Total 2 Day_15   2.0 Y Y
SUB-010 250_mg_QD 3 PGITOT PGI_Total 3 Day_29   1.5 Y Y
SUB-010 250_mg_QD 3 PGITOT PGI_Total 4 Day_43   1.0 Y Y
SUB-011 250_mg_QD 3 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-011 250_mg_QD 3 PGITOT PGI_Total 2 Day_15   1.5 Y Y
SUB-011 250_mg_QD 3 PGITOT PGI_Total 3 Day_29   1.0 Y Y
SUB-011 250_mg_QD 3 PGITOT PGI_Total 4 Day_43   1.0 Y Y
SUB-012 250_mg_QD 3 PGITOT PGI_Total 1 Baseline 4.0 Y Y
SUB-012 250_mg_QD 3 PGITOT PGI_Total 2 Day_15   2.5 Y Y
SUB-012 250_mg_QD 3 PGITOT PGI_Total 3 Day_29   1.5 Y Y
SUB-012 250_mg_QD 3 PGITOT PGI_Total 4 Day_43   1.0 Y Y
SUB-013 450_mg_QD 4 PGITOT PGI_Total 1 Baseline 3.5 Y Y
SUB-013 450_mg_QD 4 PGITOT PGI_Total 2 Day_15   1.5 Y Y
SUB-013 450_mg_QD 4 PGITOT PGI_Total 3 Day_29   1.0 Y Y
SUB-013 450_mg_QD 4 PGITOT PGI_Total 4 Day_43   0.5 Y Y
SUB-014 450_mg_QD 4 PGITOT PGI_Total 1 Baseline 4.0 Y Y
SUB-014 450_mg_QD 4 PGITOT PGI_Total 2 Day_15   1.5 Y Y
SUB-014 450_mg_QD 4 PGITOT PGI_Total 3 Day_29   1.0 Y Y
SUB-014 450_mg_QD 4 PGITOT PGI_Total 4 Day_43   0.5 Y Y
SUB-015 450_mg_QD 4 PGITOT PGI_Total 1 Baseline 3.0 Y Y
SUB-015 450_mg_QD 4 PGITOT PGI_Total 2 Day_15   1.0 Y Y
SUB-015 450_mg_QD 4 PGITOT PGI_Total 3 Day_29   0.5 Y Y
SUB-015 450_mg_QD 4 PGITOT PGI_Total 4 Day_43   0.5 Y Y
SUB-016 450_mg_QD 4 PGITOT PGI_Total 1 Baseline 3.5 Y Y
SUB-016 450_mg_QD 4 PGITOT PGI_Total 2 Day_15   1.5 Y Y
SUB-016 450_mg_QD 4 PGITOT PGI_Total 3 Day_29   1.0 Y Y
SUB-016 450_mg_QD 4 PGITOT PGI_Total 4 Day_43   0.5 Y Y
;
run;
