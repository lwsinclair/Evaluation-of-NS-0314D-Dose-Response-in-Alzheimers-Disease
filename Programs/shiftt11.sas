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

data lb;
	set adam.adlb;
	where saffl ='Y' and anl01fl='Y' and parcat1='URINALYSIS' and shift1 ne '' and avisitn not in (1,.);
	keep usubjid trta trtan trtp trtpn parcat1 param paramcd avisitn avisit shift1 shift1n ;
	run;
	
proc sort data=lb out=subji nodupkey;
by trtan trta  avisitn avisit paramcd param  shift1n shift1 usubjid;
run;
	
proc freq data=subji noprint;
table trtan*trta*avisitn*avisit*paramcd*param*shift1n*shift1/out=subji2 (drop=percent);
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
	
proc sort data=count out=all2;
by avisitn avisit paramcd param shift1n shift1;
run;
	
proc transpose data=all2 out=all3 ( drop=_NAME_) prefix=col;
by avisitn avisit paramcd param shift1n shift1;
id trtan;
var npct;
run;

	
data tlf.shift;
	set all3;
	
	if col1='' then col1=0;
	if col2='' then col2=0;
	if col3='' then col3=0;
	if col4='' then col4=0;
	
	col1=strip(col1);
	col2=strip(col2);
	col3=strip(col3);
	col4=strip(col4);
run;
	
options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Table 11";
	title3 j=center"Summary of shift for Urinalysis Results by Abnormal/Normal Criteria Post-Baseline Relative to Baseline-Safety";
	title4 j=center"Safety Population";

	footnote1 j=l 'Notes: Unscheduled visits are not a part of this summary';
	footnote2 j=l "Percentages are based on the number of subjects in each dose trta/group.";
	footnote3 j=l "Source: adam.adae";

	proc report data = tlf.shift Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column avisitn avisit paramcd param  shift1n shift1  col1 col2 col3 col4 ;
		 
		define avisitn /  order noprint style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		
		define avisit  / "Planned Visit" order style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
		define paramcd /  order noprint;
		define param  / "Parameter" order style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
		define shift1n /  order noprint;
		define shift1  / "Shift" style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
		
		define col1 / "AB-5365 * 50 mg QD * &tot1 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col2 / "AB-5365 * 100 mg QD * &tot2 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col3 / "AB-5365 * 250 mg QD * &tot3 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col4 / "AB-5365 * 450 mg QD * &tot4 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		
		
		compute before avisitn;
			line '';
		endcomp;
		
	run;	
	