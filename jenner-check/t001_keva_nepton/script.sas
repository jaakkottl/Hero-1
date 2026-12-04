libname hhero '.';

data hhero.keva_Nepton_2019;
	 infile datalines dlm=';' dsd missover;
	 input
numero	:$5.
nimi	:$50.
Tapahtumatyyppi	:$50.
Kirjauspaiva	:$10.
TV_AHETKI	:$20.
TV_LHETKI	:$20.
Tyoaika	:$10.
;
datalines;
30665;Matti Mallikas;Työ;3.2.2019;3.2.2019 08:00;3.2.2019 11:30;3,5
30665;Matti Mallikas;Etätyö;3.2.2019;3.2.2019 12:00;3.2.2019 16:00;4
30665;Matti Mallikas;Etätyö;3.2.2019;3.2.2019 12:00;3.2.2019 16:00;4
30701;Maija Meikäläinen;Työ;4.2.2019;4.2.2019 07:30;4.2.2019 15:30;8
30701;Maija Meikäläinen;Etätyö;5.2.2019;5.2.2019 09:00;5.2.2019 09:00;0
;
run;

data hhero.keva_Nepton_2021;
	 infile datalines dlm=';' dsd missover;
	 input
numero	:$5.
nimi	:$50.
Tapahtumatyyppi	:$50.
Kirjauspaiva	:$10.
TV_AHETKI	:$20.
TV_LHETKI	:$20.
Tyoaika	:$10.
;
datalines;
30701;Maija Meikäläinen;Etätyö;10.1.2021;10.1.2021 08:15;10.1.2021 12:45;4,5
30888;Pekka Esimerkki;Työ;11.1.2021;11.1.2021 08:00;11.1.2021 16:00;8
30888;Pekka Esimerkki;Työ;12.1.2021;12.1.2021 08:00;12.1.2021 12:00;4
;
run;

data keva_Nepton(drop=Apva Akk Am Ah As Lpva Lkk Lvuosi Lm Lh Ls);
set hhero.keva_Nepton_2019(in=d19) hhero.keva_Nepton_2021(in=d21);

if numero ne '';
if TV_AHETKI ne '' or TV_LHETKI ne '';

attrib aineisto length=$10 label='mistä excelistä yhdistetty';
if d19=1 then aineisto='N 2019';
if d21=1 then aineisto='N 2021';

TV_pituusT=tranwrd(tyoaika, ",", ".")*1;


*TV_AHETKI muotoa 7.1.2019 08:00;
Apva = scan(TV_AHETKI, 1, '.');
Akk = scan(TV_AHETKI, 2, '.');
Avuosi =reverse(substr(strip(reverse(TV_AHETKI)), 7, 4));
Am=reverse(substr(strip(reverse(TV_AHETKI)), 1, 2));
Ah=reverse(substr(strip(reverse(TV_AHETKI)), 4, 2));
As='00';

Lpva = scan(TV_LHETKI, 1, '.');
Lkk = scan(TV_LHETKI, 2, '.');
Lvuosi =reverse(substr(strip(reverse(TV_LHETKI)), 7, 4));
Lm=reverse(substr(strip(reverse(TV_LHETKI)), 1, 2));
Lh=reverse(substr(strip(reverse(TV_LHETKI)), 4, 2));
Ls='00';

AHETKI_mm_yy=CATT(akk, "/", avuosi);

		AHETKI_PVM=mdy((akk*1),(apva*1),(avuosi*1));
			format AHETKI_PVM ddmmyy10.;
		TV_AKLO_TOT=HMS((Ah*1),(Am*1),(As*1));
		format TV_AKLO_TOT time8.;

		LHETKI_PVM=mdy((lkk*1),(lpva*1),(lvuosi*1));
			format LHETKI_PVM ddmmyy10.;
		TV_LKLO_TOT=HMS((Lh*1),(Lm*1),(Ls*1));
		format TV_LKLO_TOT time8.;

run;

proc sort data=keva_Nepton out=keva_Nepton_1 NODUPKEY;
		by numero nimi Tapahtumatyyppi Kirjauspaiva TV_AHETKI TV_LHETKI Tyoaika aineisto TV_pituusT;
	run;

data hhero.keva_Nepton;
set keva_Nepton_1;
run;

proc contents data=hhero.keva_Nepton varnum; run;
proc freq data=hhero.keva_Nepton; tables aineisto; run;
proc sort data=hhero.keva_Nepton out=leimaus; by AHETKI_PVM;
proc freq data=leimaus order=data; tables AHETKI_mm_yy; run;

proc sql;
	  CREATE TABLE Nepton_leimaukset_numero AS
	  select Avuosi, count(distinct numero) as numero_N
	  from hhero.keva_Nepton
	  group by Avuosi
	  order by Avuosi;
	quit;
	proc print data=Nepton_leimaukset_numero noobs;
	run;

proc means data=hhero.keva_Nepton maxdec=1 min p25 mean median p75 max std;
title 'keva_Nepton';
class Tapahtumatyyppi;
var TV_pituusT;
run;
