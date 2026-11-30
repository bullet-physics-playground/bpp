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
;  File: global.c                                           *
;************************************************************/

#include "header.h"

/* Initialize GA Variables */

void init_ga_variables (pop_size, len)
int pop_size, len;
{
  c = p1;
  o = p2;
  c_value = v1;
  o_value = v2;
  size = pop_size;
  length = len;
  gen_time = 0;
  bits = size * length;
  total_fitness = 0.0;
  total_best_fitness = 0.0;
  total_computed_fitness = 0.0;
  best = 0.0;
  evals = 0;
}

/* Initializes all GA array structures.*/

void reinit_arrays ()
{
  int i, j;

  for (i = 1; i <= length; i++) {
    b[i] = 0;
  }

  for (i = 1; i <= size; i++) {
    v1[i] = -1;
    v2[i] = -1;
    sh[i] = 0;
    f[i] = 0.0;
    for (j = 1; j <= length; j++) {
      p1[i][j] = 0.0;
      p2[i][j] = 0.0;
    }
  }
}

/* Initialize the population with random real valued alleles 0.0 - 1.0 */

void init_ga_population ()
{
  int i, j;
  double s = 3.0, number, longest, longest_id, gaussian(), u01();
  double noise = 10.0;

  FILE *bestfp;

  if (use_best) {
    printf("Initializing using previous best individual.\n");
    bestfp = fopen("best_result", "r");
    for (j = 1; j <= length; j++) {
      fscanf(bestfp, "%lf", &number);
      printf("%f ", number);
      for (i = 1; i <= size; i++) {
	c_value[i] = -1.0;
	c[i][j] = number;
      }
    }

    // Pretend all parts of vertical cam are used
    for (i = 1; i <= size; i++)
      for (j = 0; j <= 628; j++)
	cams_used[i][j] = 1;

    printf("\n");
    fclose(bestfp);
  }

  else {
    printf("Initializing population.\n");
    fflush(stdout);
    for (i = 1; i <= size; i++) {
      c_value[i] = -1.0;
      for (j = 0; j <= 628; j++) {
	c[i][j+1] = 50.0;    // camv
	c[i][j+629+1] = 75.0; // camh
	cams_used[i][j] = 1;
      }
      c[i][1259] = paper; // Computed when initialized targets
      for (j = 1; j <= length; j++) printf("%0.2f ", c[i][j]);
      printf("\n");
    }
  }
  fflush(stdout);
}

/* After one attempt to use the GA algorithm, reinitialize everything
   and try again - this code reinitializes everything. */

void reinit_everything ()
{
  reinit_arrays();
  c = p1;
  o = p2;
  c_value = v1;
  o_value = v2;
  gen_time = 0;
  total_fitness = 0.0;
  total_best_fitness = 0.0;
  total_computed_fitness = 0.0;
  best = 0.0;
  init_ga_population();
}

/* Swap the two populations that c[] and o[] point to...*/

void swap_pops ()
{
  double (*temp)[MAX_BITS];
  double *tempv;

  temp = c;		/* Swap population array pointers */
  c = o;
  o = temp;

  tempv = c_value;	/* Swap value array pointers */
  c_value = o_value;
  o_value = tempv;
}

