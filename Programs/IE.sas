************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103IE							;
*   Date:		17MAR2024						;
*	Description: Creation of IE dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

data IC1;
length USUBJID $40. IETEST $200. ;
set raw.IC;

STUDYID= "ACP-103-020";
DOMAIN="IE";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

if find(VSTDT,'Screening','i') then do; visit ='Screening'; visitnum=10;end;
if find(VSTDT,'Day 1','i') then do; visit= 'Day 1'; visitnum=15;end;
if find(VSTDT,'Day 15','i') then do; visit ='Day 15'; visitnum=25;end;
if find(VSTDT,'Day 29','i') then do; visit ='Day 29'; visitnum=35;end;
if find(VSTDT,'Day 43','i') then do; visit ='Day 43'; visitnum=45;end;
if find(VSTDT,'Follow-Up','i') then do; visit ='Follow-Up'; visitnum="55";end;
if find(VSTDT,'Unscheduled','i') then do; visit ='Unscheduled';end;

if VISITDT ne '' then IEDTC= put(input(VISITDT,date11.),is8601da.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH=""; 

/* IC raw data */

if IESEQ=1 then do;
IETESTCD="INCL01";
IETEST="Male or female of  >=40 yrs of age with a clinical diagnosis of idiopathic PD with minimum duration of 1 year, presence of 3  rest tremor, rigidity, bradikinesia and/ or akinesia, postural and gait";
IEORRES="N";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=2 then do;
IETESTCD="INCL02";
IETEST="Female subjects must be of non-child bearing potential or must agree to use a clinically acceptable method of contraception";
IEORRES="N";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=3 then do;
IETESTCD="INCL03";
IETEST="Subject must have psychotic symptoms that developed after the diagnosis of PD was established";
IEORRES="N";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=4 then do;
IETESTCD="INCL04";
IETEST="Psychotic symptoms must have been present for at least one month and the subject must have actively experienced psychotic symptoms each week during the month prior to the Screening visit";
IEORRES="N";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=5 then do;
IETESTCD="INCL05";
IETEST="Symptoms sever enough to warrant treatment with an antipsychotic agent; documented at screening by items A and B of the NPI, score >=4 on either the Hallucinations or Delusions scales or a score >=6";
IEORRES="N";
IESTRESC=IEORRES;
OUTPUT;
END;

KEEP STUDYID DOMAIN USUBJID IETESTCD IETEST IECAT IEORRES IESTRESC VISIT VISITNUM EPOCH;

RUN;

data EC1;
length USUBJID $40. IETEST $200. ;
set raw.EC;

STUDYID= "ACP-103-020";
DOMAIN="IE";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

if find(VSTDT,'Screening','i') then do; visit ='Screening'; visitnum=10;end;
if find(VSTDT,'Day 1','i') then do; visit= 'Day 1'; visitnum=15;end;
if find(VSTDT,'Day 15','i') then do; visit ='Day 15'; visitnum=25;end;
if find(VSTDT,'Day 29','i') then do; visit ='Day 29'; visitnum=35;end;
if find(VSTDT,'Day 43','i') then do; visit ='Day 43'; visitnum=45;end;
if find(VSTDT,'Follow-Up','i') then do; visit ='Follow-Up'; visitnum="55";end;
if find(VSTDT,'Unscheduled','i') then do; visit ='Unscheduled';end;

if VISITDT ne '' then IEDTC= put(input(VISITDT,date11.),is8601da.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH=""; 

/* EC raw data */

if IESEQ=1 then do;
IETESTCD="EXCL01";
IETEST="Subject with Psychotic symptoms";
IEORRES="Y";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=2 then do;
IETESTCD="EXCL02";
IETEST="Subject has a history of significant psychotic disorders";
IEORRES="Y";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=3 then do;
IETESTCD="EXCL03";
IETEST="Subject has atypical parkinsonism";
IEORRES="Y";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=4 then do;
IETESTCD="EXCL04";
IETEST="Subject has received previous ablative stereotaxic surgery";
IEORRES="Y";
IESTRESC=IEORRES;
OUTPUT;
END;

if IESEQ=5 then do;
IETESTCD="EXCL05";
IETEST="Subject had dementia prior to or concomitantly with the diagnoisis of Parkinson's disease";
IEORRES="Y";
IESTRESC=IEORRES;
OUTPUT;
END;

KEEP STUDYID DOMAIN USUBJID IETESTCD IETEST IECAT IEORRES IESTRESC VISIT VISITNUM EPOCH;

RUN;

data all;
set ic1 ec1;
run;

proc sort data=all;
by STUDYID USUBJID IETESTCD;
run;

%let keepvar=STUDYID DOMAIN USUBJID IESEQ IETESTCD IETEST IECAT IEORRES IESTRESC VISIT VISITNUM EPOCH;

data sdtm.IE(label=" Inclusion/Exclusion Criteria Not Met");
retain &keepvar;
attrib
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
IESEQ label = "Sequence Number" length = 8.
IETESTCD label="Inclusion/Exclusion Criterion Short Name" length=$200.
IETEST label="Inclusion/Exclusion Criterion Name" length=$200.
IECAT label="Inclusion/Exclusion Category" length=$20.
IEORRES label="I/E Criterion Original Result" length=$1.
IESTRESC label="I/E Criterion Result in Std Format" length=$1.
VISIT label="Visit Name" length=$200.
VISITNUM  label="Visit Number" length=8.
EPOCH label="EPOCH" length=$200.
;
set all;
by STUDYID USUBJID IETESTCD;
if first.USUBJID then IESEQ=1;
ELSE IESEQ+1;
keep &keepvar;
run;

proc compare base=produc.ie compare=sdtm.IE listall;
run;
