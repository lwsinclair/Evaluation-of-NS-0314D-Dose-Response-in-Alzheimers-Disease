************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCM						;
*	Program:	T88ADCM             			;
*   Date:		01-04-2024						;
*	Description: Creation of ADCM dataset       ;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname sdtm_raw "/home/u63430413/ACP-103-020/ADAM/RAW";
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

/* SUUPCM RAWDATASET */

data suppCM1;
set sdtm_raw.suppCM;
/* WHERE QNAM IN ('CMCLSIG','RHYOTH'); */
CMSEQ=input(IDVARVAL,best.);
run;

PROC SORT DATA=suppCM1;
by USUBJID CMSEQ;
RUN;

proc transpose data=suppCM1 out=suppCM2 (drop=_: );
by USUBJID CMSEQ;
ID QNAM;
VAR QVAL;
RUN;

/* CM +suppCM */
DATA CM_SUPPCM;
MERGE sdtm_raw.CM (IN=A) suppCM2(IN=B);
BY USUBJID CMseq ;
IF A;
RUN;

/* MERGE WITH ADSL  */

DATA ADCM1;
LENGTH ADECOD $40.;
MERGE ADAM.ADSL(IN=A) CM_SUPPCM(IN=B);
BY USUBJID ;
IF A AND B;

TRTP=TRT01P;
TRTPN=TRT01PN;
TRTA=TRT01A;
TRTAN=TRT01AN;

ADECOD=CMDECOD;

ATC1C=CMATCCD1;
ATC2C=ATC2CD;
ATC3C=ATC3CD;
ATC4C=ATC4CD;
ATC1T=CMATC1;
ATC2T=CMATC2;
ATC3T=CMATC3;
ATC4T=CMATC4;

WHODDVR=DICTVS;

/* year, date and month extracting */

cms_yy=scan(CMSTDTC,1,'-');
cms_mm=scan(CMSTDTC,2,'-');
cms_dd=scan(CMSTDTC,3,'-');

cme_yy=scan(CMENDTC,1,'-');
cme_mm=scan(CMENDTC,2,'-');
cme_dd=scan(CMENDTC,3,'-');


/* start date imputation */

/* ONLY YEAR IS PRESENT  */

IF cms_yy NE '' AND   cms_mm EQ '' THEN DO;
ASTDTF='M';
ASTDT=INPUT(CATX('-',cms_yy,'01-01'),??IS8601DA.);
end;
format astdt date11.;
/* YEAR AND MONTH IS PRESENT */

IF  cms_yy NE '' AND   cms_mm NE '' AND   cms_dd EQ ''  THEN DO;
ASTDTF='D';
ASTDT=INPUT(CATX('-',  cms_yy,  cms_mm,'01'),??IS8601DA.);
END;

/* FULL DATE  */

IF  LENGTH(CMSTDTC) = 10  THEN
ASTDT=INPUT(CMSTDTC,??IS8601DA.);


/* end day imputation */

/* YEAR IS PRESENT */

IF    cme_yy NE '' AND   cme_mm EQ '' THEN DO;
AENDTF='M';
AENDT=INPUT(CATX('-', cme_yy,'12-31'),??IS8601DA.);
end;

/* YEAR AND MONTH IS PRESENT */
IF cme_yy NE '' AND cme_mm NE '' AND cme_dd EQ ''  THEN DO;
AENDTF='D';
AENDT=INTNX('MONTH',INPUT(CMENDTC,ANYDTDTE7.),0,'E');
END;


/* FULL DATE IS PESENT */
IF  LENGTH(CMENDTC) = 10  THEN AENDT=INPUT(CMENDTC,??IS8601DA.);
format aendt date11.;
/* TRATMENT DURATION */

ADUR=AENDT-ASTDT+1 ;

/* STUDY DAY */

if ASTDT GE TRTSDT THEN ASTDY=ASTDT - TRTSDT + 1;
else ASTDY=ASTDT - TRTSDT;

if AENDT GE TRTSDT THEN AENDY=AENDT - TRTSDT + 1;
else AENDY=AENDT - TRTSDT;

/* flag */

IF ASTDT NE . AND ASTDT LT TRTSDT THEN PRIORFL='Y';
ELSE PRIORFL='N';

IF ASTDT NE . AND ASTDT GE TRTSDT THEN CONCOMFL='Y';
ELSE CONCOMFL='N';

IF TRTEDT NE . AND ASTDT GT TRTEDT THEN FUPFL='Y';
ELSE FUPFL='N';

format ASTDT AENDT date11.;
run;

proc sort data=adcm1;
by USUBJID CMTRT CMSEQ CMDECOD  ASTDT AENDT ;
run;
 
 %let keepvar=STUDYID USUBJID SUBJID SITEID ACOUNTRY ASEX ASEXN TRTP TRTPN TRTA TRTAN SCRNFL SCRNFN ENRLFL ENRLFN ITTFL ITTFN
SAFFL SAFFN PKFL PKFN CMSEQ CMSPID CMTRT CMDECOD ADECOD CMCAT CMSCAT ATC1C ATC2C ATC3C ATC4C ATC1T ATC2T ATC3T ATC4T CMINDC CMDOSU
CMDOSTXT CMDOSFRQ CMROUTE EPOCH CMSTDTC ASTDT ASTDTF CMENDTC AENDT AENDTF ADUR ASTDY AENDY CMENRF WHODDVR CONCOMFL PRIORFL FUPFL
;

 DATA adam.ADCM(LABEL="Concomitant Medications Analysis Dataset");
 ATTRIB
 STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2.
USUBJID label = "Unique Subject Identifier" length = $40.
SUBJID label = "Subject Identifier for the Study" length = $20. 
SITEID label = "Study Site Identifier" length = $10.
ACOUNTRY label="Analysis Country" 
CMSEQ label = "Sequence Number" length = 8. 
CMSPID label="Sponsor-Defined Identifier" length=$8.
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
CMENDY label="Study Day of End of Treatment" length=8.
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
ADECOD label="Analysis Medication Name" length=$40.
ASTDT label="Analysis Start Date" length=8.
ASTDTF label="Analysis Start Date Imputation Flag" length=$1.
AENDT label="Analysis End Date" length=8.
ASTDY label="Analysis Start Relative Day" length=8.
AENDY label="Analysis End Relative Day" length=8.
CMENRF label="End Relative to Reference Period" length=$40.
WHODDVR label="WHO-DD Version" length=8.
CONCOMFL label="Concomitant Medication Flag" length=$1.
PRIORFL label="Prior Medication Flag" length=$1.
FUPFL label="Follow-up Flag" length=$1.
;

 retain &keepvar;
 set adcm1;
 keep &keepvar;
 run;
 

proc compare base=produc.adcm compare=adam.ADCM listall;
run;


















































































