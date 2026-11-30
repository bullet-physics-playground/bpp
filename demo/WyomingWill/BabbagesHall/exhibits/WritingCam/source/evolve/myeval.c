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

int iround (double d)
{
  return((int)round(d));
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
  return(atan2(pivots[j].y - pivots[i].y, pivots[j].x - pivots[i].x));
}

void print_info ()
{
  double g, a, b, f;

  if (VERBOSE) {
    g = euclidean_distance(0, 3);
    a = euclidean_distance(0, 1);
    b = euclidean_distance(2, 3);
    f = euclidean_distance(1, 2);
    printf("g = %f, a = %f, b = %f, f = %f\n", g, a, b, f);
    fflush(stdout);
  }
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
  double u01(), sin();

  for (i = 0; i < 360; i++)
    camv[i] = 50.0 + 10*sin(i/12.0); // r
  //camv[i] = camv[i-1] + 5*(u01() - 0.5); // r
}

void init_camh()
{
  int i;
  double u01(), sin();

  for (i = 0; i < 360; i++)
    camh[i] = 80.0 + 10*sin(i/12.0); // r
}

// 4 Bar linkage simulation and evaluation using Law of Cosines.
double myeval (int ind)
{
  int i, angle;
  double fitness = 0.0;

  prev_footx = -DBL_MAX;
  prev_footy = -DBL_MAX;
  
  //individual = ind;
  individual = 1;

  erase_window();
  init_camv();
  init_camh();

  pivots[0].x = 0;
  pivots[0].y = 0;
  pivots[1].x = 0;

  paper = 0.5;
  for (i = 0; i < 360; i++) {
    pivots[0].x = pivots[0].x + paper;
    pivots[0].y = 0;

    draw_camv(i, i*paper);
    draw_camh(i, i*paper);
    draw_camh1(i, i*paper);
    printf("camh[%d] = %f\n", i, camh[i]);
    fflush(stdout);
    angle = (int)((180.0/M_PI)*atan2(camh[i]-75, 75.0));
    printf("Angle = %d\n", angle);
    
    pivots[1].x = pivots[0].x + camv[i+angle]*sin((M_PI/180.0)*angle);
    pivots[1].y = pivots[0].y - camv[i+angle]*cos((M_PI/180.0)*angle);
    draw_link(0,1);
    law_of_cam(0, 1, 2, 100.0, 1);           // Compute v4
    draw_feet();
    flush_graphics();
    usleep(10000);
    erase_camv(i, i*paper);
    erase_camh(i, i*paper);
    erase_camh1(i, i*paper);
    erase_link(0,1);
    erase_link(0,2);
    flush_graphics();
    usleep(10000);
  }
  /*
  if (GRAPHICS && (individual == 1)) {
    display_info(fitness, ratio, maxy - y_median, stride, 
		 g, a, length, ground * (180/M_PI), min_ratio);
    flush_graphics();
    //usleep(100000);
    //if (gen_time%10 == 0) take_snapshot(100000 + gen_time/10);
        if (gen_time % GSTEP == 0) take_snapshot1(fitness, min_ratio);
  }
  */
  return(1.0);
}
