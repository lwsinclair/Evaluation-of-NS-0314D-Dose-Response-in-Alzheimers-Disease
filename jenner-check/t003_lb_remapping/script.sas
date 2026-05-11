/* t003_lb_remapping/script.sas
 *
 * Adapted from Programs/LB.sas — the LBHE (hematology) block. Original
 * reads from libname raw "/home/u63430413/ACP-103-020/RAW"; bundle
 * autoexec supplies an equivalent inline LBHE table.
 *
 * Exercises:
 *   - DATA step with RENAME on the SET statement
 *   - SUBSTR / LEFT / COMPRESS string concatenation for USUBJID build
 *   - FIND() with case-insensitive 'i' modifier picking the visit phase
 *     (DATALINES uses Day_1 / Day_15 / Follow-Up in place of spaces so
 *      list-style INPUT keeps the visit token intact; the FIND() calls
 *      still match because the token itself is preserved.)
 *   - INPUT()/PUT() date11 -> is8601da conversion
 *   - Cascaded IF-THEN remapping of LBTEST -> LBTESTCD (18 hematology
 *     items in the original; bundle exercises the 12 used in mock data)
 *   - EPOCH derivation from VISITNUM ranges
 *
 * Trailing PROC PRINT renders the harmonised SDTM-shaped output.
 */

OPTIONS VALIDVARNAME=upcase;

data LB2;
length USUBJID $40. LBTEST LBTESTCD LBCAT $200.;
set LBHE(RENAME=(LBTEST=LBTEST1 LBORRES=LBORRES1 LBORRESU=LBORRESU1));

STUDYID= "ACP-103-020";
DOMAIN="LB";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

if find(VSTDT,'Screening','i') then do; visit ='Screening';   visitnum=10; end;
if find(VSTDT,'Day_1','i')     then do; visit ='Day 1';       visitnum=15; end;
if find(VSTDT,'Day_15','i')    then do; visit ='Day 15';      visitnum=25; end;
if find(VSTDT,'Day_29','i')    then do; visit ='Day 29';      visitnum=35; end;
if find(VSTDT,'Day_43','i')    then do; visit ='Day 43';      visitnum=45; end;
if find(VSTDT,'Follow-Up','i') then do; visit ='Follow-Up';   visitnum=55; end;
if find(VSTDT,'Unscheduled','i') then do; visit ='Unscheduled'; end;

if VISITDT ne '' then LBDTC = PUT(INPUT(VISITDT, date11.), is8601da.);

if visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45 then EPOCH ="TREATMENT";
else if visitnum = 55 then EPOCH ="FOLLOW-UP";
else EPOCH="";

if SAMPNUM ne "" then LBSPID=compress(SAMPNUM);

IF LBORRES1 NE '' THEN LBORRES=LBORRES1;
IF LBORRESU1 NE '' THEN LBORRESU=LBORRESU1;
LBSTRESC=LBORRES;
LBSTRESU=LBORRESU;
LBSTRESN=input(LBORRES, best.);

if LBSTRESC ne "" then do;
  if LBABN eq 1 then LBNRIND="Abnormal";
  else LBNRIND="Normal";
end;

LBCAT="HEMATOLOGY";

/* LBTEST -> LBTESTCD short-name lookup (subset of the original's 18) */
if LBTEST1="Basophils"      then LBTESTCD="BASO";
if LBTEST1="Eosinophils"    then LBTESTCD="EOS";
if LBTEST1="Hematocrit"     then LBTESTCD="HCT";
if LBTEST1="Hemoglobin"     then LBTESTCD="HGB";
if LBTEST1="Lymphocytes"    then LBTESTCD="LYM";
if LBTEST1="Monocytes"      then LBTESTCD="MONO";
if LBTEST1="Neutrophils"    then LBTESTCD="NEUT";
if LBTEST1="Platelet_Count" then LBTESTCD="PLAT";
if LBTEST1="RBC"            then LBTESTCD="RBC";
if LBTEST1="WBC"            then LBTESTCD="WBC";

/* LBTEST -> LBTEST full-name normalisation (subset of the original's 18) */
if LBTEST1="Basophils"      then LBTEST="Basophils";
if LBTEST1="Eosinophils"    then LBTEST="Eosinophils";
if LBTEST1="Hematocrit"     then LBTEST="Hematocrit";
if LBTEST1="Hemoglobin"     then LBTEST="Hemoglobin";
if LBTEST1="Lymphocytes"    then LBTEST="Lymphocytes";
if LBTEST1="Monocytes"      then LBTEST="Monocytes";
if LBTEST1="Neutrophils"    then LBTEST="Neutrophils";
if LBTEST1="Platelet_Count" then LBTEST="Platelets";
if LBTEST1="RBC"            then LBTEST="Erythrocytes";
if LBTEST1="WBC"            then LBTEST="Leukocytes";

KEEP STUDYID DOMAIN USUBJID LBSPID LBTESTCD LBTEST LBCAT LBORRES LBORRESU
     LBSTRESC LBSTRESU LBSTRESN LBNRIND VISITNUM VISIT EPOCH LBDTC;
RUN;

title "SDTM LB (Hematology) — remapped tests, visits, EPOCHs";
proc print data=LB2;
  var USUBJID LBTESTCD LBTEST LBORRES LBORRESU LBSTRESN LBNRIND VISIT VISITNUM EPOCH LBDTC;
run;
