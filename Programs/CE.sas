************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103CE              			;
*   Date:		09MAR2024						;
*	Description: Creation of CE dataset			;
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

data CE1;
length  USUBJID $40.  CESEV   $50. ;
set raw.ae_ce;

STUDYID= "ACP-103-020";
DOMAIN="CE";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

CESPID=AESEQ;
CETERM=upcase(AETERM);
CEDECOD=CETERM;

if AESEV=1 then CESEV='Mild';
if AESEV=2 then CESEV='Moderate';
if AESEV=3 then CESEV='Severe'; 

if AESTDDT ne '' then CESTDTC=put(input(AESTDDT,??date11.),??is8601da.);
if AEENDDT ne '' then CEENDTC=put(input(AEENDDT,??date11.),??is8601da.);

run;

/* study day */
%include "/home/u63430413/ACP-103-020/MACRO/macro.sas" /source2;

%STUDY_DAY(dsn=CE1 ,DOM=CE);

%seq(dom=ce,var=STUDYID USUBJID CETERM CESTDTC);

%let keepvar=STUDYID DOMAIN USUBJID CESEQ CESPID CETERM CEDECOD CESEV CESTDTC CEENDTC CESTDY CEENDY;


data sdtm.ce(label="Clinical Events");
retain &keepvar;
ATTRIB
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2.
USUBJID label = "Unique Subject Identifier" length = $40. 
CESEQ  label = "Sequence Number" length = 8.
CESPID label="Sponsor-Defined Identifier"  length=8.
CETERM LABEL="Reported Term for the event" LENGTH= $200.
CEDECOD label = "Dictionary-Derived Term" length = $200.
CESEV  label ="Severity/Intensity" length=$200.
CESTDTC label = "Start Date/Time of Adverse Event" length = $20. 
CEENDTC label = "End Date/Time of Adverse Event" length = $20. 
CESTDY label="Study Day of Start of Adverse Event" length=8.
CEENDY label="Study Day of End of Adverse Event" length=8.;

set &syslast;
keep &keepvar;
run;


proc compare base=produc.ce compare=sdtm.ce listall;
run;






















