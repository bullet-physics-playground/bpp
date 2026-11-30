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
; File: main.c                                              *
;************************************************************/

#include "header.h"

FILE *filefp;

void read_sphere()
{
  int i;
  double x, y, z;
  
  filefp = fopen("sphere_482.xyz", "r");

  while (fscanf(filefp, "%lf", &x) != EOF) {
    fscanf(filefp, "%lf", &y);
    fscanf(filefp, "%lf", &z);
    printf("%f %f %f\n", x, y, z);
    printf("%f %f %f\n", x, y, z+.2);
  }
  fflush(filefp);
  fclose(filefp);
}

/* Called with "gac pop_size string_length number_of_cross_over_points
                    number_of_experiments file" */

int main(argc, argv)
int argc;
char *argv[];
{
  read_sphere();

  return(EXIT_SUCCESS);
}
