/* cap input rows for the captured run */
options obs=100;

/* the original script's LIBNAME target for the ssm2.twitter /
   ssm2.twitteroutput / ssm2.twitteroutput1 datasets; WORK is fine
   here since the bundle is self-contained and short-lived */
libname ssm2 "%sysfunc(pathname(work))";
