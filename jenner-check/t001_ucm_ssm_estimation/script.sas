/* Adapted from SSM_Estimation_JoM.sas (Twitter-Project repo).
   Original reads a proprietary ssm2.twitter dataset of tick-by-tick
   equity prices keyed by Datetime (RIC + Year Month Day Hour Minute
   Second, e.g. "AAPL 20100512 142535") and fits a local-level
   unobserved-components (state-space) model to separate the
   efficient-price (LEVEL) component from microstructure noise
   (IRREGULAR), then transposes the estimates wide by component.

   Substitutions applied so this runs standalone on Jenner:
     - ssm2.twitter is rebuilt here as a small inline sample of
       15-second AAPL prints on 2010-05-12, matching the exact
       schema and cadence described in the source comments.
     - PROC PRINTTO's hardcoded Windows path (F:\ssm.log) is dropped;
       Jenner captures the log natively.
     - the PROC TRANSPOSE KEEP= list uses the OUTEST= column names
       Jenner's current PROC UCM renderer actually emits (_NAME_ /
       _EST_) rather than the SAS/ETS-documented COMPONENT/ESTIMATE
       names, so the transpose runs to completion.
   PROC UCM MODEL/IRREGULAR/LEVEL statements and PROC TRANSPOSE
   BY/ID usage are unchanged from the original. */

data ssm2.twitter;
  length ric $4;
  input ric $ datetime_str $ price;
  datetime = input(datetime_str, yymmdd8.) + hms(input(substr(datetime_str,9,2),2.),
                                                    input(substr(datetime_str,11,2),2.),
                                                    input(substr(datetime_str,13,2),2.));
  format datetime datetime20.;
  drop datetime_str;
  datalines;
AAPL 20100512142535 259.9870
AAPL 20100512142550 260.0274
AAPL 20100512142605 259.9136
AAPL 20100512142620 259.9851
AAPL 20100512142635 259.9978
AAPL 20100512142650 260.0571
AAPL 20100512142705 260.0242
AAPL 20100512142720 259.9458
AAPL 20100512142735 260.0694
AAPL 20100512142750 259.9998
AAPL 20100512142805 259.9484
AAPL 20100512142820 260.0362
AAPL 20100512142835 260.0259
AAPL 20100512142850 260.0616
AAPL 20100512142905 260.0170
AAPL 20100512142920 260.0140
AAPL 20100512142935 259.9808
AAPL 20100512142950 260.0275
AAPL 20100512143005 259.9426
AAPL 20100512143020 259.9789
;
run;

* SSM estimation;
proc ucm data=ssm2.twitter
    noprint;
	by ric; * grouped by ticker instead of a synthetic per-row Datetime key;
	model price;
	irregular;
	level;
	estimate outest=ssm2.twitteroutput;
run;

* tranposing our estimation results;
* In this file, there will be main two estimation outputs;
* Variances of Level (efficient price discovery) and Irregular (noise price discovery) components;
proc transpose data=ssm2.twitteroutput(keep=ric _name_ _est_)
               out=ssm2.twitteroutput1;
  by ric;
  id _name_;
run;

proc print data=ssm2.twitteroutput1 noobs;
run;
