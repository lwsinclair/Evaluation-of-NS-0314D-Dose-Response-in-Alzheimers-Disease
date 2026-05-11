/* t002_adsl_flags/script.sas
 *
 * Adapted from Programs/ADSL.sas — the ADSL derivation. Original reads
 * from libname sdtm_raw "/home/u63430413/ACP-103-020/ADAM/RAW"; bundle's
 * autoexec defines an equivalent `dm` dataset.
 *
 * Exercises:
 *   - PROC FORMAT inVALUE definition for Y/N -> 1/0
 *   - Age-group binning (AGEGR1 / AGEGR1N) using nested IF/ELSE IF
 *   - UPCASE-driven race -> RACEN numeric lookup
 *   - ARMCD -> TRT01PN / TRT01AN treatment number assignment
 *   - INPUT() with the special ?? (suppress invalid-input notes) modifier
 *   - SCAN() to split out an ISO 8601 datetime's date portion
 *   - format statement attaching date11. / datetime16. on the fly
 *
 * The chained underscored datasets (adsl1 -> adsl2 -> adsl3) follow the
 * original's three-stage derivation pattern faithfully.
 */

OPTIONS VALIDVARNAME=upcase;

PROC FORMAT;
  inVALUE yn 'Y'=1
             'N'=0;
RUN;

data adsl1;
length AGEGR1 ASEX $20.;
set dm;

If COUNTRY="USA" then ACOUNTRY='United States of America';

if RFICDTC ne '' then RFICDT=input(RFICDTC,??is8601da.);
if BRTHDTC ne '' then BRTHDT=input(BRTHDTC,??is8601da.);
if RFPENDTC ne '' then RFPENDT=input(RFPENDTC,??is8601da.);
if DTHDTC ne '' then DTHDT=input(DTHDTC,??is8601da.);

if 18<=age<40 then do; agegr1=">=18, <40"; agegr1n=1; end;
else if 40<=age<65 then do; agegr1=">=40, <65"; agegr1n=2; end;
else if 65<=age<=75 then do; agegr1=">=65, <=75"; agegr1n=3; end;
else if 75<age then do; agegr1=">75"; agegr1n=4; end;

If SEX="M" then do; ASEX='Male'; ASEXN=1; end;
else if SEX="F" then do; ASEX='Female'; ASEXN=2; end;

if upcase(race) = 'WHITE' then racen = 1;
if upcase(race) = 'BLACK_OR_AFRICAN_AMERICAN' then racen = 2;
if upcase(race) = 'ASIAN' then racen = 3;
if upcase(race) = 'AMERICAN_INDIAN_OR_ALASKA_NATIVE' then racen = 4;
if upcase(race) = 'NATIVE_HAWAIIAN_OR_OTHER_PACIFIC_ISLANDER' then racen = 5;
if upcase(race) = 'UNKOWN' then racen = 98;
if upcase(race) = "OTHER" then racen = 99;

if upcase(ethnic) = 'HISPANIC_OR_LATINO' then ethnicn = 1;
if upcase(ethnic) = 'NOT_HISPANIC_OR_LATINO' then ethnicn = 2;

TRT01P=arm;
TRT01A=actarm;

if ARMCD='AB-5365101-50'  then TRT01PN=1;
if ARMCD='AB-5365101-100' then TRT01PN=2;
if ARMCD='AB-5365101-250' then TRT01PN=3;
if ARMCD='AB-5365101-450' then TRT01PN=4;

if ACTARMCD='AB-5365101-50'  then TRT01AN=1;
if ACTARMCD='AB-5365101-100' then TRT01AN=2;
if ACTARMCD='AB-5365101-250' then TRT01AN=3;
if ACTARMCD='AB-5365101-450' then TRT01AN=4;

/* trt start date & time */
if length(RFXSTDTC) > 10 then TR01SDTM=input(RFXSTDTC,??is8601dt.);
if RFXSTDTC ne '' then TR01SDT=input(scan(RFXSTDTC,1,'T'),??is8601da.);

/* trt end date & time */
if length(RFXENDTC) > 10 then TR01EDTM=input(RFXENDTC,??is8601dt.);
if RFXENDTC ne '' then TR01EDT=input(scan(RFXENDTC,1,'T'),??is8601da.);

TRTSDT=TR01SDT;
TRTEDT=TR01EDT;

if TR01SDT ne . and TR01EDT ne . then TRTDY=TR01EDT-TR01SDT+1;

if RFXSTDTC ne '' then SAFFL="Y"; else SAFFL="N";
SAFFN=input(SAFFL,yn.);

format RFICDT BRTHDT RFPENDT DTHDT TR01SDT TRTSDT TR01EDT TRTEDT date11.
       TR01SDTM TR01EDTM datetime16.;
run;

title "ADSL derivations — age, sex, race, ethnicity, treatment flags";
proc print data=adsl1;
  var USUBJID AGE AGEGR1 AGEGR1N ASEX ASEXN RACEN ETHNICN
      TRT01P TRT01PN TRT01A TRT01AN SAFFL SAFFN TRTSDT TRTEDT TRTDY;
run;
