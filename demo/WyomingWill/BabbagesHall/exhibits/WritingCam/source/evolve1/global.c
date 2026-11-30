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
  paper = 0;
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
    printf("\n");
    fclose(bestfp);
  }

  else {
    printf("Use Terminator 1 numbers to initialize population.\n");
    for (i = 1; i <= size; i++) {
      c_value[i] = -1.0;
      
      // Chebyshev Lambda
      /*
      c[i][1] = s * 24.0;    // g
      c[i][2] = s * 12.0;    // a
      c[i][3] = s * 30.0;    // b
      c[i][4] = s * 30.0;    // f
      c[i][5] = 0.0;        // percent
      c[i][6] = s * 30.0;    // length
      c[i][7] = 0.0;         // angle
      c[i][8] = 180.0;       // ground angle
      */

      // Hoeckens
      s = 1;
      c[i][1] = s * 46.95; //58.626628;    // g
      c[i][2] = s * 36.0;         // a
      c[i][3] = s * 168.98; //249.859900;   // 
      c[i][4] = -90;              // Ground Angle

      // Mine
      /*
      c[i][2] = 36;    // a
      c[i][1] = 1.33333 * c[i][2];    // g

      c[i][3] = 3.33333 * c[i][1];    // b
      c[i][4] = 3.33333 * c[i][1];    // f
      c[i][5] = 0.0;        // percent
      c[i][6] = 3.33333 * c[i][1];    // length
      c[i][7] = -113.9;         // angle
      c[i][8] = 236.988;       // ground angle
      */

      /*
      c[i][1] = s * (40.0 + noise*u01());    // g
      c[i][2] = s * (12.0 + noise*u01());    // a
      c[i][3] = s * (30.0 + noise*u01());    // b
      c[i][4] = s * (30.0 + noise*u01());    // f
      c[i][5] = 50.0;        // percent
      c[i][6] = s * (45.0 + noise*u01());    // length
      //c[i][7] = 0.0;         // angle
      c[i][7] = 360.0*u01();         // angle
      //c[i][8] = 0.0;       // ground angle
      c[i][8] = 360.0*u01();       // ground angle
      //c[i][8] = i;           // ground angle
      */

      /*
      c[i][1] = s * rrandom(13,50);    // g
      longest = c[i][1];
      longest_id = 1;
      c[i][2] = s * 12.0;              // a, the shortest link
      c[i][3] = s * rrandom(13,50);    // b
      if (c[i][3] > longest) {
	longest = c[i][3];
	longest_id = 3;
      }
      c[i][4] = s * rrandom(13,50);    // f
      if (c[i][4] > longest) {
	longest = c[i][4];
	longest_id = 4;
      }
      // Try to make sure Grashof's condition holds for full rotation
      if (longest_id == 1) {
	if ((c[i][1] + c[i][2]) > (c[i][3] + c[i][4]))
	  c[i][1] = c[i][3] + c[i][4] - c[i][2] - 1;
      }
      else if (longest_id == 3) {
	if ((c[i][3] + c[i][2]) > (c[i][1] + c[i][4]))
	  c[i][3] = c[i][1] + c[i][4] - c[i][2] - 1;
      }
      else if (longest_id == 4) {
	if ((c[i][4] + c[i][2]) > (c[i][1] + c[i][3]))
	  c[i][4] = c[i][1] + c[i][3] - c[i][2] - 1;
      }

      c[i][5] = rrandom(0,100);        // percent
      c[i][6] = s * rrandom(10,60);    // length
      c[i][7] = rrandom(0,360);        // angle
      c[i][8] = rrandom(0,360);        // ground angle
      */

      // Perfect Chebyshev Lambda, using crank = 12
      /*
      c[i][1] = s * 24.0;
      c[i][2] = s * 12.0;
      c[i][3] = s * 30.0;
      c[i][4] = s * 30.0;
      c[i][5] = 50.0;        // percent
      c[i][6] = s * 45.0;    // length
      c[i][7] = 0.0;         // angle
      */
      /*
      c[i][1] = s * 60.0;
      c[i][2] = s * 30.0;
      c[i][3] = s * 75.0;
      c[i][4] = s * 75.0;
      c[i][5] = 50.0;        // percent
      c[i][6] = s * 112.5;   // length
      c[i][7] = 0.0;         // angle
      */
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
  paper = 0;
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

