libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF";

data TLF.Idemo;
set adam.adsl;

where SAFFL = 'Y';

col1=catx('/',siteid,usubjid,subjid);
col2=catx('/',age,sex,race);

keep col1 col2 trt01AN TRT01A RFICDT BRTHDT AGEGR1 AGEGR1N HEIGHTBL BMIBL WEIGHTBL;
RUN;

/* PROC REPORT PROCEDURE */

options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Listings 1";
	title3 j=center"Demographics and Baseline characterstics";
	title4 j=center"Safety Population";

	footnote1 j=l 'Data source:ADSL';
	footnote2 j=l "Program:list_demo.sas";


	proc report data = tlf.ldemo Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column  col1 col2 trt01an trt01a RFICDT BRTHDT AGEGR1N AGEGR1  heightbl weightbl bmibl ;
		 
		define col1 / "Site id/unique subject identifier/subject id." order style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col2     / "Age/Sex/Race" style(column)=[ just=c cellwidth=1.04 in asis=on vjust=b];
		define trt01an / noprint order ;
		define trt01a / "Treatment"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
	
		define RFICDT   / "Inform Consent Date" style(header)=[just=l ]  style(column)=[protectspecialchars=off just=left cellwidth=1.62 in asis=on];
	 	define BRTHDT     / "Date of Birth"  style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	define AGEGR1N     / noprint order ;
	 	define AGEGR1     / "Age Category" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	    define weightbl     / "Weight|(Kg) * at Baseline" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	define heightbl     / "Height|(Inch) * at Baseline" style(column)=[cellwidth=1.04 in asis=on vjust=b];
	 	define bmibl     / "BMI * at Baseline" style(column)=[cellwidth=1.04 in asis=on vjust=b];

		compute before col1;
			line '';
		endcomp;
		
	run;