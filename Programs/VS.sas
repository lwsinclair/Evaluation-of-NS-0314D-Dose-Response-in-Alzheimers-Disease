************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103VS							;
*   Date:		17MAR2024						;
*	Description: Creation of VS dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

data VS1;
length USUBJID $40. VSTEST VSTESTCD VSORRES  VSORRESU $100. VSPOS $50.;
set raw.VS;

STUDYID= "ACP-103-020";
DOMAIN="VS";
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

if VISITDT ne '' then VSDTC= put(input(VISITDT,date11.),is8601da.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH="";  

/* SYSBP */

IF SYSBP NE '' THEN DO;
VSTEST="Systolic Blood Pressure" ;
VSTESTCD="SYSBP";
VSORRES=STRIP(PUT(SYSBP,??BEST.));
VSORRESU="mmHg";

if VSEVAL="5 Minute Supine" then VSPOS="Supine";
if VSEVAL="1 Minute Standing" then VSPOS="Standing";

if VSEVAL="5 Minute Supine" then VSTPT="5 min post";  
if VSEVAL="1 Minute Standing" then VSTPT="1 min post";

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,??best.);
VSSTRESU=VSORRESU;

OUTPUT;
END;

/* DIABP */

IF DIABP NE '' THEN DO;
VSTEST="Diastolic Blood Pressure" ;
VSTESTCD="DIABP";
VSORRES=strip(PUT(DIABP,??BEST.));
VSORRESU="mmHg";

if VSEVAL="5 Minute Supine" then VSPOS="Supine";
if VSEVEL="1 Minute Standing" then VSPOS="Standing";

if VSEVAL="5 Minute Supine" then VSTPT="5 min post";  
if VSEVEL="1 Minute Standing" then VSTPT="1 min post";

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,??best.);
VSSTRESU=VSORRESU;

OUTPUT;
END;

/* PULSE */

IF PULSE NE '' THEN DO;
VSTEST="Pulse Rate" ;
VSTESTCD="PULSE";
VSORRES=strip(PUT(PULSE,??BEST.));
VSORRESU="beats/minute";

if VSEVAL="5 Minute Supine" then VSPOS="Supine";
if VSEVAL="1 Minute Standing" then VSPOS="Standing";

if VSEVAL="5 Minute Supine" then VSTPT="5 min post";  
if VSEVAL="1 Minute Standing" then VSTPT="1 min post";

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,??best.);
VSSTRESU=VSORRESU;

OUTPUT;
END;

/* RESP */

IF RESP NE '' THEN DO;
VSTEST="Respiratory Rate";
VSTESTCD="RESP";
VSORRES=strip(PUT(RESP,??BEST.));
VSORRESU="breaths/minute";
VSPOS='';
VSTPT='';

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,??best.);
VSSTRESU=VSORRESU;
OUTPUT;
END;

/* TEMP */

IF TEMP NE '' THEN DO;
VSTEST="Temperature";
VSTESTCD="TEMP";
VSORRES=strip(PUT(TEMP,??BEST.));

if TEMPU=1 then VSORRESU = "F";
else if  TEMPU=2 then VSORRESU = "C";

VSPOS='';
VSTPT='';

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,??best.);
VSSTRESU=VSORRESU;
OUTPUT;
END;

/* SHT */

IF SHT NE '' THEN DO;
VSTEST="Height";
VSTESTCD="HEIGHT";
VSORRES=strip(PUT(SHT,BEST.));
VSORRESU="cm";
VSPOS='';
VSTPT='';

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,??best.);
VSSTRESU=VSORRESU;
OUTPUT;
END;

/* SWT */

IF SWT NE '' THEN DO;
VSTEST="Weight";
VSTESTCD="WEIGHT";
VSORRES=strip(PUT(SWT,??BEST.));
VSORRESU="lbs";
VSPOS='';
VSTPT='';

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,best.);
VSSTRESU=VSORRESU;
OUTPUT;
END;

/* BMI */

IF BMI NE '' THEN DO;
VSTEST="Body Mass Index";
VSTESTCD="BMI";
VSORRES=strip(PUT(BMI,??BEST.));
VSORRESU="kg/m2";
VSPOS='';
VSTPT='';

VSSTRESC=strip(VSORRES);
VSSTRESN=input(VSSTRESC,best.);
VSSTRESU=VSORRESU;
OUTPUT;
END;


KEEP STUDYID DOMAIN USUBJID VSTEST VSORRES VSORRESU VSPOS VSTPT VSTESTCD VSSTRESC VSSTRESN VSSTRESU VISIT
VISITNUM EPOCH VSDTC;
RUN;

/* STUDY DAY */
proc sort data=VS1;
by usubjid;
run;

proc sort data=sdtm.dm;
by usubjid;
run;

data VS_dm;
merge VS1(in=a) sdtm.dm(in=b keep= usubjid rfstdtc);
by usubjid;
IF A AND B;

rfstdt=input(rfstdtc,??is8601da.);
VSDT=input(VSDTC,??is8601da.);

if VSDT ge rfstdt then VSDY=VSDT-rfstdt+1;
else VSDY=VSDT-rfstdt;
run;

/* BASELINE FLAG */

DATA PRE_TRT POST_TRT;
SET VS_dm;

if VSDT ne . and rfstdt ne . and VSDT LE rfstdt THEN OUTPUT PRE_TRT;
ELSE OUTPUT POST_TRT;

RUN;

PROC SORT DATA=pre_trt;
BY USUBJID VSTESTCD VSDT;
RUN;

PROC SORT DATA=POST_TRT;
BY USUBJID VSTESTCD VSDT;
RUN;

DATA VSBLF;
SET PRE_TRT;
BY USUBJID VSTESTCD VSDT;
IF LAST.VSTESTCD THEN VSBLFL='Y';
ELSE VSBLFL='';
RUN;

DATA ALL;
SET VSBLF POST_TRT;
RUN;

proc sort data=all;
by STUDYID USUBJID VSTESTCD VISITNUM VSDTC;
run;

/* seq no  */
data final;
set all;
by STUDYID USUBJID VSTESTCD VISITNUM VSDTC;
if first.USUBJID then VSSEQ=1;
else VSSEQ+1;
run;

%let keepvar=STUDYID DOMAIN USUBJID VSSEQ VSTEST VSORRES VSORRESU VSPOS VSTPT VSTESTCD VSSTRESC 
VSSTRESN VSSTRESU VSBLFL VISIT VISITNUM EPOCH VSDTC VSDY;

data sdtm.vs(label="Vital Signs");
retain &keepvar;
attrib 
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
VSSEQ label = "Sequence Number" length = 8.
VSTEST label="Vital Signs Test Name" length=$200.
VSORRES label="Result or Finding in Original Units" length=$200.
VSORRESU label="Original Units" length=$200.
VSPOS label="Vital Signs Position of Subject" length=$200.
VSTPT label="Planned Time Point Name" length=$200.
VSTESTCD label="Vital Signs Test Short Name" length=$200.
VSSTRESC label="Character Result/Finding in Std Format" length=$200.
VSSTRESN label="Numeric Result/Finding in Standard Units" length=8.
VSSTRESU label="Standard Units" length=$200.
VSBLFL label="Baseline Flag" length=$5.
VISIT label="Visit Name" length=$200.
VISITNUM  label="Visit Number" length=8.
EPOCH label="EPOCH" length=$200.
VSDTC label="Date/Time of Measurements" length=$50.
VSDY label="Study Day of Vital Signs" length=8.
;

set final;
keep &keepvar;
run;

proc compare base=produc.vs compare=sdtm.vs listall;
run;










