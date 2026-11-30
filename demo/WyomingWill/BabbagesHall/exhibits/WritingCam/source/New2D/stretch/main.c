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
#include "pix.c"

FILE *camfp;

void take_snapshot (int k)
{
  int status;
  char buf[100];

  if ((SNAPSHOTS) && (GRAPHICS)) {
    sprintf(buf, "import -silent -window 'Linkage Demo' linkage%d.gif", k);
    if (fork() == 0)
      execlp("/bin/sh", "sh", "-c", buf, (char *) 0);
    wait(&status);
  }
}

void read_camv()
{
  int i;

  camfp = fopen("camv_orig", "r");
  
  for (i = 0; i <= 241; i++) {
    fscanf(camfp, "%lf\n", &camv_orig[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

void write_camv()
{
  int i;

  camfp = fopen("camv", "w");
  
  for (i = 0; i <= 627; i++) {
    fprintf(camfp, "%lf\n", camv[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

void read_camh()
{
  int i;

  camfp = fopen("camh_orig", "r");
  
  for (i = 0; i <= 241; i++) {
    fscanf(camfp, "%lf\n", &camh_orig[i]);
    //printf("%f\n", camh[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

void write_camh()
{
  int i;

  camfp = fopen("camh", "w");
  
  for (i = 0; i <= 627; i++) {
    fprintf(camfp, "%lf\n", camh[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

int main(argc, argv)
int argc;
char *argv[];
{
  int i;
  double f, c, j, scale, delta, temp, frac;
  
  read_camv();
  read_camh();

  scale = 600.0/241.0;
  for (i = 0; i <= 600; i++) {
    j = i/scale;
    frac = j - floor(j);
    f = camv_orig[(int)floor(j)];
    c = camv_orig[(int)ceil(j)];
    temp = (1-frac)*f + frac*c;
    printf("i = %d, j = %f, temp = %f\n", i, j, temp); 
    camv[i] = temp;
  }

  printf("Camv[600] = %f, camv[0] = %f\n", camv[600], camv[0]);
  delta = (camv[0]-camv[600])/27;
  printf("Delta = %f\n", delta);
  for (i = 601; i <= 627; i++) {
    camv[i] = camv[i-1] + delta;
    printf("i = %d, camv = %f\n", i, camv[i]); 
  }

  for (i = 0; i <= 600; i++) {
    j = i/scale;
    frac = j - floor(j);
    f = camh_orig[(int)floor(j)];
    c = camh_orig[(int)ceil(j)];
    temp = (1-frac)*f + frac*c;
    camh[i] = temp;
  }

  delta = (camh[0]-camh[600])/27;
  for (i = 601; i <= 627; i++) {
    camh[i] = camh[i-1] + delta;
  }

  write_camv();
  write_camh();
 
  //sleep(1);
  return(EXIT_SUCCESS);
}
