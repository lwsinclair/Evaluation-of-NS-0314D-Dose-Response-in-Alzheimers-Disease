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
	where saffl ='Y' and parcat1='Urinalysis';
	keep usubjid trta trtan trtp trtpn avisit avisitn param shift1 shift1n ;
	run;