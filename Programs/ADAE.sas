************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ADAE						;
*	Program:	T88ADCM             			;
*   Date:		01-04-2024						;
*	Description: Creation of ADAE dataset       ;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname sdtm_raw "/home/u63430413/ACP-103-020/ADAM/RAW";
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname produc "/home/u63430413/pr";
 

OPTIONS VALIDVARNAME=upcase;

/* SUPPAE DATASET */

data suppae1;
set sdtm_raw.suppae;
WHERE QNAM IN ('AEDLTOX','CONMEDID');
AESEQ=input(IDVARVAL,best.);
run;

PROC SORT DATA=suppae1;
by USUBJID AESEQ;
RUN;

proc transpose data=suppae1 out=suppae2 (drop=_: );
by USUBJID AESEQ;
ID QNAM;
VAR QVAL;

RUN;

DATA AE_SUPPCM;
MERGE sdtm_raw.AE (IN=A)  suppae2(IN=B);
BY USUBJID ;
IF A;
AEDLTTOX=AEDLTOX;
AECMEDID=CONMEDID;
RUN;

/* MERGE WITH ADSL  */

DATA ADAE1;
LENGTH arel asev $200.;
MERGE ADAM.ADSL(IN=A) AE_SUPPCM(IN=B);
BY USUBJID ;
IF A AND B;

ADECOD=AEDECOD;

TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;

 if AEREL="" then AREL="RELATED";
 else if AEREL in ("DEFINITELY RELATED", "POSSIBLY RELATED", "PROBABLY RELATED", "RELATED")
 then AREL="RELATED";
 else if AEREL in ("UNLIKELY RELATED", "NOT RELATED") then AREL="NOT RELATED";


 if AETOXGR='1' then do; ASEV='Mild'; ASEVN=1; end;
 else if AETOXGR='2' then do; ASEV='Moderate'; ASEVN=2; end;
 else if AETOXGR='3' then do; ASEV='Severe'; ASEVN=3; end;
 else if AETOXGR='4' then do; ASEV='Life-threatening'; ASEVN=4; end;
 else if AETOXGR in ('5','') then do; ASEV='Death'; ASEVN=5; end;


 
/*  EXTRACTING YEAR MONTH DAY */

AES_YEAR=SCAN(AESTDTC,1,'-');
AES_MONTH=SCAN(AESTDTC,2,'-');
AES_DAY=SCAN(AESTDTC,3,'-');

TRTSDT1=PUT(TRTSDT,??IS8601DA.);

TRTS_YEAR = SCAN(TRTSDT1,1,'-');
TRTS_MONTH = SCAN(TRTSDT1,2,'-');
TRTS_DAY = SCAN(TRTSDT1,3,'-');

IF AESTDTC EQ '' THEN ASTDTF='Y';
ELSE IF LENGTH(AESTDTC) EQ 4 THEN ASTDTF='M';
ELSE IF LENGTH(AESTDTC) EQ 7 THEN ASTDTF='D';

/* FOR FULL DATE */

IF LENGTH(AESTDTC) GE 10 THEN  ASTDT=INPUT(AESTDTC,??IS8601DA.);


/* ENTEIR DATE IS MISSING */

ELSE IF ASTDTF = 'Y' THEN  ASTDT=TRTSTDT;

/* MONTH AND DAY IS MISSING  */

ELSE IF ASTDTF EQ 'M' THEN DO;

/* IF AESTDTC YEAR = TRTSTDT YEAR */
IF AES_YEAR=TRTS_YEAR THEN ASTDT=TRTSTDT;

/* IF AESTDTC YEAR < TRTSTDT YEAR */
IF  AES_YEAR LT TRTS_YEAR THEN ASTDT=INPUT(CATX('-',STRIP(AES_YEAR),'12-31'),IS8601DA.);

/* IF AESTDTC YEAR > TRTSTDT YEAR */
IF AES_YEAR GT TRTS_YEAR THEN ASTDT=INPUT(CATX('-',STRIP(AES_YEAR),'01-01'),IS8601DA.);
END;

/* DAY IS MISSING */

ELSE IF ASTDTF EQ 'D' THEN DO;

/* IF AESTDTC MONTH = TRTSTDT MONTH */

IF AES_YEAR EQ TRTS_YEAR  AND AES_MONTH EQ TRTS_MONTH THEN ASTDT=TRTSTDT;

/* IF (AESTDTC MONTH = TRTSTDT MONTH AESTDTC YEAR = TRTSTDT YEAR) OR (AESTDTC YEAR < TRTSTDT YEAR) */

ELSE IF (AES_YEAR EQ TRTS_YEAR AND AES_MONTH LT TRTS_MONTH) OR (AES_YEAR LT TRTS_YEAR)  THEN 
ASTDT=INPUT(CATX('-',STRIP(AES_YEAR),STRIP(AES_MONTH),'01'),IS8601DA.);

/* IF (AESTDTC MONTH >= TRTSTDT MONTH AESTDTC YEAR = TRTSTDT YEAR) OR (AESTDTC YEAR > TRTSTDT YEAR) */

ELSE IF (AES_YEAR EQ TRTS_YEAR AND AES_MONTH GT TRTS_MONTH) OR (AES_YEAR GT TRTS_YEAR)  THEN 
ASTDT=INTNX('MONTH',INPUT(AESTDTC,ANYDTDTE7.),0,'E');

END;

/* END DATE NUMERIC */

IF LENGTH(AEENDTC) GE 10 THEN AENDT=INPUT(AEENDTC,??IS8601DA.);

/* STUDY START DAY */

if ASTDT >= TRTSDT THEN  ASTDY= ASTDT - TRTSDT + 1 ;
else  ASTDY= (ASTDT - TRTSDT) ;

/* STUDY END DAY */

if AENDT >= TRTSDT THEN AENDY= AENDT - TRTSDT + 1 ;
else AENDY =  AENDT - TRTSDT ;

/* Treatment Emergent FLAG */

IF TRTSDT <= ASTDT <= TRTEDT + 28 then TRTEMFL='Y';
else TRTEMFL='N';

/* IF TRTSDT LE ASTDT AND ASTDT LE TRTEDT + 28 then TRTEMFL='Y'; */
/* else TRTEMFL='N'; */

 If ASTDT > TRTEDT > . then FUPFL='Y';
 else FUPFL='N';

FORMAT ASTDT AENDT DATE11.;

RUN;


PROC SORT DATA=ADAE1;
BY USUBJID AETERM AEDECOD ASTDT AENDT;
RUN;

%LET KEEPVAR=STUDYID USUBJID SUBJID SITEID ACOUNTRY ASEX ASEXN TRTP TRTPN TRTA TRTAN SCRNFL SCRNFN ENRLFL ENRLFN ITTFL ITTFN SAFFL SAFFN PKFL 
PKFN AESPID AETERM AEDECOD ADECOD AEBODSYS AEBDSYCD AELLT AELLTCD AEPTCD AEHLT AEHLTCD AEHLGT AEHLGTCD AESOC AESOCCD AESTDTC ASTDT ASTDTF 
AEENDTC AENDT ASTDY AENDY TRTEMFL AEACN AESHOSP AECONTRT AEREL AREL AEOUT AEENRF ASEV ASEVN AETOXGR AEDLTTOX AECMEDID FUPFL
;

DATA ADAM.ADAE(LABEL=Adverse Event Analysis Dataset);
attrib
STUDYID label = "Study Identifier" length = $20 
USUBJID label = "Unique Subject Identifier" length = $40 
SUBJID label = "Subject Identifier for the Study" length = $20 
SITEID label = "Study Site Identifier" length = $10 
ACOUNTRY label="Analysis Country" 
ASEX label="Analysis Sex" 
ASEXN label="Analysis Sex (N)" length=8.
TRTP label="Planned Treatment" length=$40.
TRTPN label="Planned Treatment (N)" length=8.
TRTA label="Actual Treatment" length=$40.
TRTAN label="Actual Treatment (N)" length=8.
SCRNFL label="Screened Flag" length=$1.
SCRNFN label="Screened Flag (N)" length=8.
ENRLFL label="Enrolled Population Flag" length=$1.
ENRLFN label="Enrolled Population Flag (N)" length=8.
ITTFL label="Intent to treat Population Flag" length=$1.
ITTFN label="Intent to treat Population Flag (N)" length=8.
SAFFL label="Safety Population Flag" length=$1.
SAFFN label="Safety Population Flag (N)" length=8.
PKFL label="Pharmacokinetic Population Flag" length=$1.
PKFN label="Pharmacokinetic Population Flag (N)" length=8.
AESPID label="Sponsor-Defined Identifier"  length=$8.
AETERM label = "Reported Term for the Adverse Event" length = $200.
AESER label = "Serious Event" length = $2.  
AESTDTC label = "Start Date/Time of Adverse Event" length = $20. 
AEENDTC label = "End Date/Time of Adverse Event" length = $20. 
AECONTRT label="Concomitant or Additional Trtmnt Given" length=$1.
AEACN label = "Action Taken with Study Treatment" length = $50.
AEREL label = "Causality" length = $50.  
AEOUT label = "Outcome of Adverse Event" length = $200.
AESEV label ="Severity/Intensity" length=$200.
AEDECOD label = "Dictionary-Derived Term" length = $200.
ADECOD label="Analysis Dictionary-Derived Term" length=$200.
AEHLT label = "High-Level Term" length = $100. 
AELLT label = "Lowest Level Term" length = $200. 
AEHLGT label = "High-Level Group Term" length = $200.
AEBODSYS label = "Body System or Organ Class" length = $100. 
AESOC label="Primary System Organ Class" length=$100.
AELLTCD label = "Lowest Level Term Code" length = 8. 
AEPTCD label = "Preferred Term Code" length = 8. 
AEHLTCD label = "High-Level Term Code" length = 8. 
AEHLGTCD label = "High-Level Group Term Code" length = 8. 
AEBDSYCD label="Body System or Organ Class Code" length=8.
AESOCCD label="Primary System Organ Class Code" length=8.
ASTDT label="Analysis Start Date" length=8.
ASTDTF label="Analysis Start Date Imputation Flag" length=$1.
AENDT label="Analysis End Date" length=8.
ASTDY label="Analysis Start Relative Day" length=8.
AENDY label="Analysis End Relative Day" length=8.
TRTEMFL label="Treatment Emergent Analysis Flag" length=$1.
AESHOSP label="Requires or Prolongs Hospitalization" length=$1. 
AECONTRT label="Concomitant or Additional Treatment TRT Given" length=$1. 
AREL label="Analysis Causality" length=$200.
AEENRF label="End Relative to Reference Period" length=$40.
ASEV label="Analysis Severity/Intensity" length=$200.
ASEVN label="Analysis Severity/Intensity (N)" length=8.
AETOXGR label="Standard Toxicity Grade" length=$40.
AEDLTTOX label="DLT adverse event" length=$100.
AECMEDID label="Concomitant Medication ID for this AE" length=$200.
FUPFL label="Follow-up Flag" length=$1.;

RETAIN &KEEPVAR;
SET ADAE1;
KEEP &KEEPVAR;
RUN;

PROC COMPARE BASE=PRODUC.ADAE COMPARE=ADAM.ADAE LISTALL;
RUN;
















































