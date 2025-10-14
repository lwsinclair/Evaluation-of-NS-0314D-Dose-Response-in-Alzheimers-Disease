************************************************;	
*	PRCATICE							        ;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.TV    		                ;
*   Date:		29Feb2024						;
*	Description: Creation of TV dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;
options validvarname=upcase;
libname sdtm "/home/u63430413/ACP-103-020/SDTM";

proc import datafile="/home/u63430413/ACP-103-020/RAW/Trial design specification.xlsx" out=TV
DBMS=XLSX replace;
sheet="TV";
run;

data tv1;
set tv (rename=(VISITNUM=VISITNUM1));
VISITNUM = put(VISITNUM1,best.);
run;


data sdtm.tv(label= Trial Visits);
retain STUDYID DOMAIN VISITNUM VISIT ARMCD ARM TVSTRL ;
keep STUDYID DOMAIN VISITNUM VISIT ARMCD ARM TVSTRL ;
ATTRIB
STUDYID LABEL=" Study Identifier" LENGTH=$20.
DOMAIN LABEL="Domain Abbreviation" length=$2.
VISITNUM label= "Visit Number" length=$20.
VISIT label= "Visit Name" length=$200.
ARMCD label= " Planned Arm Code" length=$200.
ARM label="Description of Planned Arm" length=$200.
TVSTRL label="Visit Start Rule" length=$200.
;
set TV1; 
run; 