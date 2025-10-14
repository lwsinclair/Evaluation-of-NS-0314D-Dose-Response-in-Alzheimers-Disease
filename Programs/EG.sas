************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103EG							;
*   Date:		17MAR2024						;
*	Description: Creation of EG dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

data EG1;
length USUBJID $40. VSTEST VSTESTCD VSORRES EGTEST visit  VSORRESU $100.;
set raw.eg;

STUDYID= "ACP-103-020";
DOMAIN="EG";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

if find(VSTDT,'Screening','i') then do; visit ='Screening'; visitnum=10;end;
else if find(VSTDT,'Day 1 - Baseline','i') then do; visit= 'Day 1'; visitnum=15;end;
else if find(VSTDT,'Day 15','i') then do; visit ='Day 15'; visitnum=25;end;
else if find(VSTDT,'Day 29','i') then do; visit ='Day 29'; visitnum=35;end;
else if find(VSTDT,'Day 43','i') then do; visit ='Day 43'; visitnum=45;end;
else if find(VSTDT,'Follow-Up','i') then do; visit ='Follow-Up'; visitnum="55";end;
ELSE VISIT=VSTDT;

if VISITDT ne '' then EGDTC= put(input(VISITDT,date11.),is8601da.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH="";  


/* HR */

if HR ne . then do;
EGTESTCD="HRMEAN";
EGTEST=strip("Summary (Mean) Heart Rate");
EGORRES=strip(put(HR,??best.));
EGORRESU="BEATS/MIN";
EGCAT="MEASUREMENT";
EGSTRESC=EGORRES;
EGSTRESN=input(EGORRES,??best.);
EGSTRESU=EGORRESU;
output;
end;

/* QT */

if QT ne . then do;
EGTESTCD="QTMEAN";
EGTEST=strip("Summary (Mean) QT Duration");
EGORRES=strip(put(QT,??best.));
EGORRESU="msec";
EGCAT="INTERVAL";
EGSTRESC=EGORRES;
EGSTRESN=input(EGORRES,??best.);
EGSTRESU=EGORRESU;
output;
end;


/* RR */

if RR ne . then do;
EGTESTCD="RRMEAN";
EGTEST=left("Summary (Mean) RR Duration");
EGORRES=strip(put(RR,??best.));
EGORRESU="msec";
EGCAT="INTERVAL";
EGSTRESC=EGORRES;
EGSTRESN=input(EGORRES,??best.);
EGSTRESU=EGORRESU;
output;
end;

/* QTCB */

if QTCB ne . then do;
EGTESTCD="QTCB";
EGTEST=left("QTcB – Bazett's Correction Formula");
EGORRES=strip(put(QTCB,??best.));
EGORRESU="msec";
EGCAT="INTERVAL";
EGSTRESC=EGORRES;
EGSTRESN=input(EGORRES,??best.);
EGSTRESU=EGORRESU;
output;
end;

/* QTCF */

if QTCF ne . then do;
EGTESTCD="QTCF";
EGTEST=strip("QTcF – Fridericia's Correction Formula");
EGORRES=strip(put(QTCF,??best.));
EGORRESU="msec";
EGCAT="INTERVAL";
EGSTRESC=EGORRES;
EGSTRESN=input(EGORRES,??best.);
EGSTRESU=EGORRESU;
output;
end;

keep STUDYID DOMAIN USUBJID EGTEST EGORRES EGORRESU  EGTESTCD EGSTRESC EGSTRESN EGSTRESU VISIT
VISITNUM EPOCH EGDTC;
run;

/* STUDY DAY */
proc sort data=EG1;
by usubjid;
run;

proc sort data=sdtm.dm;
by usubjid;
run;

data EG_dm;
merge EG1(in=a) sdtm.dm(in=b keep= usubjid rfstdtc);
by usubjid;
IF A AND B;

rfstdt=input(rfstdtc,??is8601da.);
EGDT=input(EGDTC,??is8601da.);

if EGDT ge rfstdt then EGDY=EGDT-rfstdt+1;
else EGDY=EGDT-rfstdt;
run;

/* BASELINE FLAG */

DATA PRE_TRT POST_TRT;
SET eg_dm;

IF EGDT NE . AND  rfstdt NE . AND EGDT LE rfstdt THEN OUTPUT PRE_TRT;
ELSE OUTPUT POST_TRT;

RUN;

PROC SORT DATA=pre_trt;
BY USUBJID EGTESTCD EGDT;
RUN;

PROC SORT DATA=POST_TRT;
BY USUBJID EGTESTCD EGDT;
RUN;

DATA EGBLF;
SET PRE_TRT;
BY USUBJID EGTESTCD EGDT;
IF LAST.EGTESTCD THEN EGBLFL='Y';
ELSE EGBLFL='';
RUN;

DATA ALL;
SET EGBLF POST_TRT;
RUN;

proc sort data=all;
by STUDYID USUBJID EGTESTCD VISITNUM EGDTC;
run;

/* seq no  */
data final;
set all;
by STUDYID USUBJID EGTESTCD VISITNUM EGDTC;
if first.USUBJID then EGSEQ=1;
else EGSEQ+1;
run;

%let keepvar=STUDYID DOMAIN USUBJID EGSEQ EGTEST EGORRES EGORRESU EGTESTCD EGSTRESC 
EGSTRESN EGSTRESU EGBLFL VISIT VISITNUM EPOCH EGDTC EGDY;

DATA SDTM.EG;
RETAIN &KEEPVAR;
ATTRIB
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
EGSEQ label = "Sequence Number" length = 8.
EGTEST label="Vital Signs Test Name" length=$200.
EGORRES label="Result or Finding in Original Units" length=$200.
EGORRESU label="Original Units" length=$200.
EGTESTCD label="Vital Signs Test Short Name" length=$200.
EGSTRESC label="Character Result/Finding in Std Format" length=$200.
EGSTRESN label="Numeric Result/Finding in Standard Units" length=8.
EGSTRESU label="Standard Units" length=$200.
EGBLFL label="Baseline Flag" length=$5.
VISIT label="Visit Name" length=$200.
VISITNUM  label="Visit Number" length=8.
EPOCH label="EPOCH" length=$200.
EGDTC label="Date/Time of Measurements" length=$50.
EGDY label="Study Day of Vital Signs" length=8.
;
SET FINAL;
KEEP &KEEPVAR;
RUN;

PROC COMPARE BASE=PRODUC.EG COMPARE=SDTM.EG LISTALL ;
RUN;


































































