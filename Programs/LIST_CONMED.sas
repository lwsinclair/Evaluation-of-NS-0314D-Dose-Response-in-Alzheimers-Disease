libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF";

data TLF.CONMED;
LENGTH col2 $30.;
set adam.adCM;

where ITTFL = 'Y';

col1=catx('-',CMTRT,ADECOD);
ASTDTC=PUT(ASTDT,DATE11.);
AENDTC=PUT(AENDT,DATE11.);
col2=catx('/',ASTDTC,AENDTC);

keep col1 col2 SUBJID PRIORFL CONCOMFL FUPFL;
RUN;

/* PROC REPORT PROCEDURE */

options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Listings 2";
	title3 j=center"Listings of Concomitant medications";
	title4 j=center"Intent to treat Population";

	footnote1 j=l 'Data source:ADSL';
	footnote2 j=l "Program:list_CONMED.sas";


	proc report data = TLF.CONMED Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column  SUBJID col1 col2  PRIORFL CONCOMFL FUPFL;
		 
		define SUBJID / "Subject * ID" order style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col1     / "Conmed  taken/ * standard Coded term" style(column)=[ just=c cellwidth=1.04 in asis=on vjust=b];

		define col2 / "Dose start date/ * Dose end date"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
	
		define PRIORFL   / "Prior" style(header)=[just=C ]  style(column)=[protectspecialchars=off just=left cellwidth=1.62 in asis=on];
	 	define CONCOMFL     / "Ongoing" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	define FUPFL     / "Follow-up" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	
		compute before SUBJID;
			line '';
		endcomp;
		
	run;