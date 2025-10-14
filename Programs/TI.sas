************************************************;	
*	PRCATICE							        ;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.TI			                ;
*   Date:		29Feb2024						;
*	Description: Creation of TI dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;
options validvarname=upcase; 
libname sdtm "/home/u63430413/ACP-103-020/SDTM";

proc import datafile="/home/u63430413/ACP-103-020/RAW/Trial design specification.xlsx" out=TI
DBMS=XLSX replace;
sheet="TI"
;
run;

data SDTM.TI(label="Trial Inclusion/Exclusion Criteria");
retain STUDYID DOMAIN IETESTCD IETEST IECAT ;
keep STUDYID DOMAIN IETESTCD IETEST IECAT ;
attrib 
STUDYID label=" Study Identifier" length=$20.
DOMAIN label="Domain Abbreviation" length=$2.
IETESTCD label="Incl/Excl Criterion Short Name"  length=$20.
IETEST label="Inclusion/Exclusion Criterion" length=$200.
IECAT label="Inclusion/Exclusion Category" length=$20.
;
set ti;
run;










