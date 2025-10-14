************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ADAE						;
*	Program:	T88ADEG             			;
*   Date:		01-04-2024						;
*	Description: Creation of ADEG dataset       ;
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

data suppeg1;
set sdtm_raw.suppeg;
/* WHERE QNAM IN ('EGCLSIG','RHYOTH'); */
EGSEQ=input(IDVARVAL,best.);
run;

PROC SORT DATA=suppeg1;
by USUBJID EGSEQ;
RUN;

proc transpose data=suppeg1 out=suppeg2 (drop=_: );
by USUBJID EGSEQ;
ID QNAM;
VAR QVAL;
RUN;

/* eg +suppeg */
DATA EG_SUPPEG;
length EGCLSIG $200.;
MERGE sdtm_raw.EG (IN=A) suppeg2(IN=B);
BY USUBJID egseq ;
IF A;
IF EGTEST NE 'EGALL' AND EGSTAT NE 'NOT DONE' ;
RUN;

/* MERGE WITH ADSL  */

DATA ADEG1;
length AVALCAT1  $40. AVISIT $200.;
MERGE ADAM.ADSL(IN=A) EG_SUPPEG(IN=B);
BY USUBJID ;
IF A AND B;

TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;

ADT=INPUT(SCAN(EGDTC,1,'T'),??IS8601DA.);

IF LENGTH(EGDTC) GT 10 THEN ADTM=INPUT(EGDTC,??IS8601DT.);

FORMAT ADT DATE11. ADTM DATETIME16.;

if (ADT >= TRTSDT) then ADY = ADT - TRTSDT + 1;
else ADY = ADT - TRTSDT;

ATPT=PROPCASE(EGTPT);
AVISIT=PROPCASE(VISIT);
AVISITN=VISITNUM;
ATPTN=EGTPTNUM;

PARCAT1=EGCAT;


if egstresu ne '' then param=strip(egtest)||' ('||strip(egstresu)||')';
else if egstresu eq '' then param=strip(egtest);

PARAMCD=EGTESTCD;
AVAL=EGSTRESN;

AVALC=EGSTRESC;

  if 50<=AVAL<100 then do; AVALCAT1=">=50, <100"; AVALCA1N=1; end;
  if 100<=AVAL<200 then do; AVALCAT1=">=100, <200"; AVALCA1N=2; end;
  if 200<=AVAL<300 then do; AVALCAT1=">=200, <300"; AVALCA1N=3; end;
  if 300<=AVAL<400 then do; AVALCAT1=">=300, <400"; AVALCA1N=4; end;
  if AVAL>=400 then do; AVALCAT1=">400"; AVALCA1N=5; end;

RUN;

/* ABLFL VARIABLE */
/* EGTESTCD="HR" AND USUBJID="AB-5365-101-001-1001" */
PROC SORT DATA=adeg1 OUT=PRE_T;
BY USUBJID PARAMCD ADT ADTM;
WHERE (ADT NE . AND AVAL NE . AND TRTSDT NE .) AND (adt < trtsdt ) or (adt = trtsdt and egtpt = 'PRE-DOSE');
RUN;  

DATA ABLFL;
SET PRE_T;
BY USUBJID PARAMCD ADT ADTM;
IF LAST.PARAMCD;
ABLFL='Y';
BASE=AVAL;
BASEC=AVALC;
keep USUBJID ABLFL BASE BASEC EGSEQ PARAMCD ;
RUN;

PROC SORT DATA=adeg1;
BY USUBJID PARAMCD EGSEQ;
RUN;

DATA ADEG2;
MERGE adeg1(IN=A) ABLFL(IN=B KEEP=USUBJID PARAMCD EGSEQ ABLFL);
BY USUBJID PARAMCD EGSEQ;
IF A;
RUN;

DATA ADEG3;
length CHGCAT1 $50.;
MERGE adeg2(IN=A) ABLFL(IN=B KEEP=USUBJID PARAMCD BASE BASEC);
BY USUBJID PARAMCD;
IF A;

IF ADY => 1 AND ABLFL NE 'Y' THEN DO;
CHG=AVAL - BASE;
IF CHG NE 0 AND AVAL NE 0 THEN PCHG=(CHG/BASE)*100; END;

  if 1<=chg<20 then do; CHGCAT1=">=1, <20"; CHGCA1N=1; END;
  if 20<=chg<40 then do; CHGCAT1=">=20, <40"; CHGCA1N=2; END;
  if 40<=chg<90 then do; CHGCAT1=">=40, <90"; CHGCA1N=3; END;
  if 90<=chg<180 then do; CHGCAT1=">=90, <180"; CHGCA1N=4;END;
  if chg>=180 then do; CHGCAT1=">180"; CHGCA1N=5; END;
RUN;

/* WOCF--ADD A NEW RECORD */

proc sort data=ADEG3 out=wocf;
by usubjid paramcd aval adt adtm;
run;

data ADEG4;
set wocf;
where aval ne .;
by usubjid paramcd aval adt adtm;
if last.paramcd;

AVISIT='Worst Case';
AVISITN=9999;
DTYPE= 'WOCF';
call missing( egorres,egstresc,egstresn,egorresu,egstresu,egstresc,ABLFL);
run;

data adeg5;
LENGTH APHASE $40.;
set adeg3 adeg4;

  if adt >=trtsdt > . then APHASE='On-Treatment';;
  if . < adt < trtsdt  then APHASE='Pre-Treatment';
  If ADT > TRTEDT > . then APHASE='Post-Treatment';
  
 if NOT find(avisit,'unsche','i') or avalc ne '' and dtype ne '' then  anl01fl='Y';

 else anl01fl='';
   
 if avalc = 'ABNORMAL' then ANL02FL='Y';
 else ANL02FL='';

run;

proc sort data=adeg5;
by USUBJID PARAMCD AVISITN AVISIT adt;
run;

%let keepvar=STUDYID USUBJID SUBJID SITEID ACOUNTRY ASEX ASEXN TRTP TRTPN TRTA TRTAN SCRNFL SCRNFN ENRLFL ENRLFN 
ITTFL ITTFN SAFFL SAFFN PKFL PKFN EGDTC ADT ADTM ADY VISIT VISITNUM AVISIT AVISITN ATPT PARCAT1 ATPTN PARAM PARAMCD
AVAL AVALCAT1 AVALCA1N AVALC DTYPE ABLFL BASE BASEC CHGCAT1 CHGCA1N PCHG CHG EGSEQ EGSPID EGTESTCD EGTEST EGCAT 
EGSTAT EPOCH EGORRES EGORRESU EGSTRESC EGSTRESN EGSTRESU EGCLSIG RHYOTH APHASE ANL01FL ANL02FL;


data adam.adeg;
attrib 
STUDYID label = "Study Identifier" length = $20. 
USUBJID label = "Unique Subject Identifier" length = $40. 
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
EGDTC label="Date/Time of Measurements" length=$20.
ADT label="Analysis Date" length=8.
ADTM label="Analysis Date/Time" length=8.
ADY label="Analysis Relative Day" length=8.
VISIT label="Visit Name" length=$50.
VISITNUM label="Visit Number" length=8.
AVISIT label="Analysis Visit" length=$200.
AVISITN label="Analysis Visit (N)" length=8.
ATPT label="Analysis Timepoint" length=$40.
PARCAT1 label="Parameter Category 1" length=$40.
ATPTN label="Analysis Timepoint (N)" length=8.
PARAM label="Parameter" length=$200.
PARAMCD label="Parameter Code" length=$8.
AVAL label="Analysis Value" length=8.
AVALCAT1 label="Analysis Value Category" length=$40.
AVALCA1N label="Analysis Value Category (N)" length=8.
AVALC label="Analysis Value (C)" length=$200.
DTYPE label="Derivation Type" length=$8.
ABLFL label="Baseline Record Flag" length=$1.
BASE label="Baseline Value" length=8.
BASEC label="Baseline Value (C)" length=$200.
CHGCAT1 label="Change from Baseline Category 1" length=$50.
CHGCA1N label="Change from Baseline Category 1 (N)" length=8.
PCHG label="Percentage Change from Baseline" length=8.
CHG label="Change from Baseline" length=8.
EGSEQ label = "Sequence Number" length = 8.
EGTEST label="Vital Signs Test Name" length=$200.
EGORRES label="Result or Finding in Original Units" length=$200.
EGORRESU label="Original Units" length=$200.
EGTESTCD label="Vital Signs Test Short Name" length=$200.
EGSTRESC label="Character Result/Finding in Std Format" length=$200.
EGSTRESN label="Numeric Result/Finding in Standard Units" length=8.
EGSTRESU label="Standard Units" length=$200.
EGBLFL label="Baseline Flag" length=$5.
EGSPID label="Sponsor-Defined Identifier" length=$30.
EGCAT label="Category for ECG" length=$40.
EGSTAT label="Completion Status" length=$8.
EPOCH label="Epoch" length=$20.
EGCLSIG label="Clinical Significance ECG findings" length=$200.
RHYOTH label="Specify Other Rhythm" length=$200.
APHASE label="Analysis Phase" length=$40.
ANL01FL label="Analysis Record Flag 01" length=$1.
ANL02FL label="Analysis Record Flag 02" length=$1.
;
retain &keepvar;
set adeg5;
keep &keepvar;
run;

proc compare base=produc.adeg compare=adam.adeg listall;
run;











