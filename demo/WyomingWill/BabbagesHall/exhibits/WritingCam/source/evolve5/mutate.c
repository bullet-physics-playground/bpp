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
//double VARIANCE = 0.001;   // OK for mutate1
//double VARIANCE = 0.0001;  // Variance of Gaussian mutation
//double VARIANCE = 0.00001;  // Variance of Gaussian mutation
double VARIANCE = 0.0000001;  // Good for mutate_all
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
  double gaussian();
  
  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    //j = myrand(length);
    j = myrand(length-1);
    mutate_value(i, j);
    // Turn this off after it settles down.
    // It creates more variance than anything else.
    //c[i][1259] = c[i][1259] + 0.001 * gaussian();
  }
}

// Gaussian mutation of all real-valued alleles in the population.

void mutate_all ()
{
  int i, j;
  double gaussian();
  
  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    //for (j = 1; j <= length; j++) {
    for (j = 1; j <= length-1; j++) {	
      mutate_value(i, j);
    }
    //c[i][1259] = c[i][1259] + 0.001 * gaussian();
  }
}

void mutate_new ()
{
  int i, j;
  double u01();

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    j = myrand(629);
    if (j == 1) c[i][j] = 0.5*(c[i][629] + c[i][2]);
    else if (j == 629) c[i][j] = 0.5*(c[i][628] + c[i][1]);
    else if (u01() < 0.5) {
      c[i][j] = 0.49*(c[i][j-1] + c[i][j+1]);
    }
    else
      c[i][j] = 0.51*(c[i][j-1] + c[i][j+1]);

    j = myrand(629) + 629;
    if (j == 630) c[i][j] = 0.5*(c[i][1258] + c[i][631]);
    else if (j == 1258) c[i][j] = 0.5*(c[i][1257] + c[i][630]);
    else if (u01() < 0.5) {
      c[i][j] = 0.49*(c[i][j-1] + c[i][j+1]);
    }
    else
      c[i][j] = 0.51*(c[i][j-1] + c[i][j+1]);
  }
}

void mutate_new1 ()
{
  int i, j;
  double u01(), gaussian();

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    j = myrand(629);
    if (j == 1) c[i][j] = 0.333*(c[i][629] + +c[i][1] + c[i][2]);
    else if (j == 629) c[i][j] = 0.333*(c[i][628] + c[i][629] + c[i][1]);
    else if (u01() < 0.5) {
      //c[i][j] = 0.3332*(c[i][j-1] + c[i][j] + c[i][j+1]);
      //c[i][j] = 0.332*(c[i][j-1] + c[i][j] + c[i][j+1]);
      c[i][j] = 0.32*(c[i][j-1] + c[i][j] + c[i][j+1]);
    }
    else {
      //c[i][j] = 0.3334*(c[i][j-1] + c[i][j] + c[i][j+1]);
      //c[i][j] = 0.334*(c[i][j-1] + c[i][j] + c[i][j+1]);
      c[i][j] = 0.34*(c[i][j-1] + c[i][j] + c[i][j+1]);
    }

    j = myrand(629) + 629;
    if (j == 630) c[i][j] = 0.333*(c[i][1258] + c[i][630] + c[i][631]);
    else if (j == 1258) c[i][j] = 0.333*(c[i][1257] + c[i][1258] + c[i][630]);
    else if (u01() < 0.5) {
      //c[i][j] = 0.332*(c[i][j-1] + c[i][j] + c[i][j+1]);
      c[i][j] = 0.32*(c[i][j-1] + c[i][j] + c[i][j+1]);
    }
    else
      //c[i][j] = 0.334*(c[i][j-1] + c[i][j] + c[i][j+1]);
      c[i][j] = 0.34*(c[i][j-1] + c[i][j] + c[i][j+1]);

    c[i][1259] = c[i][1259] + VARIANCE * gaussian();
  }
}

void smooth(int i)
{
  int j, k, start, current;
  
  // Camv
  for (j = 0; j <= 628; j++) {
    if (cams_used[i][j] == 1) {
      start = j;
      break;
    }
  }
  
  for (j = start; j <= 628; j++) {
    if (cams_used[i][j] == 1) current = j;
    else {
      c[i][j+1] = c[i][current + 1];
    }
  }
  /*
  // Camh
  for (j = 631; j <= 1258; j++) {
    if (cams_used[i][j-1] == 0) {
      for (k = j-1; k >= 630; k--) {
	if (cams_used[i][k-1] == 1) {
	  c[i][j] = c[i][k];
	  cams_used[i][j-1] = 1;
	}
      }
    }
  }
  */
}
  
	  
void mutate ()
{
  double temp, u01();

  //mutate_all();
  mutate1();
}
