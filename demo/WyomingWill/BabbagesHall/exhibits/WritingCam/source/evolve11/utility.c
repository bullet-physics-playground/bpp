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
;  File: utility.c                                          *
;************************************************************/

#include "header.h"

/* Keep track of the generation number...*/

void time_keeper ()
{
  gen_time++;
  printf("\nIteration %d, Generation %d, Evaluations %d: \n",
	 iteration, gen_time, evals);
}

/* Return a random integer from low to high */

int rrandom (int low, int high)
{
  long random();
  int nb = high - low + 1;
  return(random() % nb + low);
}

/* Return a random integer from 1 to n inclusive.*/

int myrand (int n)
{  
   return(rrandom(1, n));
}

/* Return a random bit (0 or 1).*/

int brand ()
{ 
  int rrandom();

  return(rrandom(0, 1));
}

/* Return a random real from (0.0 1.0).*/

double u01 ()
{
  return((double)random()/RAND_MAX);
}

// Perform a transformation to generate a standard normal 

double gaussian ()
{
  return(sqrt(-2.0 * log(u01())) * cos(TWO_PI * u01()));
}

/********************************************************/

/* Display individual i. */

void show_individual (int i)
{
  int j;

  for (j = 1; j <= length; j++) printf("%f ", c[i][j]);
  printf("\n");
}

/* Display whole population. */

void show_pop ()
{
  int i;

  for (i = 1; i <= size; i++) {
    printf("Individual %d: ", i);
    show_individual(i);
  }
}

/* Display best individual seen so far. */

void show_best_individual ()
{
  int i;

  for (i = 1; i <= length; i++) printf("%0.2f ", b[i]);
}

/* Print best individual in a file. */

void fshow_best_individual (FILE *fp)
{
  int i;

  for (i = 1; i <= length; i++) fprintf(fp, "%f ", b[i]);
}

void output_best_individual ()
{
   int i;
   FILE *bestfp;

   bestfp = fopen("best_result", "w");

   for (i = 1; i <= length; i++) fprintf(bestfp, "%a ", b[i]);
   // Now human readable form
   for (i = 1; i <= length; i++) fprintf(bestfp, "%lf ", b[i]);
   fflush(bestfp);
   fclose(bestfp);

   bestfp = fopen("camv", "w");
   for (i = 1; i <= length/2; i++) fprintf(bestfp, "%lf\n", b[i]);
   fflush(bestfp);
   fclose(bestfp);

   bestfp = fopen("camh", "w");
   for (i = 1+length/2; i <= length; i++) fprintf(bestfp, "%lf\n", b[i]);
   fflush(bestfp);
   fclose(bestfp);
}

/********************************************************/
 
/* Swap takes as input pointers to 2 integers and swaps them. */

void swap_int(int *x, int *y)	/* Interchange two integers */
{
  int temp;
  temp = *x;
  *x = *y;
  *y = temp;
}

/* Swap takes as input pointers to 2 doubles and swaps them. */

void swap_double(double *x, double *y)	/* Interchange two doubles */
{
  double temp;
  temp = *x;
  *x = *y;
  *y = temp;
}

/* Selectsort takes as input an array and its size and performs a
   selection sort on this array. */

void selectsort(int n, int a[])	/* Perform a selectsort */
{
  register int small, j, k;

  for (k = 0; k < n - 1;k++) {
    small = k;
    for (j = k + 1; j < n; j++) {
      /* Select the smallest */
      if (a[j] < a[small])	/* from among a[k],...,a[n-1]*/
	small = j;		/* and swap with a[k]. */
    }
    swap_int(&a[k],&a[small]);
  }
}

/* Quicksort takes as input an array and left/right bounds nad performs
   a quicksort on the array of data. Has been modified to handle
   possible problems with non-unique array elements. For example,
   the program in the text would have trouble with:
   97 97 112 97 102 101 114. An infinite loop occurs. 
   The program here is essentially that on page 287 of the
   text, w/o the final insertion sort on small lists - a
   pure quicksort is done all the way to ease analysis. */

void quick(int l, int r, int a[])        /* Perform a quicksort */
{
  int j, k;

  if (l < r) {			/* Median of three modification. */
    swap_int(&a[(l + r) / 2], &a[l + 1]);
    if (a[l + 1] > a[r]) swap_int(&a[l + 1], &a[r]);
    if (a[l] > a[r])	 swap_int(&a[l], &a[r]);
    if (a[l + 1] > a[l]) swap_int(&a[l + 1], &a[l]);
    j = l + 1;
    k = r;

    while (j < k) {		/* Step through the array in both directions */
      while (a[j] <= a[l]) j++; /* Mod1. */
      while (a[k] > a[l])  k--; 
      if (j < k) swap_int(&a[j], &a[k]);
    }

    swap_int(&a[l], &a[k]);

    quick(l, k - 1, a);	/* Recurse on the 2 partitions. */
    quick(k + 1, r, a);
  }
}

// Quicksort of doubles
void quick_double(int l, int r, double a[])        /* Perform a quicksort */
{
  int j, k;

  if (l < r) {			/* Median of three modification. */
    swap_double(&a[(l + r) / 2], &a[l + 1]);
    if (a[l + 1] > a[r]) swap_double(&a[l + 1], &a[r]);
    if (a[l] > a[r])	 swap_double(&a[l], &a[r]);
    if (a[l + 1] > a[l]) swap_double(&a[l + 1], &a[l]);
    j = l + 1;
    k = r;

    while (j < k) {		/* Step through the array in both directions */
      while (a[j] <= a[l]) j++; /* Mod1. */
      while (a[k] > a[l])  k--; 
      if (j < k) swap_double(&a[j], &a[k]);
    }

    swap_double(&a[l], &a[k]);

    quick_double(l, k - 1, a);	/* Recurse on the 2 partitions. */
    quick_double(k + 1, r, a);
  }
}
