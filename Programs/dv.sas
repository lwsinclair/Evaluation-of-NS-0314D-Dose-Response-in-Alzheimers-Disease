************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103DV              			;
*   Date:		17MAR2024						;
*	Description: Creation of DV  dataset        ;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

/* demog raw dataset  */

data DV1;
length  USUBJID $40. ;
set raw.DV(RENAME=(DVTERM=DVTERM1 ));

STUDYID= "ACP-103-020";
DOMAIN="DV";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

DVTERM=upcase(DVTERM1);
DVDECOD=DVTERM;

IF DVSTDDT NE '' THEN DVSTDTC=PUT(INPUT(DVSTDDT,DATE11.),IS8601DA.);
IF DVSTDDT NE '' THEN DVENDTC=PUT(INPUT(DVSTDDT,DATE11.),IS8601DA.);

KEEP STUDYID DOMAIN USUBJID DVTERM DVDECOD DVSTDTC DVENDTC ;

RUN;


data dm;
set sdtm.dm;
keep USUBJID RFSTDTC;
run;

proc sort data=DV1;
by  STUDYID USUBJID DVTERM DVSTDTC;
run;

data DV_dm;
merge DV1 (in=a) dm(in=b);
if a and b;
by USUBJID;

RFSTDT1 =input(RFSTDTC,is8601da.);
DVSTDT1 =input(DVSTDTC,is8601da.);
DVENDT1 =input(DVENDTC,is8601da.);

if DVSTDT1 ge RFSTDT1 then DVSTDY=DVSTDT1-RFSTDT1+1;
else DVSTDY=DVSTDT1-RFSTDT1;

if DVENDT1 ge RFSTDT1 then DVENDY=DVENDT1-RFSTDT1+1;
else DVENDY=DVENDT1-RFSTDT1;

run;

proc sort data=DV_dm ;
by STUDYID USUBJID DVTERM DVSTDTC;
run;

data FINAL;
set DV_dm ;
by STUDYID USUBJID DVTERM DVSTDTC;
if first.USUBJID then DVSEQ=1;
else DVSEQ+1;
run;

%let keepvar=STUDYID DOMAIN USUBJID DVSEQ DVTERM DVDECOD DVSTDTC DVENDTC DVSTDY DVENDY;

data sdtm.dv(label="Protocol Deviations");
retain &keepvar;
attrib 
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
DVSEQ label = "Sequence Number" length = 8.
DVTERM label="Protocol Deviation Term" length=$200.
DVDECOD label="Protocol Deviation Coded Term" length=$200.
DVSTDTC label="Start Date/Time of Deviation" length=$200.
DVENDTC label="End Date/Time of Deviation" length=$200.
DVSTDY label="Study Day of Start of Deviation" length=8.
DVENDY label="Study Day of End of Deviation" length=8.;

set FINAL;
keep &keepvar;
run;


proc compare base=produc.dv compare=sdtm.dv listall;
run;











