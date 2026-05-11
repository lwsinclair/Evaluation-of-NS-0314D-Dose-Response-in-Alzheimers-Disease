/* t001_dm_demog autoexec
 *
 * Provides the mock raw.demog and raw.inco datasets that DM.sas would
 * normally pull from libname raw "/home/u63430413/ACP-103-020/RAW".
 *
 * The original script expects SUBJECT codes like "ABC001" — substr(SUBJECT,4,3)
 * extracts the trailing 3-character subject number, and left(compress(SITE,"SITE"))
 * strips a leading "SITE" prefix off the site code to leave a 3-char site id.
 * 12 subjects across 2 sites, 2 sexes, 4 races so the SDTM mapping logic in
 * script.sas exercises every branch of its IF/ELSE ladders.
 */
options obs=100;

data demog;
  length SUBJECT $10 SITE $10 BRTHDT $11 RACEOTH $20;
  input SUBJECT $ SITE $ BRTHDT $ AGE SEX RACE1 RACEOTH $;
  datalines;
ABC001 SITE001 14JUN1950 71 1 1 .
ABC002 SITE001 03MAR1948 73 2 1 .
ABC003 SITE001 19SEP1955 66 1 2 .
ABC004 SITE001 28JUL1962 59 2 1 .
ABC005 SITE002 11NOV1949 72 1 3 .
ABC006 SITE002 24FEB1960 61 2 4 Mixed
ABC007 SITE002 07AUG1953 68 1 2 .
ABC008 SITE002 30MAY1958 63 2 1 .
ABC009 SITE001 16OCT1945 76 1 1 .
ABC010 SITE001 22DEC1952 69 2 3 .
ABC011 SITE002 05APR1957 64 1 1 .
ABC012 SITE002 12JAN1951 70 2 99 Other
;
run;

data inco;
  length SUBJECT $10 SITE $10 ICFDATE $20;
  input SUBJECT $ SITE $ ICFDATE $;
  datalines;
ABC001 SITE001 2023-09-12
ABC002 SITE001 2023-09-13
ABC003 SITE001 2023-09-14
ABC004 SITE001 2023-09-15
ABC005 SITE002 2023-09-12
ABC006 SITE002 2023-09-13
ABC007 SITE002 2023-09-14
ABC008 SITE002 2023-09-15
;
run;
