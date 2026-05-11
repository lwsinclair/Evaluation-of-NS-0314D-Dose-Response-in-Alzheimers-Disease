/* t004_adae_tlf/script.sas
 *
 * Adapted from Programs/adaeT1.sas — the AE-by-SOC summary table.
 * Original reads from libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
 * bundle's autoexec ships equivalent inline ADSL (20 subjects across 4
 * dose arms) and ADAE (42 events) tables.
 *
 * Exercises:
 *   - PROC SQL with INTO: macro variables (the running %let counts per arm)
 *   - %put statements logging the counts
 *   - PROC SORT NODUPKEY for de-duplication per subject/event level
 *   - PROC FREQ producing an OUT= dataset with multi-way crossing
 *   - DATA-step % calculation with division by the SQL-derived macro vars
 *   - PUT(... ,best.) numeric-to-character formatting + concatenation
 *
 * Trailing PROC PRINT renders the two computed summary tables.
 */

options validvarname=upcase;

/* Per-arm safety-population counts pulled into macro variables. */
proc sql noprint;
  select count(distinct usubjid) into: tot1 from ADSL where saffl='Y' and trt01an=1;
  select count(distinct usubjid) into: tot2 from ADSL where saffl='Y' and trt01an=2;
  select count(distinct usubjid) into: tot3 from ADSL where saffl='Y' and trt01an=3;
  select count(distinct usubjid) into: tot4 from ADSL where saffl='Y' and trt01an=4;
quit;

%put NOTE: 50_mg_QD  arm denom = &tot1;
%put NOTE: 100_mg_QD arm denom = &tot2;
%put NOTE: 250_mg_QD arm denom = &tot3;
%put NOTE: 450_mg_QD arm denom = &tot4;

/* Safety-pop AEs only, one row per subject/event for the SOC roll-up. */
data ae;
  set ADAE;
  where saffl='Y';
  keep usubjid trta trtan trtp trtpn aebodsys aedecod;
run;

/* SOC-level: deduplicate per subject/SOC then count subjects with >=1. */
proc sort data=ae out=subji nodupkey;
  by trtan trta aebodsys usubjid;
run;

proc freq data=subji noprint;
  tables trtan*trta*aebodsys / out=subji2 (drop=percent);
run;

data count_soc;
  set subji2;
  if count ne . and trtan=1 then PCT=(count / &tot1)*100;
  if count ne . and trtan=2 then PCT=(count / &tot2)*100;
  if count ne . and trtan=3 then PCT=(count / &tot3)*100;
  if count ne . and trtan=4 then PCT=(count / &tot4)*100;
  pct1=round(pct,0.01);
  if pct1 ne . then NPCT=strip(put(count,best.) || "  (" || strip(put(pct1,best.)) || "%)");
run;

title "AE SOC summary — count and percent of subjects with >=1 event, by dose arm";
proc print data=count_soc;
  var trtan trta aebodsys count pct1 npct;
run;

/* PT-level: same logic one level deeper. */
proc sort data=ae out=subji1 nodupkey;
  by trtan trta aebodsys aedecod usubjid;
run;

proc freq data=subji1 noprint;
  tables trtan*trta*aebodsys*aedecod / out=subji3 (drop=percent);
run;

data count_pt;
  set subji3;
  if count ne . and trtan=1 then PCT=(count / &tot1)*100;
  if count ne . and trtan=2 then PCT=(count / &tot2)*100;
  if count ne . and trtan=3 then PCT=(count / &tot3)*100;
  if count ne . and trtan=4 then PCT=(count / &tot4)*100;
  pct1=round(pct,0.01);
  if pct1 ne . then NPCT=strip(put(count,best.) || "  (" || strip(put(pct1,best.)) || "%)");
run;

title "AE PT summary — preferred term within SOC by dose arm";
proc print data=count_pt;
  var trtan trta aebodsys aedecod count pct1 npct;
run;
