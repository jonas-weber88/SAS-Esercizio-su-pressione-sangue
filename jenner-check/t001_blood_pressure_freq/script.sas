
data blood;
   infile datalines truncover;
   length Gender $ 6 BloodType $ 2 AgeGroup $ 5;
   input Subject 
         Gender 
         BloodType 
         AgeGroup
         WBC 
         RBC 
         Chol;
   label Gender = "Gender"
         BloodType = "Blood Type"
         AgeGroup = "Age Group"
         Chol = "Cholesterol";
datalines;
1    Female AB Young 7710   7.4  258
2    Male   AB Old   6560   4.7  .
3    Male   A  Young 5690   7.53 184
4    Male   B  Old   6680   6.85 .
5    Male   A  Young .      7.72 187
6    Male   A  Old   6140   3.69 142
7    Female A  Young 6550   4.78 290
8    Male   O  Old   5200   4.96 151
9    Male   O  Young .      5.66 311
10   Female O  Young 7710   5.55 .
11   Male   B  Young .      5.62 152
12   Female O  Young 7410   5.85 241
13   Male   O  Young 5780   4.37 .
14   Female O  Old   5590   6.94 152
15   Female A  Old   6520   6.03 217
16   Female O  Young 7210   5.17 193
17   Male   A  Old   .      5.63 .
18   Male   O  Old   6410   6.02 224
19   Female A  Old   6360   3.74 211
20   Male   A  Young 7580   5.13 179
21   Female A  Old   7150   6.35 200
22   Female A  Young 8710   5.12 211
23   Female O  Young 7660   4.91 .
24   Female B  Young 8280   6.14 .
25   Female AB Old   7480   4.7  183
26   Male   O  Young 8320   4.74 186
27   Female A  Old   8020   5.03 182
28   Female A  Old   7040   3.8  .
29   Female A  Young 7890   7.54 178
30   Male   O  Young 7490   7.24 227
;
run;

/*lettura pressione sangue*/
data bloodpressure;
   input Gender : $1. 
         Age
         SBP
         DBP;
datalines;
M 23 144 90
F 68 110 62
M 55 130 80
F 28 120 70
M 35 142 82
M 45 150 96
F 48 138 88
F 78 132 76
;


proc freq data= blood;
	title Height=12pt font="Helvetica" color=White bcolor=LightBlue justify=center "One-Way Frequencies of Gender, Blood-Type, and Age Group";
	tables gender bloodtype agegroup / nocum nopercent;
run;
title;


proc format;
	value age_grps
	low - 40 = '<= 40'
	41 - 60 = '41-60'
	61 - high = '>= 61'
	;
run;

proc freq data= bloodpressure;
	title Height=12pt font="Helvetica" color=White bcolor=LightBlue justify=center "One-Way Frequencies of Age from a Blood Pressure dataset";
	tables age / nocum nopercent;
	format age age_grps.;
run;
title;


proc format;
	value chol_grps
	low - 200 = 'Normal'
	201-high = 'High'
	. = 'Missing'
	;
run;

ods output OneWayFreqs=q3_output_pt1;
proc freq data= blood;
	tables chol / nocum nopercent;
	format chol chol_grps.;
run;

ods output OneWayFreqs=q3_output_pt2;
proc freq data= blood;
	tables chol / nocum nopercent missing;
	format chol chol_grps.;
run;

proc sql;
create table q3_output_final as
	select 	put(coalesce(a.Chol,b.Chol),chol_grps.) as Chol,
			coalesce(a.Frequency,b.Frequency) as Frequency,
			sum(b.Frequency) as Total_with_missing,
			sum(a.Frequency) as Total_no_missing,
			calculated Total_with_missing - calculated Total_no_missing as Proc_freq_diff
	from q3_output_pt2 as b left join q3_output_pt1 as a
	on a.Chol=b.Chol
	;
quit;

proc print data=q3_output_final noobs;
title Height=12pt font="Helvetica" color=White bcolor=LightBlue justify=center "Comparing the results of Proc Freq using User Formats and the Missing Option";
run;
title;