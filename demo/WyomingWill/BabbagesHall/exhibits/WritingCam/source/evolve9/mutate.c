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

//double VARIANCE = 10.0;     // Variance of Gaussian mutation
//double VARIANCE = 5.0;     // Variance of Gaussian mutation
double VARIANCE = 1.0;     // Variance of Gaussian mutation
//double VARIANCE = 0.5;       // Variance of Gaussian mutation
//double VARIANCE = 0.1;       // Variance of Gaussian mutation

//double VARIANCE = 0.01;    // Variance of Gaussian mutation
//double VARIANCE = 0.001;   // OK for mutate1
//double VARIANCE = 0.0001;  // Variance of Gaussian mutation
//double VARIANCE = 0.00001;  // Variance of Gaussian mutation
//double VARIANCE = 0.000001;  // Variance of Gaussian mutation
//double VARIANCE = 0.0000001;  // Good for mutate_all
//double VARIANCE = 0.00000001;  // Good for mutate_all
//double VARIANCE = 0.000000001;  // Good for mutate_all
//double VARIANCE = 0.0000;  // Variance of Gaussian mutation

void mutate_value (int i, int j)
{
  double gaussian();

  c[i][j] = c[i][j] + VARIANCE * gaussian();
}

// Gaussian mutation of one real-valued allele per 
// individual in the population.

void mutate1 ()
{
  int i, j;
  double gaussian();
  
  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    j = myrand(length);
    //j = 3*length/4 + myrand(length/4);
    mutate_value(i, j);
  }
}

void mutate_worst ()
{
  int i, j;

  printf("Mutating worst allele %d\n", worst_allele);
  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    j = worst_allele;
    mutate_value(i, j);
  }
}

// Gaussian mutation of all real-valued alleles in the population.

void mutate_all ()
{
  int i, j;
  double gaussian();
  
  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    for (j = 1; j <= length; j++) {
      mutate_value(i, j);
    }
  }
}

void fix_unused(int i)
{
  int j, k, start, used;
  
  // Camv

  for (j = 0; j <= 627; j++) {
    if (cams_used[i][j] == 1) {
      start = j;
      break;
    }
  }

  // Remember, camv[j] = c[ind][j+1];
  for (j = start; j <= 627; j++) {
    if (cams_used[i][j] == 1) {
      used = j;
      //printf("camv[%d][%d] was used.\n", i, used);
    }
    else {
      //printf("camv[%d][%d] was not used.\n", i, j);
      c[i][j+1] = c[i][used + 1]; // Original
      //printf("Setting c[%d][%d] = c[%d][%d], because camv[%d][%d] was used.\n",
      //	     i, j+1, i, used+1, i, used);
    }
  }
}

void smooth_cams()
{
  int i, j, m;
  double temp[1700];
  double k = 0.99999;

  for (i = 1; i <= size; i++) {
    c_value[i] = -1.0;
    /*
    for (j = 2; j <= 628; j++) {
      temp[j] = (((1-k)/2)*c[i][j+1] + k*c[i][j] + ((1-k)/2)*c[i][j-1]);
    }
    for (j = 2; j <= 628; j++) {
      c[i][j] = temp[j];
    }
    */
    // This might have promise

    j = 1+myrand(649);
    c[i][j] = (c[i][j-1] + c[i][j] + c[i][j+1])/3.0;

    /*
    for (j = 631; j <= 1257; j++) {
      temp[j] = (((1-k)/2)*c[i][j+1] + k*c[i][j] + ((1-k)/2)*c[i][j-1]);
    }
    for (j = 631; j <= 1257; j++) {
      c[i][j] = temp[j];
    }
    */
  }
}
 
	  
void mutate ()
{
  int i;
  double temp, u01();

  mutate1();
  //mutate_worst();
  
}
