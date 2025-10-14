************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	   Q103SE               		;
*   Date:		29Feb2024						;
*	Description: Creation of SE dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;

libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

DATA EX1;
length USUBJID $40.;
SET RAW.drug;

STUDYID= "ACP-103-020";
DOMAIN="EX";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

EXTRT = TRTMNT;
EXDOSE = TRTDOS;
EXDOSU = TRTDOSU;
EXDOSFRM ="TABLET";

EXSTDTC = PUT(DOSEDTN,is8601da.);
EXENDTC=put(LSTDODTN,is8601da.);

keep STUDYID DOMAIN USUBJID EXTRT EXDOSE EXDOSU EXDOSFRM EXSTDTC EXENDTC;

run;

/* study day concept */
data dm;
set sdtm.dm;
keep USUBJID RFSTDTC;
run;

proc sort data=ex1;
by  USUBJID EXTRT EXSTDTC;
run;

data ex1_dm;
merge ex1 (in=a) dm(in=b);
if a and b;
by USUBJID;

RFSTDT1 =input(RFSTDTC,is8601da.);
EXSTDT1 =input(EXSTDTC,is8601da.);
EXENDT1 =input(EXENDTC,is8601da.);

if EXSTDT1 ge RFSTDT1 then EXSTDY=EXSTDT1-RFSTDT1+1;
else EXSTDY=EXSTDT1-RFSTDT1;

if EXENDT1 ge RFSTDT1 then EXENDY=EXENDT1-RFSTDT1+1;
else EXENDY=EXENDT1-RFSTDT1;

run;

proc sort data=ex1_dm;
by USUBJID EXTRT EXSTDTC;
run;

%let keepvar=STUDYID DOMAIN USUBJID EXSEQ EXTRT EXDOSE EXDOSU EXDOSFRM EXSTDTC EXENDTC EXSTDY EXENDY;

data sdtm.ex(label="Exposure");
retain &keepvar;

attrib
STUDYID label = "Study Identifier" length = $20. 
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
EXSEQ label = "Sequence Number" length = 8. 
EXTRT label = "Name of Treatment" length = $100.
EXDOSE label = "Dose" length = 8.
EXDOSU label = "Dose Units" length = $40. 
EXDOSFRM label = "Dose Form" length = $20. 
EXSTDTC label = "Start Date/Time of Treatment" length = $40. 
EXENDTC label = "End Date/Time of Treatment" length = $40. 
EXSTDY label= "Study Day of Start of Treatment" length=8.
EXENDY label="Study Day of End of Treatment" length=8.
;
set ex1_dm;
by USUBJID EXTRT EXSTDTC;
if first.USUBJID then EXSEQ =1;
else EXSEQ+1;

keep &keepvar;
run;

proc compare base=produc.ex compare=sdtm.ex listall;
run;












