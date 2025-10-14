options validvarname=upcase;
libname ADAM "/home/u63430413/ACP-103-020/ADAM/OUTPUT";
libname TLF "/home/u63430413/ACP-103-020/TLF/output";

proc format;
 value main_ord 1='Sex'
 				2='Age(years)'
 				3='Age grouping'
 				4='Race'
 				5='Ethinicity'
 				6='Height (cm)'
 				7='Weight (kg)'
 				8='Body Mass Index (BMI) (KG/m2)';
 				run;

proc sql noprint;
	select count(distinct usubjid) into: tot1 from adam.adsl where saffl='Y' and trt01an=1;
	select count(distinct usubjid) into: tot2 from adam.adsl where saffl='Y' and trt01an=2;
	select count(distinct usubjid) into: tot3 from adam.adsl where saffl='Y' and trt01an=3;
	select count(distinct usubjid) into: tot4 from adam.adsl where saffl='Y' and trt01an=4;
quit;

%let total=%sysevalf(&tot1+&tot2+&tot3+&tot4);

%put &total;

data ad;
	set adam.adsl;
	where saffl="Y";
	keep TRT01: ASEX ASEXN AGE  AGEGR1 AGEGR1N RACE RACEN ETHNIC ETHNICN 
	WEIGHTBL HEIGHTBL BMIBL USUBJID;
	run;
	
data ad1;
	set ad;

/* for charecter variable */

/* sex */
	if asexn ne "" then do;
	dummy_ord = 1;
	dummy_freq = asex;
	ord=asexn;
	dummy_mean = .;
	output;
	end;

/* AGEGR1 */

	if AGEGR1 ne "" then do;
	dummy_ord = 3;
	dummy_freq = AGEGR1;
	ord=AGEGR1N;
	dummy_mean = .;
	output;
	end;
	
/* RACE */
	if RACE ne "" then do;
	dummy_ord = 4;
	dummy_freq = RACE;
	ord=RACEN;
	dummy_mean = .;
	output;
	end;

/* ETHNIC */
	if ETHNIC ne "" then do;
	dummy_ord = 5;
	dummy_freq = ETHNIC;
	ord=ETHNICN;
	dummy_mean = .;
	output;
	end;
	
/* for numeric variable */
/* AGE	 */
	if AGE ne "" then do;
	dummy_ord = 2;
	dummy_freq = "";
	dummy_mean = AGE;
	output;
	end;
	
/* HEIGHTBL */
	if HEIGHTBL ne "" then do;
	dummy_ord = 6;
	dummy_freq = "";
	dummy_mean = HEIGHTBL;
	output;
	end;

/* WEIGHTBL */

	if WEIGHTBL ne "" then do;
	dummy_ord = 7;
	dummy_freq = "";
	dummy_mean = WEIGHTBL;
	output;
	end;
	
/* BMIBL	 */

	if BMIBL ne "" then do;
	dummy_ord = 8;
	dummy_freq = "";
	dummy_mean = BMIBL;
	output;
	end;
run;

proc sort data=ad1 out=ad2;
by trt01an trt01a dummy_ord ord dummy_freq usubjid;
run;

proc freq data=ad2 noprint;
table trt01an*trt01a*dummy_ord*ord*dummy_freq / out=ad3 (drop=per:);
where dummy_freq ne '';
run;

data ad4;
	set ad3;
	
	
	if count ne . and trt01an=1 then PCT=(count / &tot1)*100;
	if count ne . and trt01an=2 then PCT=(count / &tot2)*100;
	if count ne . and trt01an=3 then PCT=(count / &tot3)*100;
	if count ne . and trt01an=4 then PCT=(count / &tot4)*100;
	
	pct1=round(pct,0.01);
	
	if pct1 ne . then NPCT = strip(put (count,best.) || "  (" || strip(put(pct1,best.)) || ")");
	run;

proc sort data=ad4 out=ad5;
by dummy_ord ord;
run;

proc transpose data=ad5 out= ad6 prefix=col;
by dummy_ord ord;
id trt01an;
var npct;
run;


/* for numeric variables */

proc sort data=ad1 out=ad7;
by trt01an trt01a dummy_ord;
run; 

proc means data=ad7 noprint;
by trt01an trt01a dummy_ord;
var   dummy_mean;
where dummy_mean ne .;
output out=ad8  n=n mean=mean std=sd median=median min=min max=max;
run; 

data ad9;
	set ad8;
	if n ne . then _1_n=put(n,best.);
	if min ne . then _6_min=put(min,8.);else _5_min="     -";
	if max ne . then _5_max=put(max,8.);else _6_max="     -";
	if mean ne . then _2_mean=put(mean,8.1); else _2_mean="     -";
	if median ne . then _4_median=put(median,8.1);else _4_median="     -";
	if sd ne . then _3_sd=put(sd,8.2);else _3_sd="    -";
run;

proc sort data=ad9 out=ad10;
by dummy_ord;
run;

proc transpose data=ad10 out=ad11 prefix=col;
by dummy_ord;
id trt01an ;
var _1_n _6_min _5_max _2_mean _4_median _3_sd;
run;

data ad12(drop=_name_);
length _name_ $50.;
	set ad11;
	ord=input(scan(_name_,1,'_'),best.);
	run;

data all;
	set ad6 ad12;
	
	if col1 eq '' then col1 =0;
	if col2 eq '' then col2 =0;
	if col3 eq '' then col3 =0;
	if col4 eq '' then col4 =0;
	
	c1=input(scan(col1,1,'('),best.);
	c2=input(scan(col2,1,'('),best.);
	c3=input(scan(col3,1,'('),best.);
	c4=input(scan(col4,1,'('),best.);
	
	total=sum(c1,c2,c3,c4);
	if total ne .  then PCT1=put((total / &total*100),5.1);
	if dummy_ord not in (2,6,7,8) then final_total= strip(total|| ' (' || pct1||')');
	else final_total= strip(total);
	run;
	
data all1;
length label main_ord $80.;
	set all;
	
	if dummy_ord =1 then do;
		if ord=1 then Label='Male';
			else if ord=2 then label='Female';
	end;
		
	if dummy_ord =3 then do; 
		if ord=2 then Label='>=40, <65';
			else if ord=3 then label='>=65, <=75';
			else if ord=4 then label='>75';
	end;
	
	if dummy_ord =4 then do; 
		if ord=1 then label='WHITE';
			else if ord=2 then label='BLACK OR AFRICAN AMERICAN';
	end;
	
	if dummy_ord =5 then do; 
		if ord=1 then label='HISPANIC OR LATINO';
			else if ord=2 then label='NOT HISPANIC OR LATINO';
	end;

	else if dummy_ord not in (1, 3, 4, 5) then do;
		if ord=1 then label='n';
			else if ord=2 then label='Mean';
			else if ord=3 then label='SD';
			else if ord=4 then label='Median';
			else if ord=5 then label='Max';
			else if ord=6 then label='Min';
	end;
	
	main_ord=put(dummy_ord,main_ord.);
	
		run;
		
proc sort data=all1 out=all3;
by dummy_ord ord;
run;
		
data tlf.demg;
	set all3;
	by dummy_ord ord;
	col1=strip(col1);
	col2=strip(col2);
	col3=strip(col3);
	col4=strip(col4);
	label='     '||label;
	output;
	
		if first.dummy_ord then do;
			ord=0;
			label= main_ord;
			call missing(col1, col2, col3,col4);
			output;
			end;
		
			run;

	
options orientation=landscape nonumber nodate nofmterr missing='' nonumber;
	ods escapechar = '~';
	options nodate nobyline nonumber formchar="|_---|+|---+=|-/\*><" charcode;
	title1 j=left"Protocol PROD-1234" j=right"&sysdate9";
	title2 j=center"Table 1";
	title3 j=center"Summary of Demographics and Baseline characterstics";
	title4 j=center"Safety Population";

	footnote1 j=l 'Notes: Table present number and percentage of subjects {n(%)} and number of events(E)';
	footnote2 j=l "Percentages are based on the number of subjects in each dose trta/group.";
	footnote3 j=l "Source: adam.adsl";

	proc report data = tlf.demg Missing headline headskip nowd split='*' style(report)={outputwidth = 100%}
		style(header)=[just=c ] 
		style(column)=[protectspecialchars=off just=l];

		column dummy_ord ord label  col1 col2 col3 col4 final_total ;
		 
		define dummy_ord /  order noprint style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define ord /  order noprint;
		define label  / "" style(column)=[ just=l cellwidth=1.04 in asis=on vjust=b];

		define col1 / "AB-5365 * 50 mg QD * N=&tot1 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col2 / "AB-5365 * 100 mg QD * N=&tot2 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col3 / "AB-5365 * 250 mg QD * N=&tot3 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define col4 / "AB-5365 * 450 mg QD * N=&tot4 * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		define final_total / "Total * N=&total * n (%)"  style(column)=[cellwidth=1.04 in asis=on  vjust=b];
		
		compute before dummy_ord;
			line '';
		endcomp;
		
	run;


















