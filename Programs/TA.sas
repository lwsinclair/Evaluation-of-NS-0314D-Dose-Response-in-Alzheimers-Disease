************************************************;	
*	PRCATICE							        ;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.TA			                ;
*   Date:		29Feb2024						;
*	Description: Creation of TA dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;
options validvarname=upcase;
libname sdtm "/home/u63430413/ACP-103-020/SDTM";

proc import datafile="/home/u63430413/ACP-103-020/RAW/Trial design specification.xlsx" out=TA
DBMS=XLSX replace;
sheet="TA";
run;

data SDTM.TA(LABEL="Trial Arms");
retain STUDYID DOMAIN ARMCD ARM TAERORD ETCD ELEMENT TABRANCH TATRANS EPOCH;
attrib 
STUDYID label= " Study Identifier" length= $20.
DOMAIN label="Domain Abbreviation" LENGTH= $2.
ARMCD label="Planned Arm Code" length=$20.
ARM  label="Planned Arm" length=$100.
TAERORD label="Planned Order of Element Within Arm" length=$8.
ETCD label="Element Code" length=$100.
ELEMENT label="Description of Element" length=$100.
TABRANCH label=" Branch" length=$100.
TATRANS label=" Transition Rule" length=$100.
EPOCH label="Epoch" length=$60.
;
set ta;
run;


























