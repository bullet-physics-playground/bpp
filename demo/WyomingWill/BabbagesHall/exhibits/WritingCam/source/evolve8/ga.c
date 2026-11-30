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
;  File: ga.c                                               *
;************************************************************/

#include "header.h"

int done; // Marker to indicate when a run of the GA is done.

/* Essentially your standard generation GA. The "done" flag
   is set here when you are finished. This is based on the
   termination criterion. */

void run_ga (int pop_size, int bits, int points)
{
  int i;

  time_keeper();
  fitness();
  offspring();

  // If you want to restart because the GA has converged, you will
  // need to write a convergence function to measure convergence.
  //for (i = 0; !((done = termination()) || convergence()); i++) {
  for (i = 0; !(done = termination()); i++) {

    report();
    ga_select();
    //shuffle();
    swap_pops();
    copy_population();

    elitist_all();
    mutate();
    elitist1();

    //elitist_all();
    //mutate();

    //if (points == 0) {
    //  uniform_cross_population();
    //}
    //else cross_population(points);
    //elitist1();
    time_keeper();
    fitness();
    offspring();
  }
}

/* Initialize GA variables and run GA until done. The "done"
   flag allows the GA to restart as often as needed to find
   the solution. */

void ga_search (int pop_size, int bits, int points, FILE *logfp)
{
  int i;

  done = 0;
  init_ga_variables(pop_size, bits);
  init_ga_population();

  for (i = 1; !done; i++) {
    iteration = i;
    printf("Iteration %d of GA at %d generations\n", i, gen_time);
    run_ga(pop_size, bits, points);
    if (!done) reinit_everything();
  }

  fprintf(logfp, "Individual ");
  fshow_best_individual(logfp);
  fprintf(logfp, " with score %f found in %d evaluations and %d iterations.\n",
	  best, evals, --i);
  fflush(logfp);
}
