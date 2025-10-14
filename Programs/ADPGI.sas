************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ADPGI						;
*	Program:	T88ADPGI             			;
*   Date:		08-04-2024						;
*	Description: Creation of ADPGI dataset      ;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname sdtm_raw "/home/u63430413/ACP-103-020/ADAM/RAW";
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

data pgi1;
length usubjid studyid $40.; 
merge sdtm_raw.pg(in=a) adam.adsl(in=b);
by usubjid;
if a and b;

TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;

if pgdtc ne '' and length(pgdtc) > 10 then ADTM=input(pgdtc,??is8601dt.);
adt=input(scan(pgdtc,1,'T'),??is8601da.);


if (ADT >= TRTSDT) then ADY = ADT - TRTSDT + 1;
else ADY = ADT - TRTSDT;

AVISIT=propcase(visit);
AVISITN=VISITNUM;

ATPT=propcase(pgtpt);
ATPTN=PGTPTNUM;

if egstresu ne '' then param=strip(PGtest)||' ('||strip(Pgstresu)||')';
else if PGstresu eq '' then param=strip(pgtest);

PARAMCD=PGTESTCD;
AVAL=PGSTRESN;
AVALC=PGSTRESC;

format ADTM datetime16. adt date11.;
run;

proc sql;
create table pgi2 as 
select distinct usubjid,avg(aval) as aval,'Average' as Avisit length=8 ,'Summary' as DTYPE length 8,
param,paramcd,pgtest,pgtestcd,9998 as avisitn
from pgi1
group by usubjid;
quit;


DATA pgi3;
MERGE pgi2(IN=A) ADAM.ADSL(IN=B KEEP=STUDYID SUBJID USUBJID SITEID ACOUNTRY ASEX ASEXN TRT01P: TRT01A: SCRNFN ENRLFL ENRLFN ITTFL ITTFN SAFFL SAFFN PKFL PKFN
TRTSDT TRTEDT);
BY USUBJID;
TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;
RUN;


/* WOCF--ADD A NEW RECORD */

proc sort data=pgi1 out=wocf;
by usubjid paramcd aval adt adtm atpt;
where int(avisitn)=avisitn and aval ne .;
run;

data pgi4;
set wocf;

by usubjid paramcd aval adt adtm atpt;
if last.paramcd;

AVISIT='Worst Case';
AVISITN=9999;
DTYPE= 'WOCF';
call missing( pgorres,pgstresc,pgstresn);
run;

data pgi5;
set pgi1 pgi3 pgi4;
run;

/* blfl */

PROC SORT DATA=pgi5 OUT=PRE_T;
BY USUBJID PARAMCD ADT ADTM atptn;
WHERE (ADT NE . AND AVAL NE . AND TRTSDT NE .) AND (adt < trtsdt ) or (adt = trtsdt and pgtpt = 'PRE-DOSE');
RUN;  

DATA ABLFL;
SET PRE_T;
BY USUBJID PARAMCD ADT ADTM atptn;
IF LAST.PARAMCD;
ABLFL='Y';
BASE=AVAL;
BASEC=AVALC;
keep USUBJID ABLFL BASE BASEC pGSEQ PARAMCD ;
RUN;

PROC SORT DATA=pgi5;
BY USUBJID PARAMCD pGSEQ;
RUN;

DATA pgi6;
MERGE pgi5(IN=A) ABLFL(IN=B KEEP=USUBJID PARAMCD pGSEQ ABLFL);
BY USUBJID PARAMCD pGSEQ;
IF A;
RUN;

DATA pgi7;
MERGE pgi6(IN=A) ABLFL(IN=B KEEP=USUBJID PARAMCD BASE BASEC);
BY USUBJID PARAMCD;
IF A;

IF ADY => 1 AND ABLFL NE 'Y' THEN DO;
CHG=AVAL - BASE;
IF CHG NE 0 AND AVAL NE 0 THEN PCHG=(CHG/BASE)*100; END;

RUN;

data pgi8;
set pgi7;

if ablfl='Y'  then anl01fl='Y';
else if not find(visit,'unsch','i') then anl01fl='Y';
else if dtype ne '' then anl01fl='Y';

run;

proc sort data=pgi8;
by usubjid  paramcd param avisitn avisit adt ;
run;

%let keepvar=STUDYID USUBJID SUBJID SITEID ACOUNTRY ASEX ASEXN TRTP TRTPN TRTA TRTAN SCRNFL SCRNFN ENRLFL
ENRLFN ITTFL ITTFN SAFFL SAFFN PKFL PKFN PGDTC ADT ADTM ADY VISIT VISITNUM AVISIT AVISITN ATPT ATPTN PARAM
PARAMCD AVAL DTYPE ABLFL BASE CHG PCHG PGSEQ PGSPID PGTESTCD PGTEST EPOCH PGORRES PGSTRESC PGSTRESN ANL01FL
;

data adam.adpgi;
attrib
STUDYID label = "Study Identifier" length = $40
USUBJID label = "Unique Subject Identifier" length = $40 
SUBJID label = "Subject Identifier for the Study" length = $20 
SITEID label = "Study Site Identifier" length = $10 
ACOUNTRY label="Analysis Country"
ASEX label="Analysis Sex" 
ASEXN label="Analysis Sex (N)" length=8.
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
TRTEDT label="Date of Last Exposure to Treatment " length=8.
TRTEDTM label="Datetime of Last Exposure to Treatment" length=8.
TRTDY label="Treatment Duration" length=8.
VISITNUM label="Visit Number" length=8.
VISIT label="Visit Name" length=$50.
EPOCH label="Epoch" length=$50.
ANL01FL label="Analysis Record Flag 01" length=$1.
DTYPE label="Derivation Type" length=$8.
ABLFL label="Baseline Record Flag" length=$1.
BASE label="Baseline Value" length=8.
BASEC label="Baseline Value (C)" length=$200.
VISIT label="Visit Name" length=$50.
VISITNUM label="Visit Number" length=8.
AVISIT label="Analysis Visit" length=$200.
AVISITN label="Analysis Visit (N)" length=8.
ATPT label="Analysis Timepoint" length=$40.
ATPTN label="Analysis Timepoint (N)" length=8.
PARAM label="Parameter" length=$200.
PARAMCD label="Parameter Code" length=$8.
AVAL label="Analysis Value" length=8.;
retain &keepvar;
set pgi8;
keep &keepvar;
run;

proc compare base=produc.adpgi compare=adam.adpgi listall;
run;



