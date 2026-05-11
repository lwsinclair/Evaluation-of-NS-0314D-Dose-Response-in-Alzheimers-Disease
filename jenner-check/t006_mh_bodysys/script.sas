/* t006_mh_bodysys/script.sas
 *
 * Adapted from Programs/MH.sas — the Medical History domain mapping.
 * Original reads from libname raw "/home/u63430413/ACP-103-020/RAW";
 * autoexec ships an equivalent inline MH table and a small sdtm.dm
 * stand-in for the merge that derives MHSTDY.
 *
 * Exercises:
 *   - DATA step with USUBJID construction from SUBJECT/SITE fields
 *   - PUT(MHMM, Z2.) and PUT(MHYY, Z4.) zero-padding numeric formats
 *   - COMPRESS string-concatenation of partial-date components
 *   - Numeric body-system code (BDYSYS 1..14) -> MHBODSYS label lookup
 *     covering every IF/THEN arm
 *   - MHONGO indicator -> MHENRTPT "ONGOING" derivation
 *   - MERGE with stand-in sdtm.dm on USUBJID to attach RFSTDTC and
 *     compute MHSTDY = MHSTDT - rfstdt + 1
 */

OPTIONS VALIDVARNAME=upcase;

data MH1;
length USUBJID $40. MHBODSYS $200.;
set MH;

STUDYID= "ACP-103-020";
DOMAIN="MH";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

MHREFID=MHSEQ;
MHTERM=MHCOND;

MHMM1=PUT(MHMM,Z2.);
MHYY1=PUT(MHYY,Z4.);
MHSTDTC=COMPRESS(MHYY1||"-"||MHMM1);

if MHTERM ne " " then MHCAT="General Medical History";

MHDECOD=MHTERM;

if BDYSYS ne . then do;
  if BDYSYS eq 1  then MHBODSYS="Dermatological";
  if BDYSYS eq 2  then MHBODSYS="HEENT";
  if BDYSYS eq 3  then MHBODSYS="Respiratory";
  if BDYSYS eq 4  then MHBODSYS="Cardiovascular";
  if BDYSYS eq 5  then MHBODSYS="Gastrointestinal";
  if BDYSYS eq 6  then MHBODSYS="Endocrine/metabolic";
  if BDYSYS eq 7  then MHBODSYS="Genitourinary";
  if BDYSYS eq 8  then MHBODSYS="Neurological";
  if BDYSYS eq 9  then MHBODSYS="Blood/Lymphatic";
  if BDYSYS eq 10 then MHBODSYS="Musculoskeletal";
  if BDYSYS eq 11 then MHBODSYS="Allergies";
  if BDYSYS eq 12 then MHBODSYS="Psychiatric";
  if BDYSYS eq 13 then MHBODSYS="Surgical";
  if BDYSYS eq 14 then MHBODSYS="Other";
end;

if MHONGO eq 1 then MHENRTPT="ONGOING";

keep STUDYID DOMAIN SUBJID SITEID USUBJID MHREFID MHTERM MHSTDTC MHCAT MHDECOD MHBODSYS MHENRTPT;
RUN;

proc sort data=mh1; by usubjid; run;
proc sort data=dm;  by usubjid; run;

data mh2;
  merge mh1(in=a) dm(in=b keep=usubjid rfstdtc);
  by usubjid;
  if a and b;

  MHSTDT = input(MHSTDTC, ??is8601da.);
  rfstdt = input(rfstdtc, ??is8601da.);

  if rfstdt ne . and MHSTDT ne . then do;
    if MHSTDT ge rfstdt then mhstdy = MHSTDT - rfstdt + 1;
    else mhstdy = MHSTDT - rfstdt;
  end;
run;

title "SDTM MH — body-system mapping, ongoing flag, study day";
proc print data=mh2;
  var USUBJID MHREFID MHTERM MHBODSYS MHCAT MHSTDTC MHENRTPT mhstdy;
run;
