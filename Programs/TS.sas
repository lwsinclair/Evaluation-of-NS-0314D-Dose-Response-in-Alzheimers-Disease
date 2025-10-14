************************************************;	
*	PRCATICE							        ;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.TS		                	;
*   Date:		29Feb2024						;
*	Description: Creation of TS dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;
options validvarname=upcase;

libname sdtm "/home/u63430413/ACP-103-020/SDTM";

proc import datafile="/home/u63430413/ACP-103-020/RAW/Trial design specification.xlsx" out=TS
DBMS=XLSX replace;
sheet="TS";
run;
data TS1 ;
length TSPARM TSSEQ $8. ;
set ts(rename=(TSSEQ=TSSEQ1 TSPARM=TSPARM1));
TSPARM=TSPARM1;
TSVALCD="";
TSVCDREF="";
TSVCDVER="";
TSSEQ = put(TSSEQ1,best.);
run;

data SDTM.TS(label=" Trial Summary");
retain STUDYID DOMAIN TSSEQ TSPARMCD TSPARM TSVAL TSVALCD TSVCDREF TSVCDVER;
attrib 
STUDYID label="Study Identifier" length=$20.
DOMAIN label="Domain Abbreviation" length=$2.
TSSEQ label="Sequence Number" length=$8.
TSPARMCD label=" Trial Summary Parameter Short Name" length=$8.
TSPARM label="Trial Summary Parameter" length=$8.
TSVAL label="Parameter Value" length=$200.
TSVALCD label="Parameter Value Code" length=$20.
TSVCDREF label=" Name of the Reference Terminology" length=$20.
TSVCDVER label="Version of the Reference Terminology" length=$20.
;
set TS1;
run;




