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
;  File: mutate.c                                           *
;************************************************************/

#include "header.h"

//double VARIANCE = 1.0;     // Variance of Gaussian mutation
//double VARIANCE = 0.5;       // Variance of Gaussian mutation
//double VARIANCE = 0.1;       // Variance of Gaussian mutation
//double VARIANCE = 0.05;    // Variance of Gaussian mutation
//double VARIANCE = 0.01;    // Variance of Gaussian mutation
//double VARIANCE = 0.001;   // Variance of Gaussian mutation
//double VARIANCE = 0.0001;  // Variance of Gaussian mutation
//double VARIANCE = 0.00001;  // Variance of Gaussian mutation
double VARIANCE = 0.0000;  // Variance of Gaussian mutation

// Note all alleles have comparable scale, although the first
// batch are link lengths and the last two are the coordinates
// of pivots[0].

// Scale all the link lengths in the population. That is
// all alleles other than the last two, which are used for location
// of pivots[0].

void scale_links ()
{
  int i, j;
  double temp, gaussian();

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    temp = 1 + VARIANCE * gaussian();
    for (j = 1; j <= length; j++) {	
    //for (j = 1; j <= length-2; j++) {	
      c[i][j] = c[i][j] * temp;
    }
  }
}

// Just move Pivot 0

void move_pivots0 ()
{
  int i;
  double gaussian();

  pivots[0].x = pivots[0].x + VARIANCE * gaussian(); // 
  pivots[0].y = pivots[0].y + VARIANCE * gaussian(); // 

  // Have to re-evaluate all individuals now
  for (i = 1; i <= size; i++) c_value[i] = -1.0;
}

void mutate_value (int i, int j)
{
  double gaussian();
        
  c[i][j] = c[i][j] + VARIANCE * gaussian();
  //c[i][j] = round(c[i][j] + VARIANCE * gaussian());
}

// Gaussian mutation of one real-valued allele per 
// individual in the population.

void mutate1 ()
{
  int i, j;

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    j = myrand(length);
    mutate_value(i, j);
  }
}

// Gaussian mutation of all real-valued alleles in the population.

void mutate_all ()
{
  int i, j;

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    for (j = 1; j <= length; j++) {	
      mutate_value(i, j);
    }
  }
}

void mutate ()
{
  double temp, u01();

  //mutate_all();
  //mutate1();

  temp = u01();

  if (temp < 1.00) mutate_all();
  //else if (temp < 0.66) move_pivots0();
  else scale_links();
}
