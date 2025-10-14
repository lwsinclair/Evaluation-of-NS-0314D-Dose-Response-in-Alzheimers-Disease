************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	Q103MH              			;
*   Date:		14MAR2024						;
*	Description: Creation of MH & SUPPMH dataset;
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

data MH1;
length  USUBJID $40. MHBODSYS $200.;
set raw.MH;

STUDYID= "ACP-103-020";
DOMAIN="MH";
SUBJID=substr(SUBJECT,4,3);
SITEID=left(compress(SITE,"SITE"));
USUBJID=compress(STUDYID || '-' || SITEID|| '-' || SUBJID);

MHREFID=MHSEQ;
MHTERM=MHCOND;

MHMM1=PUT(MHMM,Z2.);
MHYY1=PUT(MHYY,Z4.);
MHSTDTC =COMPRESS(MHYY1||"-"||MHMM1);


if MHTERM ne " " then MHCAT="General Medical History";

MHDECOD=MHTERM;

if BDYSYS ne " " then do;
 if BDYSYS eq 1 then MHBODSYS="Dermatological" ;                                                                                         
 if BDYSYS eq 2 then MHBODSYS="HEENT";                                                                                        
 if BDYSYS eq 3 then MHBODSYS="Respiratory" ;                                                                                            
 if BDYSYS eq 4 then MHBODSYS="Cardiovascular" ;                                                                                         
 if BDYSYS eq 5 then MHBODSYS="Gastrointestinal"  ;                                                                                      
 if BDYSYS eq 6 then MHBODSYS="Endocrine/metabolic"  ;                                                                                   
 if BDYSYS eq 7 then MHBODSYS="Genitourinary" ;                                                                                          
 if BDYSYS eq 8 then MHBODSYS="Neurological"   ;                                                                                         
 if BDYSYS eq 9 then MHBODSYS="Blood/Lymphatic"  ;                                                                                       
 if BDYSYS eq 10 then MHBODSYS="Musculoskeletal" ;                                                                                       
 if BDYSYS eq 11 then MHBODSYS="Allergies" ;                                                                                             
 if BDYSYS eq 12 then MHBODSYS="Psychiatric" ;                                                                                           
 if BDYSYS eq 13 then MHBODSYS="Surgical" ;                                                                                              
 if BDYSYS eq 14 then MHBODSYS="Other";
end;

if MHONGO eq 1 then MHENRTPT="ONGOING";

keep STUDYID DOMAIN SUBJID SITEID USUBJID MHREFID MHTERM MHSTDTC MHCAT MHDECOD MHBODSYS MHENRTPT;
RUN;

proc sort data=mh1;
by usubjid;
run;

data mh2;
merge mh1(in=a) sdtm.dm(in=b keep= usubjid rfstdtc);
by usubjid;
if a and b;


MHSTDT =input(MHSTDTC,??is8601da.);
rfstdt=input(rfstdtc,??is8601da.);

if rfstdt ne . and MHSTDT ne . then do; 
if MHSTDT ge rfstdt then mhstdy=MHSTDT-rfstdt+1;
else mhstdy=MHSTDT-rfstdt;
end;
run;

/* study day */
 %include "/home/u63430413/ACP-103-020/MACRO/macro.sas" /source2; /* scource2 is use for print the macro in log */

%seq(dom=mh,var=STUDYID USUBJID MHDECOD);

%let keepvar= STUDYID DOMAIN USUBJID MHSEQ MHREFID MHTERM MHSTDTC MHCAT MHDECOD MHBODSYS MHENRTPT MHSTDY;

data sdtm.MH (label="Medical History");
retain &keepvar;
attrib 
STUDYID label = "Study Identifier" length = $20.
DOMAIN label = "Domain Abbreviation" length = $2. 
USUBJID label = "Unique Subject Identifier" length = $40. 
MHSEQ label = "Sequence Number" length = 8.
MHREFID label="Reference ID" length=8.
MHTERM label="Reported Term for the Medical History" length=$200.
MHDECOD label="Standard Term for the Medical History" length=$200.
MHSTDTC label="Start Date/Time of Medical History Event" length=$200.
MHCAT label="Category for Medical History" length=$200.
MHBODSYS label="Body System or Organ Class" length=$200.
MHENRTPT label="End Relative to Reference Time Point" length=$200.
MHSTDY label="Study Day of Start of MH" length=8.;

set &syslast;
keep &keepvar;
run;

proc compare BASE=PRODUC.MH COMPARE=SDTM.MH LISTALL;
RUN;


































