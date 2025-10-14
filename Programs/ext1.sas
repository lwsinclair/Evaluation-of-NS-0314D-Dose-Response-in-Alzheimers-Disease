options validvarname=upcase;
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF/output";

proc sql noprint;
	select count(distinct usubjid) into: tot1 from adam.adsl where saffl='Y' and trt01an=1;
	select count(distinct usubjid) into: tot2 from adam.adsl where saffl='Y' and trt01an=2;
	select count(distinct usubjid) into: tot3 from adam.adsl where saffl='Y' and trt01an=3;
	select count(distinct usubjid) into: tot4 from adam.adsl where saffl='Y' and trt01an=4;
quit;

data ex;
	set adam.adex;
	where saffl ="Y"  and paramcd in ("AVGDAYDS","NUMDOSE","TOTEXP","TRTDUR");
	keep trtan trta paramcd param aval usubjid;
	run;
	
	proc sort data=ex out=ex1 ;
by trtan trta paramcd param usubjid;
run; 
	
proc means data=ex1 noprint;
by trtan trta paramcd param;
var aval;
output out= statlb  n=n mean=mean std=sd min=min max=max Median=Median;
run;

data final;
	set statlb;
	if n ne . then _n=put(n,best.);
	if min ne . then _min=put(min,8.);else _min="     -";
	if max ne . then _max=put(max,8.);else _min="     -";
	if mean ne . then _mean=put(mean,8.1); else _mean="     -";
	if median ne . then _median=put(median,8.1);else _median="     -";
	if sd ne . then _sd=put(sd,8.2);else _sd="    -";
	run;
	
proc sort data=final out=final1;
by paramcd param;
run;
	
proc transpose data=final1 out=final2 prefix=col;
by paramcd param ;
id trtan;
var _n _mean _median _sd _min _max;
run;

DATA TLF.FINAL4;
LENGTH LABEL $20.;
	SET FINAL2;
	IF _NAME_ ="_N" THEN LABEL="n";
	ELSE IF _NAME_ ="_MIN" THEN LABEL="MIN";
	ELSE IF _NAME_ ="_MAX" THEN LABEL="MAX";
	ELSE IF _NAME_ ="_MEAN" THEN LABEL="MEAN";
	ELSE IF _NAME_ ="_MEDIAN" THEN LABEL="MEDIAN";
	ELSE IF _NAME_ ="_SD" THEN LABEL="SD";
	RUN;
	
options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Table 8";
	title3 j=center"Summary of Exposure by Dose Cohort";
	title4 j=center"Safety Population";

	footnote1 j=l 'Notes: Unscheduled visits are not a part of this summary';
	footnote2 j=l "Percentages are based on the number of subjects in each dose trta/group.";
	footnote3 j=l "Source: adam.adae";

	proc report data = tlf.final4 Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column paramcd param label  col1 col2 col3 col4 ;
		 
		define paramcd /  order noprint style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define param  / "Parameter" order style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
		
		define label  / " " style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];

		define col1 / "AB-5365 * 50 mg QD * &tot1 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col2 / "AB-5365 * 100 mg QD * &tot2 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col3 / "AB-5365 * 250 mg QD * &tot3 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col4 / "AB-5365 * 450 mg QD * &tot4 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		
		
		compute before paramcd;
			line '';
		endcomp;
		
	run;
	
	
	
