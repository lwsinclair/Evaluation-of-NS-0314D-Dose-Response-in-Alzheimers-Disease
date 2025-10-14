************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103DS 		                 	;
*   Date:		16MAR2024						;
*	Description:Creation of DS & SUPPDS dataset	;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;


/* rand raw dataset */

data ds1;
length USUBJID $40. DSTERM DSDECOD EPOCH DSSTDTC DSDTC COMPINC $200. ;
set raw.rand;

STUDYID= "ACP-103-020";
DOMAIN="DS";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);


IF  RANDDT NE ' ' THEN do;
DSTERM='RANDOMIZED'  ;
DSDECOD=DSTERM;
DSCAT='PROTOCOL MILESTONE';
if RANDDT ne '' then DSSTDTC=put(input(RANDDT,??date11.),??is8601da.);
DSDTC=DSSTDTC;
EPOCH='';
output;
end;

if MEETIE=1 then DO;
DSTERM="SUBJECT MET ALL ELIGIBILITY REQUIREMENTS FOR ENROLLMENT";
DSDECOD=DSTERM;
DSCAT="DISPOSITION EVENT";
if RANDDT ne '' then DSSTDTC=put(input(RANDDT,??date11.),??is8601da.);
DSDTC=DSSTDTC;
EPOCH='SCREENING';
output;
end;

/* keep STUDYID DOMAIN USUBJID DSTERM DSTERM DSDECOD DSCAT DSSTDTC DSDTC EPOCH COMPINC ; */
run;

/* ae raw */
data ds2;
length USUBJID $40. DSTERM DSDECOD EPOCH DSSTDTC DSDTC COMPINC $200. ;
set raw.ae(rename=(DSTERM=DSTERM1));

STUDYID = "ACP-103-020";
DOMAIN ="DS";
SUBJID =substr(SUBJECT,4,3);
SITEID =left(compress(SITE,"SITE"));
USUBJID =compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

if DSTERM1=1 then do;
DSTERM ="PRIMARY REASON FOR EARLY TERMINATION FOR AE" ;
DSDECOD=DSTERM;
DSCAT="DISPOSITION EVENT" ;
if AESTDDT ne '' then DSSTDTC=put(input(AESTDDT,??date11.),??is8601da.);
DSDTC=DSSTDTC;
EPOCH='TREATMENT';
output;
end;
/* keep STUDYID DOMAIN USUBJID DSTERM DSDECOD DSCAT DSSTDTC DSDTC EPOCH; */
run;

/* DS_RAW DATASET */

data ds3;
length USUBJID $40. DSTERM DSDECOD EPOCH DSSTDTC DSDTC COMPINC $200. ;
set raw.ds_raw;

STUDYID = "ACP-103-020";
DOMAIN ="DS";
SUBJID =substr(SUBJECT,4,3);
SITEID =left(compress(SITE,"SITE"));
USUBJID =compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

If SCRN='Pass' then do;
DSTERM="Screening Passed" ;
DSDECOD=DSTERM;
DSCAT="DISPOSITION EVENT" ;

if LASTDAT ne '' then DSSTDTC=put(LASTDAT,??is8601da.);
DSDTC=DSSTDTC;
EPOCH='SCREENING';
output;
end;

If SCRN ne 'Pass' then do;
DSTERM="Screening Failed" ;
DSDECOD=DSTERM;
DSCAT="DISPOSITION EVENT" ;

if LASTDAT ne '' then DSSTDTC=put(LASTDAT,??is8601da.);

DSDTC=DSSTDTC;
EPOCH='SCREENING';
output;
end;

                                                   
If DSCOMP=1 then DO;
DSTERM="SUBJECT COMPLETED THROUGH STUDY DAY 43" ;
DSDECOD=DSTERM;
DSCAT="DISPOSITION EVENT" ;

if LASTDAT ne '' then DSSTDTC=put(LASTDAT,??is8601da.);

DSDTC=DSSTDTC;
EPOCH='TREATMENT';
output;
end;

If DSCOMP=2 then do; 
        
 if ETRMRS eq 1 then DSTERM="ADVERSE EVENT(S) (SERIOUS OR NON-SERIOUS)";
 if ETRMRS eq 2 then DSTERM="PARKINSON'S DISEASE PROGRESSION";
 if ETRMRS eq 3 then DSTERM="LACK OF EFFICACY (PDP)";
 if ETRMRS eq 4 then DSTERM="SUBJECT FAILS TO COMPLY WITH PROTOCOL REQUIREMENTS";
 if ETRMRS eq 5 then DSTERM="LOST TO FOLLOW-UP";
 if ETRMRS eq 6 then DSTERM="SUBJECT'S VOLUNTARY WITHDRAWAL OF CONSENT";
 if ETRMRS eq 7 then DSTERM="THE INVESTIGATOR DETERMINES THAT CONTINUATION IN THE STUDY WOULD BE DETRIMENTAL TO A SUBJECT'S WELL-BEING";
 if ETRMRS eq 8 then DSTERM="AT DISCRETION OF ACADIA";
 if ETRMRS eq 9 then DSTERM="DEATH";
 if ETRMRS eq 10 then DSTERM="FEMALE SUBJECT BECOMES PREGNANT"; 
 
DSDECOD=DSTERM;
DSCAT="DISPOSITION EVENT" ;

if LASTDAT ne '' then DSSTDTC=put(LASTDAT,??is8601da.);

DSDTC=DSSTDTC;
EPOCH='TREATMENT';
output;
end;
/* keep STUDYID DOMAIN USUBJID DSTERM DSDECOD DSCAT DSSTDTC DSDTC EPOCH COMPINC Specify ADDINFO; */
RUN;

/* INCO DATASET */
data ds4;
length USUBJID $40. DSTERM DSDECOD EPOCH DSSTDTC DSDTC COMPINC $200. ;
set raw.inco;

STUDYID = "ACP-103-020";
DOMAIN ="DS";
SUBJID =substr(SUBJECT,4,3);
SITEID =left(compress(SITE,"SITE"));
USUBJID =compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

IF  CONSDT NE '' THEN do; 
DSTERM="INFORMED CONSENT OBTAINED BY PATIENT" ;

DSDECOD=DSTERM;
DSCAT="PROTOCOL MILESTONE" ;

if ICFDATE ne '' then DSSTDTC=ICFDATE;

DSDTC=DSSTDTC;
EPOCH='SCREENING';
output;
end;
/* keep STUDYID DOMAIN USUBJID DSTERM DSDECOD DSCAT DSSTDTC DSDTC EPOCH; */
run;


data ds_all;
set ds1 ds2 ds3 ds4;
run;


proc sort data=ds_all;
by usubjid;
run;

proc sort data=sdtm.dm;
by usubjid;
run;

data ds_dm;
merge ds_all(in=a) sdtm.dm(in=b keep= usubjid rfstdtc);
by usubjid;

rfstdt=input(rfstdtc,??is8601da.);
DSSTDT=input(DSSTDTC,??is8601da.);

if DSSTDT ge rfstdt then DSSTDY=DSSTDT-rfstdt+1;
else DSSTDY=DSSTDT-rfstdt;
run;

%let keepvar=STUDYID DOMAIN USUBJID DSSEQ DSTERM DSDECOD DSCAT DSDTC DSSTDTC DSSTDY EPOCH;


proc sort data=ds_dm ;
by STUDYID USUBJID dsstdy DSDECOD DSSTDTC;
run;

data FINAL;
set ds_dm;
by STUDYID USUBJID dsstdy DSDECOD DSSTDTC;
if first.USUBJID then DSSEQ=1;
else DSSEQ+1;
run;



data sdtm.ds(label="Disposition");
retain &keepvar;
ATTRIB 
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
DSSEQ label = "Sequence Number" length = 8.
DSTERM label="Reported Term for the Disposition Event" length=$200.
DSDECOD label="Standardized Disposition Term" length=$200.
DSCAT label= "Category for Disposition Event" length= $200.
DSDTC label="Date/Time of Collection" length= $200.
DSSTDTC label="Date/Time of Collection" length= $200.
DSSTDY label="Study Day of Start of Disposition Event" length=8.
EPOCH label="Epoch" length=$200.;
;

set FINAL;
keep &keepvar;
run;

proc compare base=produc.ds compare=sdtm.ds listall;
run;

/* SUPPDS  */


data sdtm.suppdS(label=Supplemental Qualifiers for DS);
retain STUDYID RDOMAIN USUBJID IDVAR IDVARVAL QNAM QLABEL QVAL QORIG QEVAL;
LENGTH QLABEL QNAM QVAL $200.;
attrib  
	STUDYID  label='Study Identifier'                   length=$20.
	RDOMAIN  label='Related Domain Abbreviation'        length=$2.
	USUBJID  label='Unique Subject Identifier'          length=$40.
	IDVAR	 label='Identifying Variable'               length=$5.
	IDVARVAL label='Identifying Variable Value'         length=$3.
	QNAM     label='Qualifier Variable Name'            length=$200.
	QLABEL   label='Qualifier Variable Label'           length=$200.
	QVAL     label='Data Value'                         length=$200.
	QORIG    label='Origin'                             length=$3.
	QEVAL    label='Evaluator'                          length=$1.;
	
set FINAL(rename=(domain=rdomain));
keep STUDYID RDOMAIN USUBJID IDVAR IDVARVAL QNAM QLABEL QVAL QORIG QEVAL;

if COMPINC ne " " then DO;
IDVAR="DSSEQ";
IDVARVAL=DSSEQ;
QNAM="DSCOMPNC";
QLABEL="DS Complete or Incomplete";
QVAL=upcase(COMPINC);
QORIG='CRF';
QEVAL='';
output;
end;

if Specify ne " " then DO;
IDVAR="DSSEQ";
IDVARVAL=DSSEQ;
QNAM="DSAESPEC";
QLABEL="Specification of Primary Reason for Early Discontinuation";
QVAL=upcase(Specify);
QORIG='CRF';
QEVAL='';
output;
end;

if ADDINFO ne " " then DO;
IDVAR="DSSEQ";
IDVARVAL=DSSEQ;
QNAM="DSADDINFO";
QLABEL="Additional Information";
QVAL=upcase(ADDINFO);
QORIG='CRF';
QEVAL='';
output;
end;

if COMPINC ne " " then DO;
IDVAR="DSSEQ";
IDVARVAL=DSSEQ;
QNAM="DSCOMPNR";
QLABEL="RAND Complete or Incomplete";
QVAL=upcase(COMPINC);
QORIG='CRF';
QEVAL='';
output;
end;

if KITNUM ne ' ' then  DO;
IDVAR="DSSEQ";
IDVARVAL=DSSEQ;
QNAM="RANKITNO";
QLABEL="Randomization Kit Number";
QVAL=upcase(KITNUM);
QORIG='CRF';
QEVAL='';
output;
end;

if COMPINC ne " " then DO;
IDVAR="DSSEQ";
IDVARVAL=DSSEQ;
QNAM="DSCOMPNG";
QLABEL="GEN Complete or Incomplete";
QVAL=upcase(COMPINC);
QORIG='CRF';
QEVAL='';
output;
end;

RUN;





























