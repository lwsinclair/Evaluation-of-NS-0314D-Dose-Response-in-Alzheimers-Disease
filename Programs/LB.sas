************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103LB							;
*   Date:		17MAR2024						;
*	Description: Creation of LB dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

/* LBCH RAW DATASET */

data LB1;
length USUBJID $40. LBTEST LBTESTCD LBCAT $200.;
set raw.LBCH(RENAME=(LBTEST=LBTEST1 LBORRES=LBORRES1 LBORRESU=LBORRESU1));

STUDYID= "ACP-103-020";
DOMAIN="LB";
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

if VISITDT ne '' then LBDTC= PUT(INPUT(VISITDT,??DATE11.),??IS8601DA.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH=""; 

if  SAMPNUM ne "" then LBSPID=compress(SAMPNUM);

IF LBORRES1 NE '' THEN LBORRES=LBORRES1;
IF LBORRESU1 NE '' THEN  LBORRESU=LBORRESU1;
LBORNRLO='';
LBORNRHI='';
LBSTRESC=LBORRES;
LBSTRESU=LBORRESU;
LBSTRESN=input(LBORRES,best.);
LBSTNRLO=.;
LBSTNRHI=.;

if LBSTRESC ne "" then do;
if LBABN eq 1 then LBNRIND="Abnormal";
else LBNRIND="Normal";
end;

LBCAT="CHEMISTRY";


if LBTEST1="ALT, SGPT"  then LBTESTCD="ALT";
if LBTEST1="AST, SGOT"  then LBTESTCD="AST";
if LBTEST1="Albumin" then LBTESTCD="ALB";
if LBTEST1="Alkaline Phosphatase" then LBTESTCD="ALP";
if LBTEST1="BUN" then LBTESTCD="BUN";
if LBTEST1="Calcium" then LBTESTCD="CAL";
if LBTEST1="Carbon Dioxide" then LBTESTCD="CO2";
if LBTEST1="Chloride" then LBTESTCD="CL";
if LBTEST1="Creatinine" then LBTESTCD="CREAT";
if LBTEST1="Creatinine Kinase (CK)/ Creatinine Phosphokinase (CPK)" then LBTESTCD="CK";
if LBTEST1="GGT" then LBTESTCD="GGT";
if LBTEST1="Glucose" THEN LBTESTCD="GUL";
if LBTEST1="LDH" then LBTESTCD="LDH";
if LBTEST1="Phosphorus" then LBTESTCD='PHOS';
if LBTEST1="Potassium" then LBTESTCD="K";
if LBTEST1="Sodium" then LBTESTCD="Sodium";
if LBTEST1="Total Bilirubin" then LBTESTCD="BILI";
if LBTEST1="Total Protein" then LBTESTCD="PROT";
if LBTEST1="Uric Acid" then LBTESTCD="URATE";   


If LBTEST1="ALT, SGPT" then LBTEST="Alanine Aminotransferase";
if LBTEST1="AST, SGOT" then LBTEST="Aspartate Aminotransferase";
if LBTEST1="Albumin" then LBTEST="Albumin";
if LBTEST1="Alkaline Phosphatase" then LBTEST="Alkaline Phosphatase";
if LBTEST1="BUN" then LBTEST="Blood Urea Nitrogen";
if LBTEST1="Calcium" then LBTEST="Calcium";
if LBTEST1="Carbon Dioxide" then LBTEST="Carbon Dioxide";
if LBTEST1="Chloride" then LBTEST="Chloride";
if LBTEST1="Creatinine" then LBTEST="Creatinine";
if LBTEST1="Creatinine Kinase (CK)/ Creatinine Phosphokinase (CPK)" then LBTEST="Creatine Kinase";
if LBTEST1="GGT" then LBTEST="Gamma Glutamyl Transferase";
if LBTEST1="Glucose" then LBTEST="Glucose";
if LBTEST1="LDH" then LBTEST="Lactate Dehydrogenase";
if LBTEST1="Phosphorus" then LBTEST="Phosphate";
if LBTEST1="Potassium" then LBTEST="Potassium";
if LBTEST1="Sodium" then LBTEST="Sodium";
if LBTEST1="Total Bilirubin" then LBTEST="Bilirubin";
if LBTEST1="Total Protein" then LBTEST="Total Protein";
if LBTEST1="Uric Acid" then LBTEST="Urate";

IF LBORRES = '' then LBSTAT = 'NOT DONE';

KEEP STUDYID DOMAIN USUBJID LBSPID LBTESTCD LBTEST LBCAT LBORRES LBORRESU LBORNRLO LBORNRHI LBSTRESC LBSTRESU
LBSTRESN LBSTNRLO LBSTNRHI LBNRIND LBSTAT VISITNUM VISIT EPOCH LBDTC;

RUN;

/* LBHE RAW DATASET */

data LB2;
length USUBJID $40. LBTEST LBTESTCD LBCAT $200.;
set raw.LBHE(RENAME=(LBTEST=LBTEST1 LBORRES=LBORRES1 LBORRESU=LBORRESU1));

STUDYID= "ACP-103-020";
DOMAIN="LB";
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

if VISITDT ne '' then LBDTC= PUT(INPUT(VISITDT,??DATE11.),??IS8601DA.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH=""; 

if  SAMPNUM ne "" then LBSPID=compress(SAMPNUM);

IF LBORRES1 NE '' THEN LBORRES=LBORRES1;
IF LBORRESU1 NE '' THEN  LBORRESU=LBORRESU1;
LBORNRLO='';
LBORNRHI='';
LBSTRESC=LBORRES;
LBSTRESU=LBORRESU;
LBSTRESN=input(LBORRES,??best.);
LBSTNRLO=.;
LBSTNRHI=.;

if LBSTRESC ne "" then do;
if LBABN eq 1 then LBNRIND="Abnormal";
else LBNRIND="Normal";
end;

LBCAT="HEMATOLOGY";


if LBTEST1="Absolute Basophil Count" then LBTESTCD="ABSBASO";
if LBTEST1="Absolute Eosinophil Count" then LBTESTCD="ABSEOS";
if LBTEST1="Absolute Lymphocyte Count" then LBTESTCD="ABSLYM";
if LBTEST1="Absolute Monocyte Count" then LBTESTCD="ABSMONO";
if LBTEST1="Absolute Neutrophil Count" then LBTESTCD="ABSNEUT";
if LBTEST1="Bands" then LBTESTCD="BAND";
if LBTEST1="Basophils" then LBTESTCD="BASO";
if LBTEST1="Eosinophils" then LBTESTCD="EOS";
if LBTEST1="Hematocrit" then LBTESTCD="HCT";
if LBTEST1="Hemoglobin" then LBTESTCD="HGB";
if LBTEST1="Lymphocytes" then LBTESTCD="LYM";
if LBTEST1="Monocytes" then LBTESTCD="MONO";
if LBTEST1="Neutrophils" then LBTESTCD="NEUT";
if LBTEST1="Platelet Count" then LBTESTCD="PLAT";
if LBTEST1="RBC" then LBTESTCD="RBC";
if LBTEST1="Reticulocyte Count" then LBTESTCD="RETI";
if LBTEST1="Serum Pregnancy" then LBTESTCD="HCG";
if LBTEST1="WBC" then LBTESTCD="WBC";
   

if LBTEST1="Absolute Basophil Count" then LBTEST="Absolute Basophil Count";
if LBTEST1="Absolute Eosinophil Count" then LBTEST="Absolute Eosinophil Count";
if LBTEST1="Absolute Lymphocyte Count" then LBTEST="Absolute Lymphocyte Count";
if LBTEST1="Absolute Monocyte Count" then LBTEST="Absolute Monocyte Count";
if LBTEST1="Absolute Neutrophil Count" then LBTEST="Absolute Neutrophil Count";
if LBTEST1="Bands" then LBTEST="Bands";
if LBTEST1="Basophils" then LBTEST="Basophils";
if LBTEST1="Eosinophils" then LBTEST="Eosinophils";
if LBTEST1="Hematocrit" then LBTEST="Hematocrit";
if LBTEST1="Hemoglobin" then LBTEST="Hemoglobin";
if LBTEST1="Lymphocytes" then LBTEST="Lymphocytes";
if LBTEST1="Monocytes" then LBTEST="Monocytes";
if LBTEST1="Neutrophils" then LBTEST="Neutrophils";
if LBTEST1="Platelet Count" then LBTEST="Platelets";
if LBTEST1="RBC" then LBTEST="Erythrocytes";
if LBTEST1="Reticulocyte Count" then LBTEST="Reticulocytes";
if LBTEST1="Serum Pregnancy" then LBTEST="Choriogonadotropin Beta";
if LBTEST1="WBC" then LBTEST="Leukocytes";

IF LBORRES = '' then LBSTAT = 'NOT DONE';

KEEP STUDYID DOMAIN USUBJID LBSPID LBTESTCD LBTEST LBCAT LBORRES LBORRESU LBORNRLO LBORNRHI LBSTRESC LBSTRESU
LBSTRESN LBSTNRLO LBSTNRHI LBNRIND LBSTAT VISITNUM VISIT EPOCH LBDTC;

RUN;

/* LBUR RAW DATA SET  */

data LB3;
length USUBJID $40. LBTEST LBTESTCD LBCAT $200.;
set raw.LBUR(RENAME=(LBTEST=LBTEST1 LBORRES=LBORRES1 LBORRESU=LBORRESU1));

STUDYID= "ACP-103-020";
DOMAIN="LB";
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

if VISITDT ne '' then LBDTC= PUT(INPUT(VISITDT,??DATE11.),??IS8601DA.);

if  visitnum = 10 then EPOCH ="SCREENING";
else if 15 <= visitnum <= 45  then EPOCH ="TREATMENT";
else if visitnum =55 then EPOCH ="FOLLOW-UP";
else EPOCH=""; 

if  SAMPNUM ne "" then LBSPID=compress(SAMPNUM);

IF LBORRES1 NE '' THEN LBORRES=LBORRES1;
IF LBORRESU1 NE '' THEN  LBORRESU=LBORRESU1;
LBORNRLO='';
LBORNRHI='';
LBSTRESC=LBORRES;
LBSTRESU=LBORRESU;
LBSTRESN=input(LBORRES,??best.);
LBSTNRLO=.;
LBSTNRHI=.;

if LBSTRESC ne "" then do;
if LBABN eq 1 then LBNRIND="Abnormal";
else LBNRIND="Normal";
end;

LBCAT="URINALYSIS";

if LBTEST1="Blood" then LBTEST="Blood";
if LBTEST1="Glucose" then LBTEST="Glucose";
if LBTEST1="Ketones" then LBTEST="Ketones";
if LBTEST1="Protein" then LBTEST="Protein";
if LBTEST1="RBC" then LBTEST="Erythrocytes";
if LBTEST1="Specific Gravity" then LBTEST="Specific Gravity";
if LBTEST1="WBC" then LBTEST="Leukocytes";
if LBTEST1="pH" then LBTEST="pH";

if LBTEST="Blood" then LBTESTCD="BlOOD";
if LBTEST="Glucose" then LBTESTCD="GLUC";
if LBTEST="Ketones" then LBTESTCD="KETONES";
if LBTEST="Protein" then LBTESTCD="PROT";
if LBTEST="Erythrocytes" then LBTESTCD="RBC";
if LBTEST="Specific Gravity" then LBTESTCD="SPGRAV";
if LBTEST="Leukocytes" then LBTESTCD="WBC";
if LBTEST="pH" then LBTESTCD="pH";       

IF LBORRES = '' then LBSTAT = 'NOT DONE';

KEEP STUDYID DOMAIN USUBJID LBSPID LBTESTCD LBTEST LBCAT LBORRES LBORRESU LBORNRLO LBORNRHI LBSTRESC LBSTRESU
LBSTRESN LBSTNRLO LBSTNRHI LBNRIND LBSTAT VISITNUM VISIT EPOCH LBDTC;

RUN;

DATA ALL;
SET LB1 LB2 LB3;
RUN;


/* STUDY DAY */
proc sort data=ALL;
by usubjid;
run;

proc sort data=sdtm.dm;
by usubjid;
run;

data LB_dm;
merge ALL(in=a) sdtm.dm(in=b keep= usubjid rfstdtc);
by usubjid;
IF A AND B;

rfstdt=input(rfstdtc,??is8601da.);
LBDT=input(LBDTC,??is8601da.);

if LBDT ge rfstdt then LBDY=LBDT-rfstdt+1;
else LBDY=LBDT-rfstdt;
run;


/* BASELINE FLAG */

DATA PRE_TRT POST_TRT;
SET LB_dm;

if LBDT ne . and rfstdt ne . and LBSTAT NE "NOT DONE" AND LBDT LE  rfstdt THEN OUTPUT PRE_TRT;
ELSE OUTPUT POST_TRT;

RUN;

PROC SORT DATA=pre_trt;
BY USUBJID LBTESTCD LBDT;
RUN;

PROC SORT DATA=POST_TRT;
BY USUBJID LBTESTCD LBDT;
RUN;

DATA LBBLF;
SET PRE_TRT;
BY USUBJID LBTESTCD LBDT;
IF LAST.LBTESTCD THEN LBBLFL='Y';
ELSE LBBLFL='';
RUN;

DATA FINAL;
SET LBBLF POST_TRT;
RUN;

proc sort data=FINAL;
by STUDYID USUBJID LBCAT LBTESTCD VISITNUM LBDTC;
run;

%LET KEEPVAR = STUDYID DOMAIN USUBJID LBSEQ LBSPID LBTESTCD LBTEST LBCAT LBORRES LBORRESU LBORNRLO LBORNRHI LBSTRESC LBSTRESU
LBSTRESN LBSTNRLO LBSTNRHI LBNRIND LBSTAT LBBLFL VISITNUM VISIT EPOCH LBDTC LBDY;

DATA SDTM.LB(LABEL="Labs");
RETAIN &KEEPVAR;
ATTRIB
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
LBSEQ label = "Sequence Number" length = 8.
LBSPID LABEL= "Sponsor-Defined Identifier" LENGTH=$10.
LBTESTCD LABEL="Lab Test or Examination Short Name" LENGTH=$200.
LBTEST LABEL="Lab Test or Examination Name" LENGTH=$200.
LBCAT LABEL="Category for Lab Test" LENGTH=$200.
LBORRES LABEL="Result or Finding in Original Units" LENGTH=$50.
LBORRESU LABEL="Original Units" LENGTH=$10.
LBORNRLO LABEL="Reference Range Lower Limit in Orig Unit" LENGTH=$10.
LBORNRHI LABEL="Reference Range Upper Limit in Orig Unit" length=$10.
LBSTRESC label="Character Result/Finding in Std Forma" length= $50.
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
LBDTC label="Date/Time of Specimen Collection" length=$10.;

SET FINAL;
by STUDYID USUBJID LBCAT LBTESTCD VISITNUM LBDTC;
if first.USUBJID then LBSEQ=1;
else LBSEQ+1;
KEEP &KEEPVAR;
RUN;

PROC COMPARE BASE=PRODUC.LB COMPARE=SDTM.LB LISTALL;
RUN;

