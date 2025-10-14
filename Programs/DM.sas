************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.DM	& SDTM.SUPPDM			;
*   Date:		29Feb2024						;
*	Description: Creation of DM dataset			;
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

data dm1;
length race $30. SUBJID $10. SITEID $3. USUBJID $40.;
set raw.demog(rename=(age=age1 sex=sex1 race=race1));

STUDYID= "ACP-103-020";
DOMAIN="DM";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);
BRTHDTC=put(input(BRTHDT,date11.),is8601da.);
AGE=age1;
AGEU="YEARS";

if sex1 eq 1 then SEX="M";
else if sex1 eq 2 then SEX="F";

If RACE1 eq 1 then RACE= "WHITE";
else If RACE1 eq  2 then RACE="BLACK OR AFRICAN AMERICAN"; 
else If RACE1 eq 3 then RACE="ASIAN";
else if RACE1 in (4 99) then RACE="OTHER";

COUNTRY="USA";

DTHDTC= '';
DTHFL='';
KEEP STUDYID DOMAIN SUBJID SITEID USUBJID BRTHDTC AGE AGEU SEX RACE COUNTRY DTHDTC DTHFL RACEOTH;
run;

/* inco raw dataset */

data dm2;
length SUBJID $10. SITEID $3. USUBJID $40.;
set raw.inco;

STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

RFICDTC=ICFDATE;

keep USUBJID RFICDTC;
run; 

/* drug raw dataset */


proc sort data= raw.drug out=drug;
by SUBJECT DOSEDTN;
where DOSEDTN ne . and trtdos;
run;

/* trt start date */

data dm3;
length ACTARM ACTARMCD $30. SUBJID $10. SITEID $3. USUBJID $40.;
set drug;
by SUBJECT DOSEDTN;
if first.SUBJECT;
STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

RFSTDTC=put(DOSEDTN,is8601da.);
RFXSTDTC=RFSTDTC;

if TRTMNT = "Trial Drug A" then do;
ACTARM ="TRIAL DRUG A";
ACTARMCD ="TDRUGA";
end;

if TRTMNT = "Trial Drug B" then do;
ACTARM ="TRIAL DRUG B";
ACTARMCD ="TDRUGB";
end; 

keep USUBJID RFSTDTC RFXSTDTC ACTARM ACTARMCD TRTMNT;
RUN;
/* trt end date derive RFENDTC and RFXENDTC */

data dm4;
length SUBJID $10. SITEID $3. USUBJID $40.;
set drug;
by SUBJECT DOSEDTN;
if last.SUBJECT;
STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

RFENDTC=put(DOSEDTN,is8601da.);
RFXENDTC=RFENDTC;

keep USUBJID RFENDTC RFXENDTC ;
run;

/* end of participation */
data visit;
set raw.visit;
VISITDT1=input(VISITDT,date11.);
run;

proc sort data=visit out=visit1;
by subject VISITDT1;
where VISITDT1 ne . ;
run;

data dm5;
length SUBJID $10. SITEID $3. USUBJID $40.;
set visit1;
by subject VISITDT1;
if last.subject;

STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

RFPENDTC=put(VISITDT1,is8601da.);
keep USUBJID RFPENDTC;
run;

/* planed arm */

proc import datafile="/home/u63430413/ACP-103-020/RAW/random.xlsx" out=rand
dbms=xlsx replace;
run;

data dm6;
length arm armcd $30. SUBJID $10. SITEID $3. USUBJID $40.;
set rand;
STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=substr(SUBJECT,1,3);
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

ARM = RANDTRT;

if ARM = "TRIAL DRUG A" then ARMCD = "TDRUGA";
else if ARM = "TRIAL DRUG B" then ARMCD = "TDRUGB";
keep USUBJID ARM ARMCD;
RUN;

/* screen failure */

data dm7;
length ACTARM ACTARMCD ARM ARMCD $30. SUBJID $10. SITEID $3. USUBJID $40.;
set raw.ds_raw;
STUDYID= "ACP-103-020";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

where SCRN="Fail";
ACTARM="Screen Failure";
ACTARMCD ="SCRNFAIL";

ARM="Screen Failure";
ARMCD ="SCRNFAIL";


keep USUBJID ACT: ARM:;
run;


proc sort data=dm1;
by USUBJID;
run;

proc sort data=dm2;
by USUBJID;
run;

proc sort data=dm3;
by USUBJID;
run;

proc sort data=dm4;
by USUBJID;
run;

proc sort data=dm5;
by USUBJID;
run;

proc sort data=dm6;
by USUBJID;
run;

proc sort data=dm7;
by USUBJID;
run;

data final;
merge dm1 (in=a) dm2 dm3 dm4 dm5 dm6 dm7;
by USUBJID;
if a;
if ARMCD ne '' and ACTARMCD eq '' then do;
ACTARM= 'Not Treated';
ACTARMCD='NOTTRT';
END;
run;

data sdtm.DM(label=Demographics);

retain STUDYID DOMAIN USUBJID SUBJID RFSTDTC RFENDTC RFXSTDTC RFXENDTC RFICDTC RFPENDTC DTHDTC DTHFL SITEID 
BRTHDTC AGE AGEU SEX RACE ARMCD ARM ACTARMCD ACTARM COUNTRY;

attrib 

STUDYID   label= 'Study Identifier'             	            length=$20.
DOMAIN    label='Domain Abbreviation'               	        length=$2.
USUBJID   label='Unique Subject Identifier'         		    length=$40.
SUBJID	  label='Subject Identifier for the Study'		        length=$10.
RFSTDTC	  label='Subject Reference Start Date/Time' 		    length=$20.
RFENDTC	  label='Subject Reference End Date/Time'   		    length=$20.
RFXSTDTC  label='Date/Time of First Study Treatment'		    length=$20.
RFXENDTC  label='Date/Time of Last Study Treatment'             length=$20.
RFICDTC   label='Date/Time of Informed Consent'                 length=$20.
RFPENDTC  label='Date/Time of End of Participation'             length=$20.
DTHDTC    label='Date/Time of Death'                            length=$20.
DTHFL	  label='Subject Death Flag'                            length=$1.
SITEID	  label='Study Site Identifier'				            length=$3.
BRTHDTC   label='Date/Time of Birth'                            length=$20.
AGE       label='Age'						                    length=8.
AGEU	  label='Age Units'				                    	length=$5.
SEX       label='Sex'                                           length=$1.
RACE      label='Race'						                    length=$30.
ARMCD     label='Planned Arm Code'			                  	length=$30.
ARM       label='Description of Planned Arm'                    length=$30.
ACTARMCD  label='Planned Arm Code'                              length=$30.
ACTARM    label='Description of Planned Arm'                    length=$30.
COUNTRY   label='Country'					                    length=$3.				
;

set final;
keep STUDYID DOMAIN USUBJID SUBJID RFSTDTC RFENDTC RFXSTDTC RFXENDTC RFICDTC RFPENDTC DTHDTC DTHFL SITEID 
BRTHDTC AGE AGEU SEX RACE ARMCD ARM ACTARMCD ACTARM COUNTRY;
run;


proc compare base=produc.dm compare=sdtm.DM listall;
run;

data sdtm.suppdm(label=Supplemental Qualifiers for DM);
retain STUDYID RDOMAIN USUBJID IDVAR IDVARVAL QNAM QLABEL QVAL QORIG QEVAL;

attrib  
	STUDYID  label='Study Identifier'                   length=$20.
	RDOMAIN  label='Related Domain Abbreviation'        length=$2.
	USUBJID  label='Unique Subject Identifier'          length=$40.
	IDVAR	 label='Identifying Variable'               length=$5.
	IDVARVAL label='Identifying Variable Value'         length=$3.
	QNAM     label='Qualifier Variable Name'            length=$8.
	QLABEL   label='Qualifier Variable Label'           length=$40.
	QVAL     label='Data Value'                         length=$20.
	QORIG    label='Origin'                             length=$3.
	QEVAL    label='Evaluator'                          length=$1.;
	
set final(rename=(domain=rdomain));
keep STUDYID RDOMAIN USUBJID IDVAR IDVARVAL QNAM QLABEL QVAL QORIG QEVAL;

if RACEOTH ne '' then do;
IDVAR='';
IDVARVAL='';
QNAM="RACEOTH";
QLABEL="Race Other Specify";
QVAL=upcase(RACEOTH);
QORIG='CRF';
QEVAL='';
output;
end;

RUN;


proc compare base=produc.suppdm compare=sdtm.suppdm  listall;
id USUBJID;
run;












































