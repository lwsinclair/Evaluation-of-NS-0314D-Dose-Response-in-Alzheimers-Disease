/* t007_pgi_means/script.sas
 *
 * Adapted from Programs/PGIT1.sas — the PGI summary table by treatment
 * and visit. Original reads from libname ADAM "/home/u63430413/...";
 * autoexec ships an equivalent ADSL (16 subjects across 4 dose arms)
 * and ADPGI (64 PGI rows = 4 visits x 16 subjects).
 *
 * Exercises:
 *   - PROC FREQ producing a Big-N denominator table with RENAME=
 *     dataset option (drop=per:, rename=trt01an=trtan ...)
 *   - WHERE filter on the safety + analysis flags
 *   - PROC SORT NODUPKEY for per-(arm, visit, subject) deduplication
 *   - PROC MEANS NOPRINT with BY groups and an OUTPUT statement that
 *     pulls multiple statistics (n, mean, std, min, max, median) into
 *     a single dataset
 *   - DATA-step PUT() formatting of N / Mean / SD / Median / Min / Max
 *     into the analyst-facing strings, with the canonical "    -"
 *     fallback for empty cells
 *   - MERGE of stats with BigN denominators by trtan/trta
 */

options validvarname=upcase;

/* Big-N: subject counts per dose arm pulled from ADSL. */
proc freq data=ADSL noprint;
  tables trt01an*trt01a / out=BigN (drop=per: rename=(trt01an=trtan trt01a=trta count=BigN));
run;

/* Filter the PGI rows we want to summarise. */
data lb;
  set ADPGI;
  where saffl="Y" and avisitn ne . and anl01fl="Y";
  keep trtan trta paramcd param avisitn avisit aval usubjid;
run;

proc sort data=lb out=lb1 nodupkey;
  by trtan trta paramcd param avisitn avisit usubjid;
run;

/* PROC MEANS with an OUTPUT dataset is the core of the summary table. */
proc means data=lb1 noprint;
  by trtan trta paramcd param avisitn avisit;
  var aval;
  output out=statlb n=n mean=mean std=sd min=min max=max median=median;
run;

/* PUT() formatting into analyst-facing strings, with the canonical
 * "     -" fallback for missing values. */
data final;
  set statlb;
  if n ne .       then _n=put(n,best.);
  if min ne .     then _min=put(min,8.);     else _min="     -";
  if max ne .     then _max=put(max,8.);     else _max="     -";
  if mean ne .    then _mean=put(mean,8.1);  else _mean="     -";
  if median ne .  then _median=put(median,8.1); else _median="     -";
  if sd ne .      then _sd=put(sd,8.2);      else _sd="    -";
run;

proc sort data=BigN;  by trtan trta; run;
proc sort data=final; by trtan trta; run;

/* Join Big-N with stats. */
data pg;
  merge final BigN;
  by trtan trta;
run;

title "PGI Total — N, Mean, SD, Median, Min, Max by treatment and visit";
proc print data=pg;
  var paramcd trtan trta avisitn avisit BigN _n _mean _sd _median _min _max;
run;
