************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	   Q103SV               		;
*   Date:		29Feb2024						;
*	Description: Creation of SV dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;


libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";
libname produc "/home/u63430413/pr";

OPTIONS VALIDVARNAME=upcase;

proc sql;
create table uniq_VSTDT as
select distinct(VSTDT)
from raw.visit;
quit;

Data SV1;
length visit $20. USUBJID $40.;
set raw.visit;
STUDYID= "ACP-103-020";
DOMAIN="SV";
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

if VISITDT ne '' then SVSTDTC=put(input(VISITDT,date11.),is8601da.);
SVENDTC=SVSTDTC;

keep STUDYID DOMAIN  USUBJID visit SVSTDTC SVENDTC visitnum  ;
run;


/* 	Unscheduled visit */
proc sort data=sv1 out=sv1_ ;
by  USUBJID SVSTDTC visitnum ;
run; 

data sv2(rename=(visitnum1=visitnum visit1=visit));
set sv1_ ;
by  USUBJID SVSTDTC visitnum ;
retain visitnum1;

/* planed visit */
if visitnum ne . then do;
visitnum1=visitnum;
visit1=visit;

end;

/* unplaned visit */

if visitnum eq . then do;
visitnum1=visitnum1+0.01;
visit1=strip(visit)||''||strip(put(visitnum1,best.));
end; 
drop visit visitnum;
run;

data dm;

set sdtm.dm;
keep USUBJID RFSTDTC;
run;

proc sort data=dm ;
by USUBJID;
run;

proc sort data=sv2 ;
by USUBJID VISITNUM;
run;

data sv_m_sv ;
merge sv2(in=a) dm(in=b) ;
by USUBJID ;
if a and b ;

SVSTDTC1=input(SVSTDTC,is8601da.);
SVENDTC1=input(SVENDTC,is8601da.);
RFSTDTC1=input(RFSTDTC,is8601da.);


if SVSTDTC1 ge RFSTDTC1 then SVSTDY= SVSTDTC1-RFSTDTC1+1;
else SVSTDY= SVSTDTC1-RFSTDTC1;

if SVENDTC1 ge RFSTDTC1 then SVENDY= SVENDTC1-RFSTDTC1+1;
else SVENDY= SVENDTC1-RFSTDTC1;

if visitnum = 10 then EPOCH ="SCREENING";
else if 15 le visitnum le 45 then EPOCH ="TREATMENT"; 
else if visitnum = 55 then EPOCH ="FOLLOW-UP";
else EPOCH ='';
run;

%let keep = STUDYID DOMAIN USUBJID VISITNUM VISIT  SVSTDTC SVENDTC SVSTDY SVENDY EPOCH;


data sdtm.sv (label="Subject Visits");
retain &keep;
attrib 
STUDYID   label= 'Study Identifier'             	            length=$20.
DOMAIN    label='Domain Abbreviation'               	        length=$2.
USUBJID   label='Unique Subject Identifier'         		    length=$40.
VISITNUM  label='Visit Number'                                 length=8.
VISIT 	  label='Visit Name'                                    length=$20.
SVSTDTC   label='Start Date/Time of Visit'                      length=$40.
SVENDTC   label='End Date/Time of Visit'                        length=$40.  
SVSTDY    label='Study Day of Start of Visit'                   length=8.
SVENDY    label='Study Day of End of Visit'                     length=8.
EPOCH     label='Epoch'                                         length=$40.;
set sv_m_sv;
keep &keep;
run;


proc compare base=produc.sv compare=sdtm.sv listall;
run;



























