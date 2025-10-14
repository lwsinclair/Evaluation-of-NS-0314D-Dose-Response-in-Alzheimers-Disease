options validvarname=upcase;
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF/output";

/* Big N calculation */

proc freq data=adam.adsl noprint;
table trt01an*trt01a / out=BigN (drop=per: rename=(trt01an=trtan trt01a=trta count=BigN));
run;

data lb;
	set adam.adlb;
	where saffl = "Y" and parcat1="CHEMISTRY" and avisitn ne . and anl01fl="Y" and aphase="On-Treatment";
	keep trtan trta paramcd param avisitn avisit aval parcat1 usubjid;
	run;
	
proc sort data=lb out=lb1 nodupkey;
by trtan trta paramcd param avisitn avisit usubjid;
run; 

proc means data=lb1 noprint;
by trtan trta paramcd param avisitn avisit;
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
	

proc sort data=bigN;
by trtan trta;
run;

proc sort data=final;
by trtan trta;
run;

data tlf.otchemlb;
merge final bign;
by trtan trta;
run;

options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Table 2";
	title3 j=center"Summary of 	On-Treatment Chemestry values by visit";
	title4 j=center"Safety Population";

	footnote1 j=l 'Notes: Unscheduled visits are not a part of this summary';
	footnote2 j=l "Percentages are based on the number of subjects in each dose trta/group.";
	footnote3 j=l "Source: adam.adlb";

	proc report data = tlf.otchemlb Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column paramcd param trtan trta  avisitn avisit bigN _n  _mean _sd _median _min _max   ;
		
		define paramcd /  order noprint;
		define param  / "Parameter" order style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
		define trtan /  order noprint style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define trta  / "Treatment" order style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
        define avisitn /  order noprint;
        define avisit  / "Visit" style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
        define bigN  / "N" style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];
        
		define _n / "n"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define _min / "Min"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define _max / "Max"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define _mean / "Mean"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define _median / "Median"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define _sd / "SD"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		
		compute before trta;
			line '';
		endcomp;
		
	run;

