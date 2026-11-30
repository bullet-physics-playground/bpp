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

void init_camv()
{
  int i;

  camfp = fopen("camv", "w");
  
  for (i = 0; i <= 627; i++) {
    camv[i] = 50.0 + 10*sin(i/12.0); // r
    fprintf(camfp, "%a\n", camv[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

void init_camh()
{
  int i;

  camfp = fopen("camh", "w");
  
  for (i = 0; i <= 627; i++) {
    camh[i] = 80.0 + 10*sin(i/7.0); // r
    fprintf(camfp, "%a\n", camh[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

void read_camv()
{
  int i;

  camfp = fopen("camv", "r");
  
  for (i = 0; i <= 627; i++) {
    fscanf(camfp, "%lf\n", &camv[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

void read_camh()
{
  int i;

  camfp = fopen("camh", "r");
  
  for (i = 0; i <= 627; i++) {
    fscanf(camfp, "%lf\n", &camh[i]);
    //printf("%f\n", camh[i]);
  }
  fflush(camfp);
  fclose(camfp);
}

/* Called with "gac pop_size string_length number_of_cross_over_points
                    number_of_experiments file" */

int main(argc, argv)
int argc;
char *argv[];
{
  if (GRAPHICS) init_graphics(WIDTH, HEIGHT);
  init_center(WIDTH, HEIGHT); 
  erase_window();

  read_camv();
  read_camh();
  draw_camh(0, 0);

  take_snapshot(1);
 
  sleep(1);
  return(EXIT_SUCCESS);
}
