************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103ADSL             			;
*   Date:		29Feb2024						;
*	Description: Creation of ADSL dataset       ;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname sdtm_raw "/home/u63430413/ACP-103-020/ADAM/RAW";
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

PROC FORMAT ;
inVALUE yn 'Y'=1
	       'N'=0;
RUN;
	  
data adsl1;
length AGEGR1 ASEX $20.;
set sdtm_raw.dm;

If COUNTRY="USA" then ACOUNTRY='United States of America';

if RFICDTC ne '' then RFICDT=input(RFICDTC,??is8601da.) ;

if BRTHDTC ne '' then BRTHDT=input(BRTHDTC,??is8601da.);

if RFPENDTC ne '' then RFPENDT=input(RFPENDTC,??is8601da.);

if DTHDTC ne '' then DTHDT= input(DTHDTC,??is8601da.);


  if 18<=age<40 then do; agegr1=">=18, <40"; agegr1n=1; end;
  else if 40<=age<65 then do; agegr1=">=40, <65"; agegr1n=2; end;
  else if 65<=age<=75 then do; agegr1=">=65, <=75"; agegr1n=3; end;
  else if 75<age then do; agegr1=">75"; agegr1n=4; end;
  
  If SEX="M" then do; ASEX='Male'; ASEXN=1;end;
  else if SEX="F" then do; ASEX='Female'; ASEXN=2;end;
  
   if upcase(race) = 'WHITE' then racen = 1 ;
 if upcase(race) = 'BLACK OR AFRICAN AMERICAN' then racen = 2 ;
 if upcase(race) = 'ASIAN' then racen = 3 ;
 if upcase(race) = 'AMERICAN INDIAN OR ALASKA NATIVE' then racen = 4 ;
 if upcase(race) = 'NATIVE HAWAIIAN OR OTHER PACIFIC ISLANDER' then racen = 5 ;
 if upcase(race) = 'UNKOWN' then racen = 98 ;
 if upcase(race) = "OTHER" then racen = 99;

 if upcase(ethnic) = 'HISPANIC OR LATINO' then ethnicn = 1;
 if upcase(ethnic) = 'NOT HISPANIC OR LATINO' then ethnicn = 2;


TRT01P=arm;
TRT01A=actarm;

 if ARMCD='AB-5365101-50' then TRT01PN=1; 
 if ARMCD='AB-5365101-100' then TRT01PN=2;
 if ARMCD='AB-5365101-250' then TRT01PN=3;
 if ARMCD='AB-5365101-450' then TRT01PN=4;


 if ACTARMCD='AB-5365101-50' then TRT01AN=1; 
 if ACTARMCD='AB-5365101-100' then TRT01AN=2;
 if ACTARMCD='AB-5365101-250' then TRT01AN=3;
 if ACTARMCD='AB-5365101-450' then TRT01AN=4;
 
/*  trt start date & time */
 
 if length(RFXSTDTC) > 10 then TR01SDTM=input(RFXSTDTC,??is8601dt.);
 
 if RFXSTDTC ne '' then TR01SDT=input(scan(RFXSTDTC,1,'T'),??is8601da.);

/*  if RFXSTDTC ne '' then TRTSDT=input(scan(RFXSTDTC,1,'T'),??is8601da.); */
/*  */
/*  if length(RFXSTDTC) > 10 then TRTSDTM=input(RFXSTDTC,??is8601dt.); */
 
/*  trt end date & time */
 
 if length(RFXENDTC) > 10 then TR01EDTM=input(RFXENDTC,??is8601dt.);
 
 if RFXENDTC ne '' then TR01EDT=input(scan(RFXENDTC,1,'T'),??is8601da.);
/*  */
/*  if RFXENDTC ne '' then TRTEDT=input(scan(RFXENDTC,1,'T'),??is8601da.); */
/*  */
/*  if length(RFXENDTC) > 10 then TRTEDTM=input(RFXENDTC,??is8601dt.); */
 
 
 TRTSDT=TR01SDT;
 TRTSDTM=TR01SDTM;
 
 TRTEDT=TR01EDT;
 TRTEDTM=TR01EDTM;
 
 
 DTHDY= DTHDT - TRTSDT+ 1  ;
 
 TRTDY=TRTEDT-TRTSDT+1;
 
if  RFXSTDTC ne '' then SAFFL="Y"; else SAFFL="N";
 
 format RFICDT BRTHDT RFPENDT DTHDT TR01SDT TRTSDT TR01EDT TRTEDT date11. TR01SDTM TRTSDTM  TR01EDTM TRTEDTM datetime16.;

run;


data scrnfl(keep= usubjid scrnfl) ENRLFL(keep=usubjid ENRLFL) ITTFL(keep= usubjid ITTFL);
set sdtm_raw.ds;

if DSDECOD= 'INFORMED CONSENT OBTAINED' then do; scrnfl='Y'; output scrnfl; end; 

if DSSCAT = 'SCREENING' AND DSDECOD='COMPLETED' THEN do; ENRLFL ='Y' ; output ENRLFL; end; 

if DSSCAT = 'RANDOMIZED' AND DSDECOD='COMPLETED' THEN do; ITTFL ='Y' ; output ITTFL; end; 

run;

data adsl2;
merge adsl1(in=a) scrnfl ENRLFL ITTFL;
if a;
if scrnfl = '' then scrnfl='N';
if ENRLFL = '' then ENRLFL='N';
if ITTFL = '' then ITTFL='N';
run;

/* pc raw data */

/* data pkfl(keep=usubjid pkfl); */
/* set sdtm_raw.pc; */
/*  */
/* if PCSTRESC not in  (' ', 'NOT DONE') then PKFL="Y"; else PKFL="N"; */
/*  */
/* run; */

proc sort data=sdtm_raw.pc out=pc1 (keep=usubjid) nodupkey;
by usubjid;
where  PCSTRESC not in  (' ', 'NOT DONE');
run;

data HEIGHT(keep= USUBJID HEIGHTBL) WEIGHT(KEEP= USUBJID WEIGHTBL);
SET SDTM_RAW.VS;
WHERE VSBLFL ='Y';

if VSTESTCD='HEIGHT' THEN DO; 
HEIGHTBL=VSSTRESN; 
output HEIGHT; 
end;

if VSTESTCD='WEIGHT' THEN DO; 
WEIGHTBL=VSSTRESN; 
output WEIGHT; 
end;

run;


data adsl3;
merge adsl2(in=a) pc1(in=b) height WEIGHT;
by usubjid;
if a;


if a and b then pkfl ='Y';
else pkfl='N';

 BMIBL= round(WEIGHTBL/((HEIGHTBL/100)**2),0.01);

SCRNFN=input(SCRNFL,yn.);
ENRLFN=input(ENRLFL,yn.);
ITTFN=input(ITTFL,yn.);
SAFFN=input(SAFFL,yn.);
PKFN=input(PKFL,yn.);


RUN;



%LET KEEPVAR=STUDYID USUBJID SUBJID SITEID COUNTRY ACOUNTRY RFICDTC RFICDT BRTHDTC BRTHDT RFPENDTC RFPENDT DTHFL DTHDTC DTHDT DTHDY AGE
AGEU AGEGR1 AGEGR1N SEX ASEX ASEXN RACE RACEN ETHNIC ETHNICN SCRNFL SCRNFN ENRLFL ENRLFN ITTFL ITTFN SAFFL SAFFN PKFL PKFN ARMCD
ARM ACTARMCD ACTARM  TRT01P TRT01A TRT01PN TRT01AN TR01SDTM TR01SDT TRTSDT TRTSDTM TR01EDTM TR01EDT TRTEDT TRTEDTM TRTDY HEIGHTBL WEIGHTBL BMIBL
;


DATA adam.adsl(label="Subject-Level Analysis Dataset");
attrib
STUDYID label = "Study Identifier" length = $20 
USUBJID label = "Unique Subject Identifier" length = $40 
SUBJID label = "Subject Identifier for the Study" length = $20 
SITEID label = "Study Site Identifier" length = $10 
BRTHDTC label = "Date/Time of Brith" length = $20 
AGE label = "Age" length = 8 
AGEU label = "Age Units" length = $10
SEX label = "Sex" length = $2 
RACE label = "Race" length = $100 
ARACE label = "Analysis Race" length = $100 
ETHNIC label = "Ethnicity" length = $60 
AETHNIC label = "Analysis Ethnicity" length = $60 
SAFFL label = "Safety Population Flag" length = $1 
FASFL label = "Full Analysis Set Population Flag" length = $1 
ARM label = "Description of Planned Arm" length = $200 
ARMCD label = "Planned Arm Code" 
ACTARMCD label = "Actual Arm Code" 
ACTARM label = "Description of Actual Arm" length = $200 
TRT01P label = "Planned Treatment for Period 1" length = $20 
EOSSTT label = "End of Study Status" length = $20 
COUNTRY label = "Country" length = $4 
ACOUNTRY label="Analysis Country" 
RFICDTC label="Date of Informed Consent" length=$19.
RFICDT label="Date of Informed Consent (N)" length=8.
BRTHDT label="Date of Birth " length=8.
RFPENDTC label="Date of End of Participation" 
RFPENDT label='Date of End of Participation' length=8.
DTHFL label="Date of Death" length=$8.
DTHDTC label="Date/Time of Death" 
DTHDT label="Date of Death" length=8.
DTHDY label="Day of Death" length=8.
AGEGR1 label="Pooled Age Group" length=$20.
AGEGR1N label="Pooled Age Group (N)" length=8.
ASEX label="Analysis Sex" 
ASEXN label="Analysis Sex (N)" length=8.
RACEN label="Race (N)" length=8.
ETHNICN label="Ethnicity (N)" length=8.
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
TRT01A label="Actual Treatment for Period 01" length= $40.
TRT01AN label="Actual Treatment for Period 01 (N)" length=8.
TR01SDT label="Date of First Exposure to Treatment in Period 01" length=8.
TR01SDTM label="Datetime of First Exposure to Treatment in Period 01" length=8.
TR01EDTM label= "Datetime of Last Exposure to Treatment in Period 01" length=8.
TR01EDT label="Date of Last Exposure to Treatment " length=8.
TRTEDT label="Date of Last Exposure to Treatment " length=8.
TRTEDTM label="Datetime of Last Exposure to Treatment" length=8.
TRTDY label="Treatment Duration" length=8.
HEIGHTBL label="Height at Baseline (cm)" length=8.
WEIGHTBL label="Weight at Baseline (kg)" length=8.
BMIBL label="BMI at Baseline (kg/m2)" length=8.
;
retain &keepvar;  
set adsl3;
keep &keepvar;
run;

proc compare base=produc.adsl compare=adam.adsl listall;
run;





















