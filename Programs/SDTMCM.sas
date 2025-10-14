************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.CM			                ;
*   Date:		10MAR2024						;
*	Description: Creation of CM dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

data cm1;
set raw.cm (rename=(CMINDC=CMINDC1 CMROUTE=CMROUTE1 )) ;
length cmdoseu cmroute cmtrt cmdosfrq cmcat $200. USUBJID $40.;

STUDYID= "ACP-103-020";
DOMAIN="CM";
SITEID=left(compress(SITE,"SITE"));
SUBJID=substr(SUBJECT,4,3);
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

CMSPID=CMSEQ;
CMTRT=CMTERM;
CMINDC=CMINDC1;
CMDOSE=CMDOS;

if CMUNIT=1 then CMDOSEU='mg';
if CMUNIT=2 then CMDOSEU='g';
if CMUNIT=3 then CMDOSEU='ug';
if CMUNIT=4 then CMDOSEU='ml';
if CMUNIT=5 then CMDOSEU='mEq';
if CMUNIT=6 then CMDOSEU='%';
if CMUNIT=7 then CMDOSEU='cap';
if CMUNIT=8 then CMDOSEU='tab';
if CMUNIT=9 then CMDOSEU='puffs';
if CMUNIT=10 then CMDOSEU='drops';
if CMUNIT=11 then CMDOSEU='sprays';
if CMUNIT=12 then CMDOSEU='units';
if CMUNIT=13 then CMDOSEU='inches';

if CMROUTE1=10 then CMROUTE="OTHER";
if CMROUTE1=8 then CMROUTE='OTHER';
if CMROUTE1=6 then CMROUTE= "INTRAMUSCULAR";
if CMROUTE1=3 then CMROUTE="OTHER";
if CMROUTE1=1 then CMROUTE="INTRAVENOUS";
if CMROUTE1=4 then CMROUTE='OPHTHALMIC';
if CMROUTE1=5 then CMROUTE='PO';
if CMROUTE1=7 then CMROUTE="SUBCUTANEOUS";
if CMROUTE1=2 then CMROUTE='TOP';
if CMROUTE1=13 then CMROUTE='TRANSDERMAL';
if CMROUTE1=9 then CMROUTE='SUBLINGUAL';
if CMROUTE1=11 then CMROUTE='OTHER';
if CMROUTE1=12 then CMROUTE='OTHER';

IF CMSTDT NE '' THEN CMSTDTC=PUT(INPUT(CMSTDT,??DATE11.),??IS8601DA.);
IF CMENDDT NE '' THEN CMENDTC=PUT(INPUT(CMENDDT,??DATE11.),??IS8601DA.);

if CMFREQ=1 then CMDOSFRQ='PRN';
if CMFREQ=2 then CMDOSFRQ='Q2H';
if CMFREQ=3 then CMDOSFRQ='Q3H';
if CMFREQ=4 then CMDOSFRQ='Q4H';
if CMFREQ=5 then CMDOSFRQ='Q6H';
if CMFREQ=6 then CMDOSFRQ='Q8H';
if CMFREQ=7 then CMDOSFRQ='Q12H';
if CMFREQ=8 then CMDOSFRQ='QOD';
if CMFREQ=9 then CMDOSFRQ='Q3D';
if CMFREQ=10 then CMDOSFRQ='1 TIME PER WEEK';
if CMFREQ=11 then CMDOSFRQ='EVERY 2 WEEKS';
if CMFREQ=12 then CMDOSFRQ='3 TIMES PER WEEK';
if CMFREQ=13 then CMDOSFRQ='4 TIMES PER WEEK';
if CMFREQ=14 then CMDOSFRQ='5 TIMES PER WEEK';
if CMFREQ=15 then CMDOSFRQ='6 TIMES PER WEEK';
if CMFREQ=16 then CMDOSFRQ='QM';
if CMFREQ=17 then CMDOSFRQ='QD';
if CMFREQ=18 then CMDOSFRQ='BID';
if CMFREQ=19 then CMDOSFRQ='TID';
if CMFREQ=20 then CMDOSFRQ='QOD';
if CMFREQ=21 then CMDOSFRQ='OTHER';
if CMFREQ=22 then CMDOSFRQ='OTHER';
if CMFREQ=23 then CMDOSFRQ='OTHER';
if CMFREQ=24 then CMDOSFRQ='OTHER';
if CMFREQ=25 then CMDOSFRQ='OTHER';

if CMONG=1 then CMENRTPT="ONGOING";
CMCAT="GENERAL CONMED";

keep studyid domain usubjid cmspid cmtrt cmindc cmdose cmdoseu cmcat cmroute
cmstdtc cmendtc cmdosfrq cmenrtpt;
RUN;

/* pdm raw */

data cm2;
set raw.PDM (rename=(APROUTE=CMROUTE1 APFREQ=CMFREQ )) ;
length cmdoseu cmroute cmtrt cmdosfrq cmcat $200. USUBJID $40.;

STUDYID= "ACP-103-020";
DOMAIN="CM";
SITEID=left(compress(SITE,"SITE"));
SUBJID=substr(SUBJECT,4,3);
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

CMSPID=SEQ;
CMTRT=STRIP(UPCASE(AP));
CMINDC="Parkinson's disease";
CMDOSE=APDOS;

if CMUNIT=1 then CMDOSEU='mg';
if CMUNIT=2 then CMDOSEU='g';
if CMUNIT=3 then CMDOSEU='ug';
if CMUNIT=4 then CMDOSEU='ml';
if CMUNIT=5 then CMDOSEU='mEq';
if CMUNIT=6 then CMDOSEU='%';
if CMUNIT=7 then CMDOSEU='cap';
if CMUNIT=8 then CMDOSEU='tab';
if CMUNIT=9 then CMDOSEU='puffs';
if CMUNIT=10 then CMDOSEU='drops';
if CMUNIT=11 then CMDOSEU='sprays';
if CMUNIT=12 then CMDOSEU='units';
if CMUNIT=13 then CMDOSEU='inches';

if CMROUTE1=10 then CMROUTE="OTHER";
if CMROUTE1=8 then CMROUTE='OTHER';
if CMROUTE1=6 then CMROUTE= "INTRAMUSCULAR";
if CMROUTE1=3 then CMROUTE="OTHER";
if CMROUTE1=1 then CMROUTE="INTRAVENOUS";
if CMROUTE1=4 then CMROUTE='OPHTHALMIC';
if CMROUTE1=5 then CMROUTE='PO';
if CMROUTE1=7 then CMROUTE="SUBCUTANEOUS";
if CMROUTE1=2 then CMROUTE='TOP';
if CMROUTE1=13 then CMROUTE='TRANSDERMAL';
if CMROUTE1=9 then CMROUTE='SUBLINGUAL';
if CMROUTE1=11 then CMROUTE='OTHER';
if CMROUTE1=12 then CMROUTE='OTHER';

IF APSTDDT NE '' THEN CMSTDTC=PUT(INPUT(APSTDDT,??DATE11.),??IS8601DA.);
IF APENDDT NE '' THEN CMENDTC=PUT(INPUT(APENDDT,??DATE11.),??IS8601DA.);

if CMFREQ=1 then CMDOSFRQ='PRN';
if CMFREQ=2 then CMDOSFRQ='Q2H';
if CMFREQ=3 then CMDOSFRQ='Q3H';
if CMFREQ=4 then CMDOSFRQ='Q4H';
if CMFREQ=5 then CMDOSFRQ='Q6H';
if CMFREQ=6 then CMDOSFRQ='Q8H';
if CMFREQ=7 then CMDOSFRQ='Q12H';
if CMFREQ=8 then CMDOSFRQ='QOD';
if CMFREQ=9 then CMDOSFRQ='Q3D';
if CMFREQ=10 then CMDOSFRQ='1 TIME PER WEEK';
if CMFREQ=11 then CMDOSFRQ='EVERY 2 WEEKS';
if CMFREQ=12 then CMDOSFRQ='3 TIMES PER WEEK';
if CMFREQ=13 then CMDOSFRQ='4 TIMES PER WEEK';
if CMFREQ=14 then CMDOSFRQ='5 TIMES PER WEEK';
if CMFREQ=15 then CMDOSFRQ='6 TIMES PER WEEK';
if CMFREQ=16 then CMDOSFRQ='QM';
if CMFREQ=17 then CMDOSFRQ='QD';
if CMFREQ=18 then CMDOSFRQ='BID';
if CMFREQ=19 then CMDOSFRQ='TID';
if CMFREQ=20 then CMDOSFRQ='QOD';
if CMFREQ=21 then CMDOSFRQ='OTHER';
if CMFREQ=22 then CMDOSFRQ='OTHER';
if CMFREQ=23 then CMDOSFRQ='OTHER';
if CMFREQ=24 then CMDOSFRQ='OTHER';
if CMFREQ=25 then CMDOSFRQ='OTHER';



if APONG=1 then CMENRTPT="ONGOING";
CMCAT="PARKINSON'S MEDICATION";

keep studyid domain usubjid cmspid cmtrt cmindc cmdose cmdoseu cmcat cmroute
cmstdtc cmendtc cmdosfrq cmenrtpt;
RUN;

DATA CM3;
SET CM1 CM2;
RUN;

/* study day */
%include "/home/u63430413/ACP-103-020/MACRO/macro.sas" /source2;

%STUDY_DAY(dsn=CM3 ,DOM=CM);

%seq(dom=CM,var=STUDYID USUBJID CMTRT CMSTDTC);

%let keepvar= STUDYID DOMAIN USUBJID CMSEQ CMSPID CMTRT CMINDC CMDOSE CMDOSEU CMROUTE CMSTDTC 
CMENDTC CMDOSFRQ CMENRTPT CMCAT CMSTDY CMENDY;

data sdtm.cm (label="Concomitant Medications");
retain &keepvar;
Attrib 
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2.
USUBJID label = "Unique Subject Identifier" length = $40.
CMSEQ label = "Sequence Number" length = 8. 
CMSPID label="Sponsor-Defined Identifier" length=8.
CMDOSE label="Dose per Administration" length=8.
CMTRT label = "Reported name of drug, Medication or Therapy" length = $200. 
CMCAT label = "Category for Medication" length = $200. 
CMINDC label = "Indication" length = $200. 
CMDOSEU label = "Dose Units" length = $200.  
CMDOSFRQ label = "Dosing Frequency per Interval" length = $200. 
CMROUTE label = "Route of Administration" length = $200. 
CMSTDTC label = "Start Date/Time of Medication" length = $20. 
CMENDTC label = "End Date/Time of Medication" length = $20. 
CMENRTPT label = "End Relative to Reference Time Point" length = $20.
CMSTDY label="Study Day of Start of Medication" length=8.
CMENDY label="Study Day of End of Treatment" length=8.;
set &SYSLAST;

keep &keepvar;
run;

proc compare base=produc.cm compare=sdtm.cm listall;
run;