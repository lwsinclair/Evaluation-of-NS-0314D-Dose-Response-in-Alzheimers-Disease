************************************************;	
*	Smart Clinical								;
*	Client:			XYZ							;
*	Project:		ABCD						;
*	Program:	SDTM.SUPPDM						;
*   Date:		29Feb2024						;
*	Description: Crwation of DM dataset			;
*	Author: Sayan								;
*	SAS Verions:  9.4							;
*	Revision:									;
*	Comments:									;
************************************************;

libname raw "/home/u63430413/ACP-103-020/RAW";
libname sdtm "/home/u63430413/ACP-103-020/SDTM";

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
























