/* t001_dm_demog/script.sas
 *
 * Adapted from Programs/DM.sas — the SDTM DM mapping block. The original
 * pulls from libname raw "/home/u63430413/ACP-103-020/RAW"; here the
 * autoexec defines the same `demog` and `inco` datasets inline.
 *
 * Exercises:
 *   - DATA step with LENGTH + RENAME of incoming columns
 *   - SUBSTR, LEFT, COMPRESS string functions
 *   - INPUT(... ,date11.) and PUT(... ,is8601da.) date conversion
 *   - Cascaded IF / ELSE IF lookup of numeric race and sex codes
 *   - MERGE of two pre-sorted datasets by USUBJID
 *
 * The PROC PRINT at the bottom is added so the bundle's output is the
 * mapped SDTM-shaped table — easy to eyeball.
 */

OPTIONS VALIDVARNAME=upcase;

data dm1;
length race $30. SUBJID $10. SITEID $3. USUBJID $40.;
set demog(rename=(age=age1 sex=sex1 race1=race1_in));

STUDYID= "ACP-103-020";
DOMAIN="DM";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);
BRTHDTC=put(input(BRTHDT,date11.),is8601da.);
AGE=age1;
AGEU="YEARS";

if sex1 eq 1 then SEX="M";
else if sex1 eq 2 then SEX="F";

If RACE1_in eq 1 then RACE= "WHITE";
else If RACE1_in eq 2 then RACE="BLACK OR AFRICAN AMERICAN";
else If RACE1_in eq 3 then RACE="ASIAN";
else if RACE1_in in (4 99) then RACE="OTHER";

COUNTRY="USA";
keep STUDYID DOMAIN SUBJID SITEID USUBJID BRTHDTC AGE AGEU SEX RACE COUNTRY RACEOTH;
run;

data dm2;
length SUBJID $10. SITEID $3. USUBJID $40.;
set inco;

STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

RFICDTC=ICFDATE;
keep USUBJID RFICDTC;
run;

proc sort data=dm1; by USUBJID; run;
proc sort data=dm2; by USUBJID; run;

data DM;
  merge dm1(in=a) dm2;
  by USUBJID;
  if a;
run;

title "SDTM DM mapping (12 subjects)";
proc print data=DM;
  var USUBJID SUBJID SITEID BRTHDTC AGE SEX RACE COUNTRY RFICDTC;
run;
