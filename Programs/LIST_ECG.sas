libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF";

data TLF.ECG;
set adam.ADEG;

where SAFFL = 'Y';

col1=catx('-',USUBJID,SUBJID);
COL2=CATX('/',TRTP,TRTA);

keep col1 col2 TRTP TRTA PARAM AVALC ADT;
RUN;

/* PROC REPORT PROCEDURE */

options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Listings 3";
	title3 j=center"Listings of Vital signs";
	title4 j=center"Safety Population";

	footnote1 j=l 'Data source:ADSL';
	footnote2 j=l "Program:list_VITAL.sas";


	proc report data = TLF.ECG Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column  col1 col2  PARAM AVALC ADT;
		 
		define col1 / "Unique subject * identifier/Subject * ID" order style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col2     / "Planned Treatment/ * Actual Treatment" style(column)=[ just=c cellwidth=1.04 in asis=on vjust=b];

		
	
		define PARAM   / "Test Name" style(header)=[just=C ]  style(column)=[protectspecialchars=off just=left cellwidth=1.62 in asis=on];
	 	define AVALC     / "Results" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	define ADT     / "Test Date" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	
		compute before col1;
			line '';
		endcomp;
		
	run;