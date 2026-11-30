/************************************************************
;                                                           *
;  William M. Spears					    *
;  Navy Center for Applied Research in AI                   *
;  Naval Research Laboratory                                *
;                                                           *
;  This software is the property of the Department of the   *
;  Navy. Permission is hereby granted to copy all or any    *
;  part of this program for free distribution, however      *
;  this header is required on all copies.		    *
;                                                           *
;  FOR RESEARCH PURPOSES ONLY                               *
;                                                           *
;  File: run.c                                              *
;************************************************************/

#include "header.h"

/* Top level function call. Runs the GA n times, opening
   various output files. */

void run (int population_size, int number_of_bits, int points, int n, 
	  char logfile[])
{
  FILE *logfp;
  int i;

  printf("Entering run\n");
  fflush(stdout);
  
  logfp = fopen(logfile, "w");

  for (i = 1; i <= n; i++) {

    /* Perform GA search. */

    ga_search(population_size, number_of_bits, points, logfp);

    printf("Experiment #%d\n", i);
    printf("Individual ");
    show_best_individual();
    printf(" found in %d evaluations with score %f\n", evals, best);
  }
  fclose(logfp);
}
