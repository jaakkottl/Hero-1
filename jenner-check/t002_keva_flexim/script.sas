libname hhero '.';

data hhero.keva_Flexim_2017;
	 infile datalines dlm=';' dsd missover;
	 input
Nimi		:$50.
Numero		:$5.
Osasto		:$50.
Jaos		:$50.
Kustp		:$3.
Toimisto		:$50.
Vp		:$2.
Pvm		:$10.
Tunnus		:$1.
Tyoaika		:$10.
Saldo		:$10.
Ylityo		:$10.
Huomautus		:$5.
Leimaukset1		:$10.
Leimaukset2		:$10.
Leimaukset3		:$10.
Leimaukset4		:$10.
Leimaukset5		:$10.
Leimaukset6		:$10.
Leimaukset7		:$10.
Leimaukset8		:$10.
Leimaukset9		:$10.
Leimaukset10		:$10.
Leimaukset11		:$10.
Leimaukset12		:$10.
Leimaukset13		:$10.
Leimaukset14		:$10.
Leimaukset15		:$10.
Leimaukset16		:$10.
Leimaukset17		:$10.
Leimaukset18		:$10.
Leimaukset19		:$10.
Leimaukset20		:$10.
Leimaukset21		:$10.
Leimaukset22		:$10.
Leimaukset23		:$10.
Leimaukset24		:$10.
Leimaukset25		:$10.
Leimaukset26		:$10.
Leimaukset27		:$10.
Leimaukset28		:$10.
Leimaukset29		:$10.
Leimaukset30		:$10.
Leimaukset31		:$10.
Leimaukset32		:$10.
Leimaukset33		:$10.
Leimaukset34		:$10.
Leimaukset35		:$10.
;
datalines;
Matti Mallikas;30665;Osasto A;Jaos 1;100;Toimisto 1;1;01.03.2017;A;8:00;0:30;0:00;;08:00;16:00
Matti Mallikas;30665;Osasto A;Jaos 1;100;Toimisto 1;1;02.03.2017;A;7:45;-0:15;0:00;;08:10;15:55
Matti Mallikas;30665;Osasto A;Jaos 1;100;Toimisto 1;1;02.03.2017;A;7:45;-0:15;0:00;;08:10;15:55
Maija Meikäläinen;30701;Osasto B;Jaos 2;200;Toimisto 2;1;01.03.2017;B;6:30;1:00;0:30;;07:00;13:30
;
run;

data hhero.keva_Flexim_vk1_2019;
	 infile datalines dlm=';' dsd missover;
	 input
Nimi		:$50.
Numero		:$5.
Osasto		:$50.
Jaos		:$50.
Kustp		:$3.
Toimisto		:$50.
Vp		:$2.
Pvm		:$10.
Tunnus		:$1.
Tyoaika		:$10.
Saldo		:$10.
Ylityo		:$10.
Huomautus		:$5.
Leimaukset1		:$10.
Leimaukset2		:$10.
;
datalines;
Matti Mallikas;30665;Osasto A;Jaos 1;100;Toimisto 1;1;02.01.2019;A;8:00;0:00;0:00;;08:00;16:00
Pekka Esimerkki;30888;Osasto B;Jaos 2;200;Toimisto 2;1;03.01.2019;B;7:30;0:20;0:00;;08:00;15:30
;
run;

data keva_Flexim(drop=tyoaika_tunnit tyoaika_minuutit Leimaukset32 Leimaukset33 Leimaukset34 Leimaukset35);
set hhero.keva_Flexim_2017(in=d17) hhero.keva_Flexim_vk1_2019(in=d19);

attrib aineisto length=$10 label='mistä excelistä yhdistetty';
if d17=1 then aineisto='F 2017';
if d19=1 then aineisto='F 2019';

tyoaika_tunnit=scan(tyoaika, 1, ':')*1;
tyoaika_minuutit=scan(tyoaika, -1, ':')*0.016667;

attrib TV_pituusT length=8 label='Työvuoron pituus tunteina'; if tyoaika ne '' then do; TV_pituusT=tyoaika_tunnit+tyoaika_minuutit; end;
TV_pituusT=round(TV_pituusT, 0.01);

*Pvm muotoa 01.01.2017;
vuosi = substr(Pvm, 7,4);
kk = substr(Pvm,4,2);
pva = substr(Pvm, 1, 2);

Pvm_mm_yy=CATT(kk, "/", vuosi);

		AHETKI_PVM=mdy((kk*1),(pva*1),(vuosi*1));
			format AHETKI_PVM ddmmyy10.;

run;

proc sort data=keva_Flexim out=keva_Flexim_1 NODUPKEY;
		by Nimi Numero Osasto Jaos Kustp Toimisto Vp Pvm Tunnus Tyoaika Saldo Ylityo Huomautus Leimaukset1 Leimaukset2 aineisto TV_pituusT;
	run;
data hhero.keva_Flexim(drop=kk pva);
set keva_Flexim_1;
run;

proc contents data=hhero.keva_Flexim varnum; run;
proc freq data=hhero.keva_Flexim;
tables aineisto Pvm_mm_yy;
run;
	proc sql;
	  CREATE TABLE keva_Flexim_numero AS
	  select vuosi, count(distinct Numero) as Numeroid_N
	  from hhero.keva_Flexim
	  group by vuosi
	  order by vuosi;
	quit;
	proc print data=keva_Flexim_numero noobs;
	run;
proc means data=hhero.keva_Flexim maxdec=1 min p25 mean median mode p75 max std;
title 'keva_Flexim 2017, 2019';
class tunnus;
var TV_pituusT;
run;
