/* t005_vs_pivot/script.sas
 *
 * Adapted from Programs/VS.sas — the wide-to-long pivot block. The
 * original reads from libname raw "/home/u63430413/ACP-103-020/RAW";
 * autoexec ships an equivalent inline VS dataset.
 *
 * Exercises:
 *   - DATA step with one input row producing many output rows via
 *     multiple OUTPUT statements (the canonical wide -> long pivot)
 *   - Conditional OUTPUT guarded by IF NOT-EMPTY on each measurement
 *   - Per-test VSTESTCD assignment + units string lookup
 *   - VSEVAL -> VSPOS + VSTPT mapping (Supine vs Standing position)
 *   - INPUT(VSORRES, ?? best.) safe numeric coercion for VSSTRESN
 *
 * Trailing PROC PRINT renders the long-format SDTM VS output.
 */

OPTIONS VALIDVARNAME=upcase;

data VS1;
length USUBJID $40. VSTEST VSTESTCD VSORRES VSORRESU $100. VSPOS $50.;
set VS;

STUDYID= "ACP-103-020";
DOMAIN="VS";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

if find(VSTDT,'Screening','i') then do; visit ='Screening';   visitnum=10; end;
if find(VSTDT,'Day_1','i')     then do; visit= 'Day 1';       visitnum=15; end;
if find(VSTDT,'Day_15','i')    then do; visit ='Day 15';      visitnum=25; end;
if find(VSTDT,'Day_29','i')    then do; visit ='Day 29';      visitnum=35; end;

IF SYSBP NE '' THEN DO;
  VSTEST="Systolic Blood Pressure";
  VSTESTCD="SYSBP";
  VSORRES=STRIP(SYSBP);
  VSORRESU="mmHg";
  if VSEVAL="5min_Supine"   then VSPOS="Supine";
  if VSEVAL="1min_Standing" then VSPOS="Standing";
  if VSEVAL="5min_Supine"   then VSTPT="5 min post";
  if VSEVAL="1min_Standing" then VSTPT="1 min post";
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF DIABP NE '' THEN DO;
  VSTEST="Diastolic Blood Pressure";
  VSTESTCD="DIABP";
  VSORRES=strip(DIABP);
  VSORRESU="mmHg";
  if VSEVAL="5min_Supine"   then VSPOS="Supine";
  if VSEVAL="1min_Standing" then VSPOS="Standing";
  if VSEVAL="5min_Supine"   then VSTPT="5 min post";
  if VSEVAL="1min_Standing" then VSTPT="1 min post";
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF PULSE NE '' THEN DO;
  VSTEST="Pulse Rate";
  VSTESTCD="PULSE";
  VSORRES=strip(PULSE);
  VSORRESU="beats/minute";
  if VSEVAL="5min_Supine"   then VSPOS="Supine";
  if VSEVAL="1min_Standing" then VSPOS="Standing";
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF RESP NE '' THEN DO;
  VSTEST="Respiratory Rate";
  VSTESTCD="RESP";
  VSORRES=strip(RESP);
  VSORRESU="breaths/minute";
  VSPOS='';
  VSTPT='';
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF TEMP NE '' THEN DO;
  VSTEST="Temperature";
  VSTESTCD="TEMP";
  VSORRES=strip(TEMP);
  if TEMPU=1 then VSORRESU = "F";
  else if TEMPU=2 then VSORRESU = "C";
  VSPOS='';
  VSTPT='';
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF SHT NE '' THEN DO;
  VSTEST="Height";
  VSTESTCD="HEIGHT";
  VSORRES=strip(SHT);
  VSORRESU="cm";
  VSPOS='';
  VSTPT='';
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF SWT NE '' THEN DO;
  VSTEST="Weight";
  VSTESTCD="WEIGHT";
  VSORRES=strip(SWT);
  VSORRESU="lbs";
  VSPOS='';
  VSTPT='';
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

IF BMI NE '' THEN DO;
  VSTEST="Body Mass Index";
  VSTESTCD="BMI";
  VSORRES=strip(BMI);
  VSORRESU="kg/m2";
  VSPOS='';
  VSTPT='';
  VSSTRESC=strip(VSORRES);
  VSSTRESN=input(VSSTRESC,??best.);
  VSSTRESU=VSORRESU;
  OUTPUT;
END;

KEEP STUDYID DOMAIN USUBJID VSTEST VSORRES VSORRESU VSPOS VSTPT
     VSTESTCD VSSTRESC VSSTRESN VSSTRESU VISIT VISITNUM;
RUN;

title "SDTM VS — wide to long pivot, 7 source rows -> many measurement rows";
proc print data=VS1;
  var USUBJID VISIT VISITNUM VSTESTCD VSTEST VSORRES VSORRESU VSSTRESN VSPOS;
run;
