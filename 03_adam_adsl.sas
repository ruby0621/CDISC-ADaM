proc printto log="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\Log\03_adam_adsl.txt" new;
run;
%include;

/*******************************************************************************
* Program Name : 03_adam_adsl.sas
* Purpose      : ADSL
* Author       : Chun-Ju (Ruby) Yang
* Date         : 2026-12-21
* Input        : SDTM.DM, SDTM.SUPPDM, SDTM.XP
* Output       : ADaM.ADSL
*******************************************************************************/

libname SDTM "C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\SDTM";
libname ADAM "C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\ADaM";
libname QC "C:\Users\法睧\OneDrive\\Coursera\SAS clinical trial programmer\Practice\ADaM";

%let file=C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\ADAM_variables.xlsx;
%let sheet=VARIABLE_METADATA;
%let datatype=xlsx;


/*ADAM: empty dataset*/
%macro make_empty_dataset(dataset);

    proc import datafile="&file" out=_temp dbms=&datatype replace;
    sheet="&sheet";
    run;

    proc sort data=_temp;
	where domain = "&dataset";
    by varnum;	  
    run;

    %global &dataset.allvariables;/*list of variables*/
    data _null_;
    set _temp nobs=nobs end=eof;/*nobs: number of variables; eof: last row -> eof=1*/

     if _n_=1 then
        call symput("vars", compress(put(nobs,3.)));
        call symputx('var'    || compress(put(_n_, 3.)), variable);
        call symputx('label'  || compress(put(_n_, 3.)), label);
        call symputx('length' || compress(put(_n_, 3.)), put(length, 3.));

        if upcase(type) in ("INTEGER", "FLOAT") then call symputx('type' || compress(put(_n_, 3.)), "");
        else if upcase(type) in ("TEXT", "DATE", "DATETIME", "TIME") then call symputx('type' || compress(put(_n_, 3.)), "$");
        else put "ERR" "OR: not using a valid ODM type.  " type=;

        length allvariables $ 32767;	 
        retain allvariables;		
        allvariables = compress(allvariables) || "|" || left(variable); 
        if eof then call symputx(upcase(compress("&dataset" || 'ALLVARIABLES')),  left(trim(translate(allvariables," ","|"))));
    run;
     
    data EMPTY_&dataset;
        %do i=1 %to &vars;           
           attrib &&var&i label="&&label&i"  %if "&&length&i" ne "" %then length=&&type&i.&&length&i... ;
           ;
           %if &&type&i=$ %then retain &&var&i '';
           %else retain &&var&i .;
           ;
        %end;
        if 0;
    run;

%mend make_empty_dataset;

/********************************************************ADaM: ADSL**************************************************************************************/
%make_empty_dataset(ADSL);

data suppdm;
set sdtm.suppdm;
run;

proc transpose data=work.suppdm out=adsl_suppdm (drop= _:);
by USUBJID;
var QVAL;
id QNAM;
idlabel QLABEL;
run;

data xp;
set sdtm.xp;
run;

proc transpose data=xp out=xp_trans (drop= _:);
by USUBJID;
var XPSTRESN;
id VISIT;
idlabel VISIT;
run;

data xp_1;
set xp_trans;
if ^missing(Month_6) and ^missing(Baseline) then chg=Month_6-Baseline;
else chg=.;

if ^missing(chg) and chg<=-2 then resp_eff_fl="Y";
else if missing(chg) then resp_eff_fl="";
else resp_eff_fl="N";
run;

proc sql;
select distinct arm from sdtm.dm;quit;

proc sql;
create table adsl_1 as
select a.STUDYID, a.USUBJID, a.SUBJID, a.SITEID, a.COUNTRY, input(a.BRTHDTC, yymmdd10.) as BRTHDT, 
a.AGE, a.AGEU, 
	case
		when a.AGE < 55 then "<55 Years"
		when a.AGE >= 55 then ">=55 Years"
		else ""
	end as AGEGR1,
	case
		when a.AGE < 55 then 1
		when a.AGE >= 55 then 2
		else .
	end as AGEGR1N,
a.SEX, a.RACE,  
a.ARM, a.ARM as TRT01P, a.ARM as TRT01A,
	case
		when a.ARM="Placebo" then 0
		when a.ARM="Analgezia HCL 30 mg" then 1
		else .
	end as TRT01PN,
	case
		when a.ARM="Placebo" then 0
		when a.ARM="Analgezia HCL 30 mg" then 1
		else .
	end as TRT01AN, 
b.ORACE as RACEOTH, input(b.RANDDTC, yymmdd10.) as RANDDT,
	case
		when ^missing(calculated RANDDT) then "Y"
		else "N"
	end as ITTFL,
	case
		when ^missing(calculated RANDDT) then "Y"
		else "N"
	end as RANDFL,
a.RFSTDTC, a.RFXSTDTC, a.RFXENDTC, a.RFPENDTC, c.resp_eff_fl as RESPFL
from sdtm.dm as a left join adsl_suppdm as b on a.USUBJID=b.USUBJID
 left join xp_1 as c on a.USUBJID=c.USUBJID;
quit;

data adsl_2 (keep= &ADSLallvariables);
set empty_adsl adsl_1;
format BRTHDT RANDDT TRTSDT TRTEDT yymmdd10.;

/*TRTSDT TRTSDTF*/
if length(RFXSTDTC)=10 then TRTSDT=input(RFXSTDTC, yymmdd10.);
else if 7<=length(RFXSTDTC)<10 then do;
	TRTSDT=input(RFSTDTC, yymmdd10.);
	TRTSDTF="D";
end;
else if length(RFXSTDTC)<=5 then do;
	TRTSDT=input(RFSTDTC, yymmdd10.);
	TRTSDTF="M";
end;

/*TRTEDT TRTEDTF*/
if length(RFXENDTC)=10 then TRTEDT=input(RFXENDTC, yymmdd10.);
else if 7<=length(RFXENDTC)<10 then do;
	TRTEDT=input(RFPENDTC, yymmdd10.);
	TRTEDTF="D";
end;
else if length(RFXENDTC)<=5then do;
	TRTEDT=input(RFPENDTC, yymmdd10.);
	TRTEDTF="M";
end;

/*SAFFL*/
if ^missing(TRTSDT) then SAFFL="Y";
else SAFFL="N";
run;

data adam.adsl;
set work.adsl_2;
run;

/****************PROC COMPARE: ADSL****************************************************/
proc sort data=qc.adsl out=work.adsl_qc;
by USUBJID;
run;

proc sort data=adam.adsl out=adsl_base;
by USUBJID;
run;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\compare_adsl.pdf" style=sapphire;
proc compare base=adsl_base compare=adsl_qc listall criterion=0.0001;
by USUBJID;
id USUBJID;
run;
ods pdf close;

;
proc printto log=unclear;
run;
