************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103AE              			;
*   Date:		29Feb2024						;
*	Description: Creation of AE & SUPPAE dataset;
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

data AE1;
length  USUBJID $40. AETERM  AEOUT AESEV  $200.;
set raw.AE(rename=(AETERM=AETERM1 AEOUT=AEOUT1 AESER=AESER1 AESEV=AESEV1));

STUDYID= "ACP-103-020";
DOMAIN="AE";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

AESPID=AESEQ;
AETERM=upcase(AETERM1);

if AESER1= 1 then AESER='Y';
if AESER1= 2 then AESER='N';
if AESER1=96 then AESER='NA';

if AESTDDT ne '' THEN AESTDTC=put(input(AESTDDT,??date11.),??is8601da.);
if AEENDDT ne '' THEN AEENDTC=put(input(AEENDDT,??date11.),??is8601da.);

if AETHER=0 then AECONTRT='N';
If AETHER=1 then AECONTRT='Y';
if AETHER=2 then AECONTRT=" "; 

if AEACT=0 then AEACN='DOSE NOT CHANGED ';
if AEACT=1 then AEACN='DRUG INTERRUPTED';
if AEACT=4 then AEACN= 'DRUG WITHDRAWN';

if AECAUS=0 then AEREL='Not Related';
if AECAUS=1 then AEREL='Unlikely';
if AECAUS=2 then AEREL='Possible';
if AECAUS=3 then AEREL='Probable';
if AECAUS=4 then AEREL='Highly Probable';


if AEOUT1=1 then AEOUT= " "; 
if AEOUT1=2 then AEOUT='RECOVERED/RESOLVED';
if AEOUT1=3 then AEOUT= 'RECOVERED/RESOLVED WITH SEQUELAE';
if AEOUT1=4 then AEOUT= 'FATAL'; 
if AEOUT1=5 then AEOUT='FATAL';
if AEOUT1=6  then AEOUT= " ";  

if AESEV1=1 then AESEV='Mild';
if AESEV1=2 then AESEV='Moderate';
if AESEV1=3 then AESEV='Severe'; 

/* MEDDRA */

AEDECOD=AETERM_AEDECOD;
AEHLT=PUT(AETERM_AEHLT,BEST.);
AELLT=PUT(AETERM_AELLT,BEST.);
AEHLGT=PUT(AETERM_AEHLGT,BEST.);
AEBODSYS=PUT(AETERM_AEBODSYS,BEST.);
AESOC=PUT(AESOCAETERM_AESOC,BEST.);
AELLTCD=AETERM_AELLTCD;
AEPTCD=AETERM_AEPTCD;
AEHLTCD=AETERM_AEHLTCD;
AEHLGTCD=AETERM_AEHLGTCD;
AEBDSYCD=AETERM_AEBDSYCD;
AESOCCD=AETERM_AESOCCD;

KEEP STUDYID DOMAIN SUBJID SITEID USUBJID AESPID AETERM AESER AESTDTC AEENDTC AECONTRT AEACN AEREL AEOUT
AESEV AEDECOD AEHLT AELLT AEHLGT AEBODSYS AESOC AELLTCD AEPTCD AEHLTCD AEHLGTCD AEBDSYCD AESOCCD  AEDESC AEFREQ;
RUN;

/* study day */
%include "/home/u63430413/ACP-103-020/MACRO/macro.sas" /source2;

%STUDY_DAY(dsn=AE1 ,DOM=AE);

proc sort data=ae_dm ;
by STUDYID USUBJID AEDECOD AESTDTC;
run;

data ae2;
set work.ae_dm;
by STUDYID USUBJID AEDECOD AESTDTC;
if first.USUBJID then AESEQ=1;
else AESEQ+1;
run;

%let keepvar = STUDYID DOMAIN USUBJID AESEQ AESPID AETERM AESER AESTDTC AEENDTC AECONTRT AEACN AEREL AEOUT
AESEV AEDECOD AEHLT AELLT AEHLGT AEBODSYS AESOC AELLTCD AEPTCD AEHLTCD AEHLGTCD AEBDSYCD AESOCCD AESTDY AEENDY ;

data sdtm.ae(label="Adverse Events");
retain &keepvar;

attrib 
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
AESEQ label = "Sequence Number" length = 8.
AESPID label="Sponsor-Defined Identifier"  length=8.
AETERM label = "Reported Term for the Adverse Event" length = $200.
AESER label = "Serious Event" length = $2.  
AESTDTC label = "Start Date/Time of Adverse Event" length = $20. 
AEENDTC label = "End Date/Time of Adverse Event" length = $20. 
AECONTRT label="Concomitant or Additional Trtmnt Given" length=$100.
AEACN label = "Action Taken with Study Treatment" length = $50.
AEREL label = "Causality" length = $50.  
AEOUT label = "Outcome of Adverse Event" length = $200.
AESEV label ="Severity/Intensity" length=$200.
AEDECOD label = "Dictionary-Derived Term" length = $200.
AEHLT label = "High-Level Term" length = $100. 
AELLT label = "Lowest Level Term" length = $200. 
AEHLGT label = "High-Level Group Term" length = $200.
AEBODSYS label = "Body System or Organ Class" length = $20. 
AESOC label="Primary System Organ Class" length=$100.
AELLTCD label = "Lowest Level Term Code" length = 8. 
AEPTCD label = "Preferred Term Code" length = 8. 
AEHLTCD label = "High-Level Term Code" length = 8. 
AEHLGTCD label = "High-Level Group Term Code" length = 8. 
AEBDSYCD label="Body System or Organ Class Code" length=8.
AESOCCD label="Primary System Organ Class Code" length=8.
AESTDY label="Study Day of Start of Adverse Event" length=8.
AEENDY label="Study Day of End of Adverse Event" length=8.;
set ae2;
keep &keepvar;
run;

proc compare base=produc.ae compare=sdtm.ae listall;
run;

/* SUPPAE */

%let keepvar1 =STUDYID RDOMAIN USUBJID IDVAR IDVARVAL QNAM QLABEL QVAL QORIG QEVAL;

data sdtm.suppae(label="Supplemental Qualifiers for AE");
attrib  
	STUDYID  label='Study Identifier'                   length=$20.
	RDOMAIN  label='Related Domain Abbreviation'        length=$2.
	USUBJID  label='Unique Subject Identifier'          length=$40.
	IDVAR	 label='Identifying Variable'               length=$5.
	IDVARVAL label='Identifying Variable Value'         length=$3.
	QNAM     label='Qualifier Variable Name'            length=$8.
	QLABEL   label='Qualifier Variable Label'           length=$200.
	QVAL     label='Data Value'                         length=$200.
	QORIG    label='Origin'                             length=$3.
	QEVAL    label='Evaluator'                          length=$1.;
set ae2;
RDOMAIN="AE";

if AEFREQ in(1,4) then do;
IDVAR="AESEQ";
IDVARVAL=AESEQ;
QNAM="AEFREQNO";
qlabel="Frequency of AE";
QVAL=upcase(AEFREQ);
QORIG="CRF";
QEVAL="";
output;
end;

if AEDESC ne " " then do;
IDVAR="AESEQ";
IDVARVAL=AESEQ;
QNAM="AEDESCRP";
qlabel="Description of AE";
QVAL=upcase(AEDESC);
QORIG="CRF";
QEVAL="";
output;
end;

keep &keepvar1;
run;

proc compare base=produc.suppae compare=sdtm.suppae listall;
run;








