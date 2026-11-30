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

int hit[WIDTH+200][HEIGHT+200];        // Whether pixel has been hit or not

int individual;                // The number of the individual. Cheating.

double footx, footy;
double prev_footx, prev_footy;
double max_hausdorff; 
double total;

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
  //printf("%f %f %f %f\n",
  //	 pivots[j].y, pivots[i].y, pivots[j].x, pivots[i].x);
  //fflush(stdout);
  return(atan2(pivots[j].y - pivots[i].y, pivots[j].x - pivots[i].x));
}

// Set target distances back to a large value
void reinit_targets ()
{
  int i;

  for (i = 0; i < NT; i++) targets[i].d = 1000.0;
}

// This was originally created for 100 target points.
// Expanded to 600 points, so had to divide i by 6 everywhere
// to get same curve
void init_targets ()
{
  int i;
  double x, y;
  FILE *fpin;             // Target coordinates file

  NT = 600;
  /*
  // Try to open ppm picture file for reading. Exit if fail.  
  if ((fpin = fopen("targets", "r")) == NULL) {
    printf("Cannot open targets file\n");
    printf("Exiting process\n");
    exit(1);
  }

  while (fscanf(fpin, "%lf", &x) != EOF) {

    fscanf(fpin, "%lf", &y);
    targets[NT].x = x;
    targets[NT].y = y;
    printf("Target %d at %f, %f\n", NT, targets[NT].x, targets[NT].y);
    NT++;
  }

  fclose(fpin);
  */

  for (i = 0; i < NT; i++) {
    targets[i].x = (i/6.0) + 10*cos((i/6.0)/5.0);
    targets[i].y = 20*sin((i/6.0)/10.0)-150;
  }
  
  // Set target distances to a large value
  for (i = 0; i < NT; i++) targets[i].d = 1000.0;
  //printf("There are %d targets\n", NT);

  if (GRAPHICS && (individual == 1)) {
    erase_window();
    for (i = 0; i < NT; i++) {
      //printf("Target %d at (%f, %f)\n", i, targets[i].x, targets[i].y);
      display_target(targets[i].x, targets[i].y);
    }
    flush_graphics();
    //sleep(1);
  }
}

void display_targets()
{
  int i;
  
  for (i = 0; i < NT; i++) {
    display_target(targets[i].x, targets[i].y);
  }
  flush_graphics();
}

double pen_fitness (double penx, double peny)
{
  int i;
  double temp;

  temp = sqrt((penx - targets[T_num].x)*(penx - targets[T_num].x) +
	      (peny - targets[T_num].y)*(peny - targets[T_num].y));
  if (temp < targets[T_num].d) targets[T_num].d = temp; // New min for target
  T_num++;

  if (temp > max_hausdorff) max_hausdorff = temp;
  total = total + temp;
  //printf("\nDistance to pen from target %d = %f, Hausdorff = %f\n", 
  //	 T_num, temp, max_hausdorff);
  return(temp);                                   // Return min d for pen
}

/*
double pen_fitness (int r, double penx, double peny)
{
  int i;
  double temp, min = 1000.0;

  if (r == 0) { // First pen position, check against first target
    temp = sqrt((penx - targets[r].x)*(penx - targets[r].x) +
		(peny - targets[r].y)*(peny - targets[r].y));
    if (temp < targets[r].d) targets[r].d = temp; // New min for target
    if (temp < min) min = temp;                   // New min d for pen
  }
  else if (T_num == NT - 1) { // Last target
    temp = sqrt((penx - targets[T_num].x)*(penx - targets[T_num].x) +
		(peny - targets[T_num].y)*(peny - targets[T_num].y));
    if (temp < targets[T_num].d) targets[T_num].d = temp; // New min 
    if (temp < min) min = temp;                   // New min d for pen
  }
  else { // Check currrent target and next
    temp = sqrt((penx - targets[T_num].x)*(penx - targets[T_num].x) +
		(peny - targets[T_num].y)*(peny - targets[T_num].y));
    printf("Distance of pen to target %d = %f\n", T_num, temp);
    if (temp < targets[T_num].d) targets[T_num].d = temp; // New min 
    if (temp < min) min = temp;                   // New min d for pen

    temp = sqrt((penx - targets[T_num+1].x)*(penx - targets[T_num+1].x) +
		(peny - targets[T_num+1].y)*(peny - targets[T_num+1].y));
    printf("Distance of pen to target %d = %f\n", T_num+1, temp);
    if (temp < targets[T_num+1].d) targets[T_num+1].d = temp; // New min 
    if (temp < min) { // Advance to next target if closer to pen
      min = temp;                   // New min d for pen
      T_num++;
    }
  }

  if (min > max_hausdorff) max_hausdorff = min;
  total = total + min;
  printf("\nMin distance to pen from target %d = %f, Hausdorff = %f\n", 
	 T_num, min, max_hausdorff);
  return(min);                                   // Return min d for pen
}
*/

void initialize_hit_matrix ()
{
  int i, j;
  
  for (i = 0; i < WIDTH+200; i++) {
    for (j = 0; j < HEIGHT+200; j++) {
      hit[i][j] = 0;
    }
  }
}


void draw_feet ()
{
  int i, j;

  if (GRAPHICS && (individual == 1)) {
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

void erase_feet ()
{
  int i, j;

  if (GRAPHICS && (individual == 1)) {
    for (i = 0; i < WIDTH; i++) {
      for (j = 0; j < HEIGHT; j++) {
	if (hit[i][j] != 0) {
	  erase_foot(i, j);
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
    if (((int)(CENTERX + x) > 0) && ((int)(CENTERX + x) < 1000) &&
	((int)(CENTERY + y) > 0) && ((int)(CENTERY + y) < 1000)) {
      //printf("Hit at %d %d\n", (int)(CENTERX + x), (int)(CENTERY + y));
      hit[(int)(CENTERX + x)][(int)(CENTERY + y)] = number;
    }
  }
}

void store_foot(double footx, double footy)
{
  int number = 5;

  if (prev_footx == -DBL_MAX) {
    prev_footx = footx;
    prev_footy = footy;
    if (GRAPHICS) {
      if (((int)(CENTERX + footx) > 0) && ((int)(CENTERX + footx) < 1000) &&
	  ((int)(CENTERY + footy) > 0) && ((int)(CENTERY + footy) < 1000)) {
	//printf("Hit at %d %d\n", (int)(CENTERX + footx), (int)(CENTERY + footy));
	hit[(int)(CENTERX + footx)][(int)(CENTERY + footy)] = number;
      }
    }
  }
  else {
    fill_trajectory(prev_footx, prev_footy, footx, footy, number);
    prev_footx = footx;
    prev_footy = footy;
  }
}

void draw_link (int i, int j)
{
  if (GRAPHICS && (individual == 1)) {
    display_pivot(pivots[i].x, pivots[i].y);
    display_pivot(pivots[j].x, pivots[j].y);
    draw_line(pivots[i].x, pivots[i].y, pivots[j].x, pivots[j].y, 0);
  }
}

void erase_link (int i, int j)
{
  if (GRAPHICS && (individual == 1)) {
    erase_pivot(pivots[i].x, pivots[i].y);
    erase_pivot(pivots[j].x, pivots[j].y);
    erase_line(pivots[i].x, pivots[i].y, pivots[j].x, pivots[j].y);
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
  if (GRAPHICS && (individual == 1)) draw_link(v1, v3);
  if (foot) store_foot(pivots[v3].x, pivots[v3].y);
  pen_fitness(pivots[v3].x, pivots[v3].y); // This is the pen
}
/*
void init_camv()
{
  int i;

  for (i = 0; i <= 628; i++)
    camv[i] = 50.0 + 10*sin(i/12.0); // r
}

void init_camh()
{
  int i;

  for (i = 0; i <= 628; i++)
    camh[i] = 80.0 + 10*sin(i/7.0); // r
}
*/

// 4 Bar linkage simulation and evaluation using Law of Cosines.
double myeval (int ind)
{
  int i, j, r, index;
  double angle, fitness = 0.0;

  prev_footx = -DBL_MAX;
  prev_footy = -DBL_MAX;
  
  //individual = ind;
  individual = 1;

  init_targets();
  T_num = 0;
  max_hausdorff = 0;
  total = 0;
  
  if (GRAPHICS && (individual == 1)) erase_window();
  //init_camv();
  //init_camh();
  
  for (j = 0; j <= 628; j++) {
    camv[j] = c[ind][j+1];    // camv
    camh[j] = c[ind][j+629+1]; // camh
  }
  paper = c[ind][1259];
  //paper = 0.145149;
  
  initialize_hit_matrix();
  
  pivots[0].x = 0;
  pivots[0].y = 0;
  pivots[1].x = 0;

  //for (r = 0; r <= 628; r++) {
  for (r = 0; r < 600; r++) {
    //for (r = 0; r < 100; r++) {
    if (GRAPHICS && (individual == 1)) display_targets();
    
    pivots[0].x = pivots[0].x + paper;
    pivots[0].y = 0;

    if (GRAPHICS && (individual == 1)) {
      draw_camv(r, r*paper);
      draw_camh(r, r*paper);
      draw_camh_sideways(r, r*paper);
    }
    //printf("camh[%d] = %f\n", r, camh[r]);
    angle = atan2(camh[r]-75, 75.0);
    //printf("Angle = %f\n", angle);
    //fflush(stdout);

    index = r+(int)(100*angle);
    if (index >= 628) index = index%628;
    if (index < 0) index = index + 628;

    //printf("Array index at %d\n", index);
    pivots[1].x = pivots[0].x + camv[index]*sin(angle);
    pivots[1].y = pivots[0].y - camv[index]*cos(angle);
    if (GRAPHICS && (individual == 1)) draw_link(0,1);
    //printf("Begin Law of Cam\n");
    fflush(stdout);
    law_of_cam(0, 1, 2, 100.0, 1);  
    //printf("Finished Law of Cam\n");
    fflush(stdout);
    if (GRAPHICS && (individual == 1)) {
      erase_feet();
      draw_feet();
      flush_graphics();
    }
    //usleep(100000);

    if ((r < 628) && GRAPHICS && (individual == 1)) {
      erase_camv(r, r*paper);
      erase_camh(r, r*paper);
      erase_camh_sideways(r, r*paper);
      erase_link(0,1);
      erase_link(0,2);
      flush_graphics();
    }
    //usleep(100);
  }

  if (GRAPHICS && (individual == 1)) {
    //display_info(fitness, ratio, maxy - y_median, stride, 
    //		 g, a, length, ground * (180/M_PI), min_ratio);
    flush_graphics();
      take_snapshot(1000+gen_time);
  }

  for (i = 0; i < NT; i++) { // Loop through all targets
    if (targets[i].d > max_hausdorff) max_hausdorff = targets[i].d;
    total = total + targets[i].d;
  }
  printf("Individual %d, Hausdorff distance is %f\n", ind, max_hausdorff);
  printf("Individual %d, Total distance is %f\n", ind, total);
  fflush(stdout);
  //return(2000.0 - max_hausdorff);
  return(50000.0 - total);
}
