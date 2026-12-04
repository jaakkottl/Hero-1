libname hheroHY '.';

data hheroHY.YPA_prosentit_2019_2022a;
	 infile datalines dlm=';' dsd missover;
	 input
Email	:$60.
PERSONID_EXT	:$10.
HloNro	:$10.
Henkilonumero	:$50.
Ts_alkupvm	:$20.
Ts_loppupvm	:$20.
HoitoPros_alkupvm	:$20.
HoitoPros_loppupvm	:$20.
HoitoPros	:$10.
;
datalines;
a@example.org;P001;H1;1001;1.1.2019;31.12.2019;1.1.2019;31.12.2019;100
a@example.org;P001;H1;1001;1.1.2020;2.3.2022;1.1.2020;2.3.2022;80
b@example.org;P002;H2;1002;1.1.2019;2.3.2022;1.1.2019;2.3.2022;100
c@example.org;P003;H3;1003;1.6.2019;2.3.2022;1.6.2019;2.3.2022;60
;
run;

	proc sql;
	  CREATE TABLE PERSONID_EXT_by_YPA AS
	  select count(distinct PERSONID_EXT) as PERSONID_EXT_N
	  from hheroHY.YPA_prosentit_2019_2022a
	quit;
	proc print data=PERSONID_EXT_by_YPA noobs;
	run;
