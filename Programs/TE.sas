************************************************;	
*	PRCATICE							        ;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.TE			                ;
*   Date:		29Feb2024						;
*	Description: Creation of TE dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;
options validvarname=upcase;
libname sdtm "/home/u63430413/ACP-103-020/SDTM";

proc import datafile="/home/u63430413/ACP-103-020/RAW/Trial design specification.xlsx" out=TE
DBMS=XLSX replace;
sheet="TE";
run;

data sdtm.te(label="Trial Elements");
retain STUDYID DOMAIN ETCD ELEMENT TESTRL TEENRL;

attrib 
STUDYID label=" Study Identifie" length=$20.
DOMAIN label=" Domain Abbreviation" length=$2.
ETCD label=" Element Code" length=$20.
ELEMENT label=" Description of Element" length=$200.
TESTRL label=" Rule for Start of Element" length=$200.
TEENRL label=" Rule for End of Element" length=$200.
;
set te;
run;














