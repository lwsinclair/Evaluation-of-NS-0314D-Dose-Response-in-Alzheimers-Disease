/* t005_vs_pivot autoexec
 *
 * Provides the mock raw.VS dataset that VS.sas reads from libname
 * raw "/home/u63430413/ACP-103-020/RAW". Wide-format vital signs:
 * one row per measurement event with SYSBP / DIABP / PULSE / RESP /
 * TEMP / SHT / SWT / BMI as separate columns. The script pivots
 * this to long-format SDTM-VS via multiple OUTPUT statements.
 */
options obs=100;

data VS;
  length SUBJECT $10 SITE $10 VSTDT $30 VISITDT $11 VSEVAL $20
         SYSBP $4 DIABP $4 PULSE $4 RESP $4 TEMP $5
         SHT $5 SWT $5 BMI $5;
  input SUBJECT $ SITE $ VSTDT $ VISITDT $ VSEVAL $
        SYSBP $ DIABP $ PULSE $ RESP $ TEMP $ TEMPU SHT $ SWT $ BMI $;
  datalines;
ABC001 SITE001 Screening 12SEP2023 5min_Supine 122 78 68 14 98.4 1 178 175 22.1
ABC001 SITE001 Day_1     01OCT2023 5min_Supine 124 80 72 15 98.6 1 178 174 22.0
ABC002 SITE001 Screening 12SEP2023 5min_Supine 138 88 82 16 99.1 1 165 142 22.4
ABC002 SITE001 Day_1     01OCT2023 1min_Standing 142 90 90 16 99.0 1 . 142 .
ABC003 SITE002 Screening 13SEP2023 5min_Supine 118 76 64 12 98.2 1 170 165 22.0
ABC003 SITE002 Day_15    15OCT2023 5min_Supine 120 78 66 14 98.4 1 . 164 .
ABC004 SITE002 Day_29    29OCT2023 5min_Supine 130 84 70 14 37.2 2 . . .
;
run;
