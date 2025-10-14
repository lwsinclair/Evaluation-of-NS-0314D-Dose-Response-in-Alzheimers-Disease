************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	   Q103SE               		;
*   Date:		29Feb2024						;
*	Description: Creation of SE dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

/* screening element */
data scrn;
length ETCD $200.;
set sdtm.sv;
where VISITNUM=10;
ELEMENT="SCREENING";
ETCD="SCRN";
SESTDTC=SVSTDTC;
SEENDTC=SVENDTC;
EPOCH="SCREENING";
TAETORD=1;
run;

/* TDRUGA TDRUGB element */


proc sort data=sdtm.sv out=sv1;
by USUBJID SVSTDTC VISITNUM;
where VISITNUM in(15,25,35,45) and SVSTDTC ne '';
RUN;


data dm_ACTtrt;
merge sv1(in=a) sdtm.dm(in=b keep=USUBJID ACTARMCD);
by usubjid;
if a and b;
run;

proc sort data=dm_acttrt ;
by usubjid;
run;

/* sestdtc / trt start element */

data drugab_st;
length ETCD $200.;
set dm_ACTtrt;
by USUBJID SVSTDTC VISITNUM;
if first.USUBJID;

if actarmcd eq "TDRUGA"  then do;
ELEMENT="DRUG A";
ETCD="DRUGA";
SESTDTC=SVSTDTC;
EPOCH="TREATMENT";
TAETORD=2;
output;
end;

if actarmcd eq "TDRUGB"  then do;
ELEMENT="DRUG B";
ETCD="DRUGB";
SESTDTC=SVSTDTC;
EPOCH="TREATMENT";
TAETORD=2;
output;
end;
run;

/* seendtc / trt enddt element */

data drugab_en;
length ETCD $200.;
set Dm_ACTtrt;
by USUBJID SVSTDTC VISITNUM;
if last.USUBJID;

if actarmcd eq "TDRUGA"  then do;
ELEMENT="DRUG A";
ETCD="DRUGA";
SEENDTC=SVENDTC;
EPOCH="TREATMENT";
TAETORD=2;
output;
end;

if actarmcd eq "TDRUGB"  then do;
ELEMENT="DRUG B";
ETCD="DRUGB";
SEENDTC=SVENDTC;
EPOCH="TREATMENT";
TAETORD=2;
output;
end;
run;

proc sort data=drugab_st ;
by USUBJID;
run;

proc sort data=drugab_en ;
by USUBJID;
run;

data drugAB;
merge drugab_st(in=a) drugab_en(in=b);
by USUBJID;
if a and b;
run;

/* follow_up element */

data fwp;
length ETCD $200.;
set sdtm.sv;
where VISITNUM=55;
ELEMENT="FOLLOW-UP";
ETCD="FWP";
SESTDTC=SVSTDTC;
SEENDTC=SVENDTC;
EPOCH="FOLLOW-UP";
TAETORD=3;
run;

/* as we deal with element value now we have to use interleave (use set statement) because we want to  */
/* merge the value */

proc sort data=scrn;
by USUBJID;
run;

proc sort data=drugAB;
by USUBJID;
run;

proc sort data=fwp;
by USUBJID;
run;

data et;
set scrn drugAB fwp;
by USUBJID;
DOMAIN='SE';
run;

/* STUDY DAY */

data dm;

set sdtm.dm;
keep USUBJID RFSTDTC;
run;

proc sort data=dm;
by USUBJID;
run;

proc sort data=et;
by USUBJID ;
run;

data STDY ;
merge ET(in=a) dm(in=b) ;
by USUBJID ;
if a and b ;

SESTDTC1=input(SESTDTC,is8601da.);
SEENDTC1=input(SEENDTC,is8601da.);
RFSTDTC1=input(RFSTDTC,is8601da.);



if SESTDTC1 ge RFSTDTC1 then SESTDY= SESTDTC1-RFSTDTC1+1;
else SESTDY= SESTDTC1-RFSTDTC1;

if SEENDTC1 ge RFSTDTC1 then SEENDY= SEENDTC1-RFSTDTC1+1;
else SEENDY= SEENDTC1-RFSTDTC1;

run;

proc sort data=stdy ;
by STUDYID USUBJID TAETORD ETCD SESTDTC ;
run;

data final;
set STDY;
by STUDYID USUBJID TAETORD ETCD SESTDTC ;
if first.USUBJID then SESEQ=1;
else SESEQ+1;
run;

%let keepvar STUDYID DOMAIN USUBJID SESEQ ETCD ELEMENT SESTDTC SEENDTC SESTDY SEENDY TAETORD EPOCH;

data sdtm.se(label='Subject Elements');
retain &keepvar;

attrib 
STUDYID label="Study Identifier"                         length=$20.
DOMAIN  label="Domain Abbreviation"                      length=$2.
USUBJID label="Unique Subject Identifier"                length=$40.
SESEQ   label="Sequence Number"                          length=8.
ETCD    label="Element Code"                             length=$200. 
ELEMENT label="Description of Element"                   length=$200.
SESTDTC label="Start Date/Time of Element"               length=$40.
SEENDTC label="End Date/Time of Element"                 length=$40.
SESTDY  label="Study Day of Start of Element"            length=8.
SEENDY  label="Study Day of End of Element"             length=8.
TAETORD label="Planned Order of Element within Arm"      length=8.
EPOCH   label="Epoch"                                    length=$200.;

set final;
keep &keepvar;
run;

proc compare base=produc.se compare=sdtm.se listall;
run;























