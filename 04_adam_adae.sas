proc printto log="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\Log\04_adam_adae.txt" new;
run;
%include;

/*******************************************************************************
* Program Name : 04_adam_adae.sas
* Purpose      : ADAE
* Author       : Chun-Ju (Ruby) Yang
* Date         : 2026-12-28
* Input        : ADaM.ADSL, SDTM.AE
* Output       : ADaM.ADAE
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
%make_empty_dataset(ADAE);
proc sql;
select distinct aesev from sdtm.ae;quit;
proc sql;
select distinct aerel from sdtm.ae;quit;

proc format;
invalue AESEVN "MILD"=1 "MODERATE"=2 "SEVERE"=3;
invalue AERELN "NOT RELATED"=0 "POSSIBLY RELATED"=1 "PROBABLY RELATED"=2; 
invalue RELGR1N "NOT RELATED"=0 "RELATED"=1;

run;

proc sql;
create table adae_1 as select 
a.STUDYID, a.USUBJID, a.SITEID, a.COUNTRY, b.AESEQ, a.AGE, a.AGEGR1N, a.AGEGR1, a.SEX, 
a.TRT01AN as TRTAN, 
a.TRT01A as TRTA, 
b.AETERM, b.AEDECOD, b.AEBODSYS,
	case
		when ^missing(b.AESTDTC) then mdy(input(substr(b.AESTDTC, 6, 2), 2.), input(substr(b.AESTDTC, 9, 2), 2.), input(substr(b.AESTDTC, 1, 4), 4.))
	end as ASTDT format=yymmdd10.,
	case
		when ^missing(b.AEENDTC) then mdy(input(substr(b.AEENDTC, 6, 2), 2.), input(substr(b.AEENDTC, 9, 2), 2.), input(substr(b.AEENDTC, 1, 4), 4.))
	end as AENDT format=yymmdd10.,

calculated ASTDT - a.TRTSDT +1 as ASTDY,
calculated AENDT - a.TRTEDT +1 as AENDY,
b.AESEV, 
b.AESER, b.AEACN, b.AEREL,
	case
		when  index(b.AEDECOD, "PAIN") or index(b.AEDECOD, "ACME") then "PAIN EVENT"
	end as CQ01NAM,
	case
		when b.AEREL="NOT RELATED" then "NOT RELATED"
		else "RELATED"
	end as RELGR1,
	case
		when a.TRTSDT <= calculated ASTDT <= a.TRTEDT then "Y"
		else "N"
	end as TRTEMFL,
a.SAFFL
from adam.adsl as a right join sdtm.ae as b on a.USUBJID=b.USUBJID
order by USUBJID, AESEQ;
quit;

/*AESEVN AERELN RELGR1N*/
data adae_2 (keep= &ADAEallvariables);
set empty_adae adae_1;
format ASTDT AENDT yymmdd10.;

AESEVN=input(AESEV, AESEVN.);
AERELN=input(AEREL, AERELN.);
RELGR1N=input(RELGR1,  RELGR1N.);
run;

data adam.adae;
set work.adae_2;
run;

/******************PROC COMPARE: ADAE******************************************************************************/
proc sort data=qc.adae out=adae_qc;
by USUBJID AESEQ;
run;

proc sort data=adam.adae out=adae_base;
by USUBJID AESEQ;
run;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\compare_adae.pdf" style=sapphire;
proc compare base=adae_base compare=adae_qc listall criteriion=0.0001;
by USUBJID AESEQ;
id USUBJID;
run;
ods pdf close;

;
proc printto log=unclear;
run;
