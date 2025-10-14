options validvarname=upcase;
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF/output";


proc sql noprint;
	select count(distinct usubjid) into: tot1 from adam.adsl where saffl='Y' and trt01an=1;
	select count(distinct usubjid) into: tot2 from adam.adsl where saffl='Y' and trt01an=2;
	select count(distinct usubjid) into: tot3 from adam.adsl where saffl='Y' and trt01an=3;
	select count(distinct usubjid) into: tot4 from adam.adsl where saffl='Y' and trt01an=4;
quit;

%put &tot1;
%put &tot2;
%put &tot3;
%put &tot4;

data cm;
	set adam.adcm;
	where saffl='Y' and adecod ne '';
	keep cmcat adecod trt: usubjid;
	run;
	
proc sort data=cm out=subji nodupkey;
by trtan trta  cmcat usubjid;
run;
	
proc freq data=subji noprint;
table trtan*trta*cmcat/out=subji2 (drop=percent);
run;


data count;
	set subji2 ;
	
	if count ne . and trtan=1 then PCT=(count / &tot1)*100;
	if count ne . and trtan=2 then PCT=(count / &tot2)*100;
	if count ne . and trtan=3 then PCT=(count / &tot3)*100;
	if count ne . and trtan=4 then PCT=(count / &tot4)*100;
	
	pct1=round(pct,0.01);
	
	if pct1 ne . then NPCT = strip(put (count,best.) || "  (" || strip(put(pct1,best.)) || ")");
	run;
	
proc sort data=cm out=subji1 nodupkey;
by trtan trta  cmcat adecod usubjid;
run;

proc freq data=subji1 noprint;
table trtan*trta*cmcat*adecod/out=subji3 (drop=percent);
run;

data count1;
	set subji3 ;
	
	if count ne . and trtan=1 then PCT=(count / &tot1)*100;
	if count ne . and trtan=2 then PCT=(count / &tot2)*100;
	if count ne . and trtan=3 then PCT=(count / &tot3)*100;
	if count ne . and trtan=4 then PCT=(count / &tot4)*100;
	
	pct1=round(pct,0.01);
	
	if pct1 ne . then NPCT = strip(put (count,best.) || "  (" || strip(put(pct1,best.)) || ")");
	run;

data all;
	set count count1;
	run;
	
proc sort data=all out=all2;
by cmcat adecod;
run;
	
proc transpose data=all2 out=all3 ( drop=_NAME_) prefix=col;
by cmcat adecod;
id trtan;
var npct;
run;	
	
data tlf.cmt;
	set all3;
	by  cmcat adecod;
	
	if col1='' then col1=0;
	if col2='' then col2=0;
	if col3='' then col3=0;
	if col4='' then col4=0;
	
	col1=strip(col1);
	col2=strip(col2);
	col3=strip(col3);
	col4=strip(col4);

if first.cmcat then Label=strip(cmcat);
	else label= '   ' || strip(adecod);
	keep  label cmcat adecod col:;
	run;
		
options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Table 8";
	title3 j=center"Summary of Concomitant Mediactions";
	title4 j=center"Safety Population";

	footnote1 j=l 'Notes: Unscheduled visits are not a part of this summary';
	footnote2 j=l "Percentages are based on the number of subjects in each dose trta/group.";
	footnote3 j=l "Source: adam.adae";

	proc report data = tlf.cmt Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column  cmcat label  col1 col2 col3 col4 ;
		 
		define cmcat  / order noprint ;
		define label  / "Category * Classification [1]" style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
		
		define col1 / "AB-5365 * 50 mg QD * &tot1 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col2 / "AB-5365 * 100 mg QD * &tot2 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col3 / "AB-5365 * 250 mg QD * &tot3 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col4 / "AB-5365 * 450 mg QD * &tot4 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		
		
		compute before cmcat;
			line '';
		endcomp;
		
	run;	
	
	