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
libname ADAM "/home/u63430413/ACP-103-020/ADAM/out_pr";
libname produc "/home/u63430413/pr";

option validvarname=upcase;

data suppcm1;
	set sdtm_raw.suppcm;
	cmseq = input(idvarval,best.);
	run;

proc sort data=suppcm1;
by usubjid cmseq;
run;

proc transpose data=suppcm1 out=suppcm_2(drop= _:);
by usubjid cmseq;
id qnam;
var qval;
run;

/* CM +suppCM */
data cm2;
merge sdtm_raw.cm(in=a) suppcm_2(in=b);
by usubjid cmseq;
if a;
run;

/* MERGE WITH ADSL  */

data adcm1;
LENGTH ADECOD $40.;
merge adam.adsl(in=a) cm2(in=b);
by usubjid;
if a and b;

/* treatment variable */
TRTP = trt01p;
TRTPN = trt01pn;
TRTA = trt01a;
TRTAN = trt01an;

ADECOD = cmdecod;

ATC1C = CMATCCD1;
ATC2C = ATC2CD;
ATC3C = ATC3CD;
ATC4C = ATC4CD;
ATC1T = CMATC1;
ATC2T = CMATC2;
ATC3T = CMATC3;
ATC4T = CMATC4;

/* year month date extracting */
/* for start date */
cms_yy = scan(cmstdtc,1,"-");
cms_mm = scan(cmstdtc,2,"-");
cms_dd = scan(cmstdtc,3,"-");

cmn_yy = scan(cmendtc,1,"-");
cmn_mm = scan(cmendtc,2,"-");
cmn_dd = scan(cmendtc,3,"-");

/* start date */
/* full date */
IF  LENGTH(CMSTDTC) = 10  THEN ASTDT=INPUT(CMSTDTC,??IS8601DA.);

/* year is present */
IF    cms_yy NE '' AND   cms_mm EQ '' THEN DO;
ASTDTF='M';
ASTDT=INPUT(CATX('-',  cms_yy,'01-01'),IS8601DA.);
END;

/* year and month is present */
IF    cms_yy NE '' AND   cms_mm NE '' AND   cms_dd EQ ''  THEN DO;
ASTDTF='D';
ASTDT=INPUT(CATX('-',  cms_yy,  cms_mm,'01'),IS8601DA.);
END;

/* end date */
/* only year is present */
IF  cmn_yy NE '' AND     cmn_mm EQ '' THEN DO;
AENDTF='M';
AENDT=INPUT(CATX('-',    cmn_yy,'12-31'),IS8601DA.);
END;
/* year and month both is present */
IF      cmn_yy NE '' AND     cmn_mm NE '' AND     cmn_dd EQ ''  THEN DO;
AENDTF='D';
AENDT=INTNX('MONTH',INPUT(CMENDTC,ANYDTDTE7.),0,'E');
END;
/* full date */
IF  LENGTH(CMENDTC) = 10  THEN AENDT=INPUT(CMENDTC,??IS8601DA.);

/* analysis duration */
ADUR=AENDT-ASTDT+1;

/* study day */
if ASTDT GE TRTSDT THEN ASTDY=ASTDT - TRTSDT + 1;
else ASTDY=ASTDT - TRTSDT;

if AENDT GE TRTSDT THEN AENDY=AENDT - TRTSDT + 1;
else AENDY=AENDT - TRTSDT;

WHODDVR = DICTVS;

/* if astdt >=trtsdt > . then CONCOMFL ='Y'; */
/* if . < astdt < trtsdt   then PRIORFL='Y'; */
/* If ASTDT > TRTEDT > . then FUPFL='Y'; */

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




















