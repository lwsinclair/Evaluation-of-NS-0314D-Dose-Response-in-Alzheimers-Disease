************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ADLB						;
*	Program:	T88ADLB             			;
*   Date:		04-04-2024						;
*	Description: Creation of ADLB dataset       ;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname sdtm_raw "/home/u63430413/ACP-103-020/ADAM/RAW";
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

data adlb1;
MERGE ADAM.ADSL(IN=A) sdtm_raw.lb(IN=B);
IF LBTESTCD NE 'LBALL' AND LBSTAT NE 'NOT DONE';
BY USUBJID;
IF A AND B;

TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;

ADT =input(SCAN(LBDTC,1,'T'),??is8601da.);
IF LENGTH(LBDTC) GT 10 THEN  ADTM=input(LBDTC,??IS8601DT.);

ATM=TIMEPART(ADTM);

if (ADT >= TRTSDT) then ADY = ADT - TRTSDT + 1;
else ADY = ADT - TRTSDT;

AVISIT=PROPCASE(VISIT);
AVISITN=VISITNUM;

if lbstresu ne '' then param=strip(lbtest)||' ('||strip(lbstresu)||')';
else if lbstresu eq '' then param=strip(lbtest);

PARAMCD=LBTESTCD;

PARCAT1=LBCAT;
PARCAT2=LBSCAT;

AVAL=LBSTRESN;
AVALC=LBSTRESC;

ANRIND=LBNRIND;

if ANRIND ='NORMAL' THEN ANRINDN=1;
ELSE if ANRIND ='ABNORMAL' THEN ANRINDN=2;

ANRLO=LBSTNRLO;
ANRHI=LBSTNRHI;

FORMAT ADT DATE11. ADTM DATETIME16. ATM TIME5.  ;
RUN;

/* ABLFL */
proc sort data=adlb1 out=pre;
by usubjid paramcd adt adtm;
WHERE  (ADT NE . AND TRTSDT NE . and aval ne . ) AND (ADT LT TRTSDT) ;
run;

data ABLFL;
set pre;
by usubjid paramcd adt adtm;
if last.paramcd;
ABLFL='Y';
BASE=AVAL;
BASEC=AVALC;
KEEP usubjid paramcd LBSEQ ABLFL BASE BASEC ;
RUN;

PROC SORT DATA=ablfl;
BY USUBJID PARAMCD LBSEQ;
RUN;

PROC SORT DATA=adlb1;
BY USUBJID PARAMCD LBSEQ;
RUN;

/* COMBINE FOR  ABLFL  */

DATA ADLB2;
MERGE ADLB1(IN=A) ABLFL(IN=B KEEP=USUBJID PARAMCD ABLFL LBSEQ);
BY USUBJID PARAMCD LBSEQ;
IF A;
RUN;

/* COMBINE FOR BASE BASEC */

DATA ADLB3;
MERGE ADLB2(IN=A) ABLFL(IN=B KEEP=USUBJID PARAMCD BASE BASEC LBSEQ);
BY USUBJID PARAMCD;
IF A;
IF ADY >= 1 AND ABLFL EQ '' THEN DO;
CHG= AVAL - BASE;
IF CHG NE 0 AND BASE NE 0 THEN PCHG=(CHG/BASE)*100;

/* IF CHG NE 0 AND BASE NE 0 THEN PCHG=ROUND((CHG/BASE)*100,0.01); */

END; 
RUN;

/* ADDING A NEW RECORD */

PROC SORT DATA=ADLB3 OUT=MIN;
BY USUBJID PARCAT1 PARAMCD  AVAL ADT ADTM;
WHERE AVAL NE .;
RUN;

DATA ADLB4;
SET MIN;
BY USUBJID PARCAT1 PARAMCD  AVAL ADT ADTM;
IF FIRST.PARAMCD;
DTYPE= 'MIN';
AVISIT ="Minimum";
AVISITN=9999;

CALL MISSING(lborres,lbstresc,lbstresn,lborresu,lbstresu,lbstresc,ABLFL);
RUN;

DATA ADLB5;
LENGTH APHASE $50.;
SET ADLB3 ADLB4; 

if adt >=trtsdt > . then APHASE='On-Treatment';;
if . < adt < trtsdt  then APHASE='Pre-Treatment';
If ADT > TRTEDT > . then APHASE='Post-Treatment';

if ablfl='Y'  then anl01fl='Y';
else if not find(visit,'unsch','i') and avalc ne '' then anl01fl='Y';
else if dtype ne '' then anl01fl='Y';

 if ANRIND IN ('ABNORMAL' , "NORMAL") then anl02fl='Y';
 RUN;
/* SHIFT */
PROC SORT DATA=ADLB5;
BY USUBJID PARAMCD ;
RUN;

DATA ADLB6;
SET ADLB5;
BY USUBJID PARAMCD ;
RETAIN BIND;
IF ABLFL='Y' THEN BIND=ANRIND;

IF PARCAT1='URINALYSIS' AND ADY GE 1 THEN DO;
/* BIND=ANRIND */
IF BIND=ANRIND THEN DO; SHIFT1='To No Change';SHIFT1N=2;END;
/* BIND NE ANRIND */
ELSE IF BIND NE ANRIND THEN DO;
IF ANRIND='ABNORMAL' THEN DO;SHIFT1='To Abnormal';SHIFT1N=3;END;
IF ANRIND='NORMAL' THEN DO;SHIFT1='To Normal';SHIFT1N=1;END;
END;
END;
RUN;

PROC SORT DATA=ADLB6;
BY  USUBJID PARCAT1 PARAMCD AVISITN  AVISIT ADT AdTM ;
RUN;

%LET KEEPVAR=STUDYID USUBJID SUBJID SITEID ACOUNTRY ASEX ASEXN TRTP TRTPN TRTA TRTAN SCRNFL SCRNFN ENRLFL ENRLFN ITTFL ITTFN
SAFFL SAFFN PKFL PKFN ADT ADTM ATM ADY VISIT VISITNUM AVISIT AVISITN PARAM PARAMCD PARCAT1 PARCAT2 AVAL AVALC DTYPE ABLFL
BASE BASEC CHG ANRIND ANRINDN ANRLO ANRHI EPOCH LBDTC LBSEQ LBORRES LBORRESU LBSTRESN LBSTRESU LBSTRESC LBSTAT LBNAM LBSPEC
LBNRIND LBSTNRLO LBSTNRHI LBORNRLO LBORNRHI SHIFT1 SHIFT1N APHASE ANL01FL ANL02FL
;

DATA ADAM.ADLB;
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
CHGCAT2 LABEL="Parameter Category 2" LENGTH=$50.
CHGCA1N label="Change from Baseline Category 1 (N)" length=8.
PCHG label="Percentage Change from Baseline" length=8.
CHG label="Change from Baseline" length=8. 
ANRIND LABEL="Analysis Reference Range Indicator" length=$40.
ANRINDN label="Analysis Reference Range Indicator (N)" length=8.
ANRLO label="Analysis Normal Range Lower Limit" length=8.
ANRHI label="Analysis Normal Range Upper Limit" length=8.
LBSEQ label = "Sequence Number" length = 8.
LBSPID LABEL= "Sponsor-Defined Identifier" LENGTH=$10.
LBTESTCD LABEL="Lab Test or Examination Short Name" LENGTH=$200.
LBTEST LABEL="Lab Test or Examination Name" LENGTH=$200.
LBCAT LABEL="Category for Lab Test" LENGTH=$200.
LBORRES LABEL="Result or Finding in Original Units" 
LBORRESU LABEL="Original Units" LENGTH=$10.
LBORNRLO LABEL="Reference Range Lower Limit in Orig Unit" LENGTH=$10.
LBORNRHI LABEL="Reference Range Upper Limit in Orig Unit" length=$10.
LBSTRESC label="Character Result/Finding in Std Forma" 
LBSTRESU label="Standard Units" length=$10.
LBSTRESN label="Numeric Result/Finding in Standard Units" length=8.
LBSTNRLO label="Reference Range Lower Limit-Std Units" length=8.
LBSTNRHI label="Reference Range Upper Limit-Std Units" length=8.
LBNRIND label="Reference Range Indicator" length=$10.
LBSTAT label="Completion Status" length=$10.
LBBLFL label="Baseline Flag" length= $2.
VISITNUM label="Visit Number" length=8.
VISIT label="Visit Name" length=$50.
EPOCH label="Epoch" length=$50.
LBDTC label="Date/Time of Specimen Collection" 
SHIFT1 label="Shift 01" length=$40.
SHIFT1N label="Shift 01 (N)" length=8.
APHASE label="Analysis Phase" 
ANL01FL label="Analysis Record Flag 01" length=$1.
ANL02FL label="Analysis Record Flag 02" length=$1.
;


RETAIN &KEEPVAR;
SET ADLB6;
KEEP &KEEPVAR;
RUN;

PROC SORT DATA=PRODUC.ADLB OUT=PR_ADLB;
BY USUBJID PARCAT1 PARAMCD AVISITN  AVISIT ADT AdTM;
RUN;

PROC COMPARE BASE=PR_ADLB COMPARE=adam.adlb LISTALL;
RUN;

