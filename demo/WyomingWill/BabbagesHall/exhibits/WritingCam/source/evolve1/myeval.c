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
; File: myeval.c                                            *
;************************************************************/

#include <float.h>
#include <math.h>
#include <unistd.h>
#include <float.h>

#include "header.h"
#include "pix.c"

int hit[WIDTH][HEIGHT];        // Whether pixel has been hit or not

int individual;                // The number of the individual. Cheating.
int feasible;                  // Whether acos can solve the triangle or not
int steps;                     // Time step of simulation
int bottom_heavy;              // Whether trajectory is top or bottom heavy

double ground;                 // Angle of ground link
double footx, footy;
double prev_footx, prev_footy;
double lowest_foot_x;
double lowest_foot_y;          // Actually, it's the largest y value
double top, bottom;            // Area of top and bottom
double maxx, maxy, minx, miny; // Boundaries of the foot trajectory
double stride;                 // Length of median, i.e., stride length
double min_ratio;              // How close a slider gets to the slide point

FILE *targetfp, *camfp;

/*-----------------------------------------------------------------------*/

void take_snapshot (int k)
{
  int status;
  char buf[100];

  if ((SNAPSHOTS) && (GRAPHICS) && (individual == 1)) {
    sprintf(buf, "import -silent -window 'Linkage Demo' linkage%d.gif", k);
    if (fork() == 0)
      execlp("/bin/sh", "sh", "-c", buf, (char *) 0);
    wait(&status);
  }
}

void take_snapshot1 (float f, float r)
{
  int status;
  char buf[100];

  if ((SNAPSHOTS) && (GRAPHICS) && (individual == 1)) {
    sprintf(buf, "import -silent -window 'Linkage Demo' linkage%f_%f.gif", f, r);
    if (fork() == 0)
      execlp("/bin/sh", "sh", "-c", buf, (char *) 0);
    wait(&status);
  }
}

// Distance between two pivots i and j
double euclidean_distance (int i, int j)
{
  return(sqrt((pivots[i].x - pivots[j].x)*(pivots[i].x - pivots[j].x) + 
	      (pivots[i].y - pivots[j].y)*(pivots[i].y - pivots[j].y)));
}

// Angle two pivots i and j
double compute_angle (int i, int j)
{
  printf("%f %f %f %f\n",
	 pivots[j].y, pivots[i].y, pivots[j].x, pivots[i].x);
  fflush(stdout);
  return(atan2(pivots[j].y - pivots[i].y, pivots[j].x - pivots[i].x));
}

void initialize_hit_matrix ()
{
  int i, j;
  
  for (i = 0; i < WIDTH; i++) {
    for (j = 0; j < HEIGHT; j++) {
      hit[i][j] = 0;
    }
  }
}

void draw_feet ()
{
  int i, j;

  if (GRAPHICS && (steps%GSTEP == 0) && (individual == 1)) {
    for (i = 0; i < WIDTH; i++) {
      for (j = 0; j < HEIGHT; j++) {
	if (hit[i][j] != 0) {
	  display_foot(i, j, hit[i][j]);
	  //usleep(1000);
	}
      }
    }
    flush_graphics();
  }
}

void fill_trajectory(x1, y1, x2, y2, number)
double x1, y1, x2, y2;
int number;
{
  double x, y, t;
  double diffy, diff, inc;

  diff = fabs(x1 - x2);
  diffy = fabs(y1 - y2);
  if (diffy > diff) diff = diffy;
  inc = 0.5/diff;

  for (t = 0; t <= 1; t = t + inc) {
    //for (t = 0; t <= 1; t++) { // No fill
    x = (1.0 - t)*x1 + t*x2; 
    y = (1.0 - t)*y1 + t*y2; 
    hit[(int)(CENTERX + x)][(int)(CENTERY + y)] = number;
  }
}

void store_foot(double footx, double footy)
{
  int number = 5;

  if (footx > maxx) maxx = footx;
  if (footx < minx) minx = footx;

  if (footy > maxy) maxy = footy;
  if (footy < miny) miny = footy;

  fprintf(targetfp, "%a %a\n", footx, footy);

  if (prev_footx == -DBL_MAX) {
    prev_footx = footx;
    prev_footy = footy;
    hit[(int)(CENTERX + footx)][(int)(CENTERY + footy)] = number;
    //hit_angle[(int)(CENTERX + footx)][(int)(CENTERY + footy)] = 0;
  }
  else {
    fill_trajectory(prev_footx, prev_footy, footx, footy, number);
    prev_footx = footx;
    prev_footy = footy;
  }

  footy_array[steps] = footy; 
  footx_array[steps] = footx; 
}

void draw_link (int i, int j)
{
  if (GRAPHICS && (steps%GSTEP == 0) && (individual == 1)) {
    if (LINKAGE) {
      display_pivot(pivots[i].x, pivots[i].y);
      display_pivot(pivots[j].x, pivots[j].y);
      draw_line(pivots[i].x, pivots[i].y, pivots[j].x, pivots[j].y, 0);
    }
  }
}

void erase_link (int i, int j)
{
  if (GRAPHICS && (steps%GSTEP == 0) && (individual == 1)) {
    if (LINKAGE) {
      erase_pivot(pivots[i].x, pivots[i].y);
      erase_pivot(pivots[j].x, pivots[j].y);
      erase_line(pivots[i].x, pivots[i].y, pivots[j].x, pivots[j].y);
    }
  }
}

double law_of_cam (v1, v2, v3, l, foot)
int v1, v2, v3, foot;
double l;
{
  double slope = compute_angle(v1, v2);

  // Distance and angle of two known points - the baseline
  pivots[v3].x = pivots[v2].x + cos(slope) * l;
  pivots[v3].y = pivots[v2].y + sin(slope) * l;
  draw_link(v1, v3);
  if (foot) store_foot(pivots[v3].x, pivots[v3].y);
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

// 4 Bar linkage simulation and evaluation using Law of Cosines.
double myeval (int ind)
{
  int i, index;
  double angle, fitness = 0.0;

  prev_footx = -DBL_MAX;
  prev_footy = -DBL_MAX;

  targetfp = fopen("target_pts", "w");
  
  //individual = ind;
  individual = 1;

  erase_window();
  init_camv();
  init_camh();

  pivots[0].x = 0;
  pivots[0].y = 0;
  pivots[1].x = 0;

  paper = 0.5;
  for (i = 0; i <= 627; i++) {
    pivots[0].x = pivots[0].x + paper;
    pivots[0].y = 0;

    draw_camv(i, i*paper);
    draw_camh(i, i*paper);
    draw_camh_sideways(i, i*paper);
    printf("camh[%d] = %f\n", i, camh[i]);

    angle = atan2(camh[i]-75, 75.0);
    index = i+(int)(100*angle);
    if (index >= 628) index = index - 628;
    else if (index < 0) index = index + 628;
    printf("Index = %d, Angle = %f\n", index, angle);
    fflush(stdout);

    //display_target(200*sin(i/100.0), 200*cos(i/100.0));
		  
    pivots[1].x = pivots[0].x + camv[index]*sin(angle);
    pivots[1].y = pivots[0].y - camv[index]*cos(angle);
    draw_link(0,1);
    printf("Begin Law of Cam\n");
    fflush(stdout);
    law_of_cam(0, 1, 2, 100.0, 1);  
    printf("Finished Law of Cam\n");
    fflush(stdout);
    draw_feet();
    flush_graphics();
    if (i == 627) take_snapshot(gen_time);
    //usleep(100000);

    erase_camv(i, i*paper);
    erase_camh(i, i*paper);
    erase_camh_sideways(i, i*paper);
    erase_link(0,1);
    erase_link(0,2);
    flush_graphics();
    //usleep(1000);
  }

  fflush(targetfp);
  fclose(targetfp);
  sleep(10);
  
  return(1.0);
}
