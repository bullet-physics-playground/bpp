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

//double VARIANCE = 5.0;     // Variance of Gaussian mutation
//double VARIANCE = 1.0;     // Variance of Gaussian mutation
//double VARIANCE = 0.5;       // Variance of Gaussian mutation
//double VARIANCE = 0.1;       // Variance of Gaussian mutation
//double VARIANCE = 0.01;    // Variance of Gaussian mutation
double VARIANCE = 0.001;   // Variance of Gaussian mutation
//double VARIANCE = 0.0001;  // Variance of Gaussian mutation
//double VARIANCE = 0.00001;  // Variance of Gaussian mutation
//double VARIANCE = 0.0000;  // Variance of Gaussian mutation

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
    //j = myrand(length);
    j = myrand(length-1);
    mutate_value(i, j);
  }
}

// Gaussian mutation of all real-valued alleles in the population.

void mutate_all ()
{
  int i, j;
  
  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    //for (j = 1; j <= length; j++) {
    for (j = 1; j <= length-1; j++) {	
      mutate_value(i, j);
    }
  }
}

void mutate_new ()
{
  int i, j;
  double u01();

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    //for (j = 1; j <= length; j++) {
    for (j = 2; j <= 629-1; j++) {	
      if (u01() < 0.5) {
	c[i][j] = 0.49*(c[i][j-1] + c[i][j+1]);
      }
      else
	c[i][j] = 0.51*(c[i][j-1] + c[i][j+1]);
    }
    for (j = 631; j <= 1258-1; j++) {	
      if (u01() < 0.5) {
	c[i][j] = 0.49*(c[i][j-1] + c[i][j+1]);
      }
      else
	c[i][j] = 0.51*(c[i][j-1] + c[i][j+1]);
    }
  }
}

void mutate ()
{
  double temp, u01();

  //mutate_new();
  //mutate_all();
  mutate1();
}
