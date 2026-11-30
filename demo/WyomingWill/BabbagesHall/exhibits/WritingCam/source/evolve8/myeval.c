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
double total;

/*-----------------------------------------------------------------------*/

void take_snapshot (int k)
{
  int status;
  char buf[100];

  if ((SNAPSHOTS) && (GRAPHICS) && (individual == 1)) {
    sprintf(buf, "import -silent -window 'Cam Demo' linkage%d.gif", k);
    if (fork() == 0)
      execlp("/bin/sh", "sh", "-c", buf, (char *) 0);
    wait(&status);
  }
}

int iround (double i)
{
  return((int)round(i));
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

// This was originally created for 100 target points.
// Expanded to 600 points, so had to divide i by 6 everywhere
// to get same curve
void init_targets ()
{
  int i;
  double x, y;
  double minx = 1000.0, maxx = 0.0;
  FILE *fpin;             // Target coordinates file

  if ((fpin = fopen("targets", "r")) == NULL) {
    printf("Cannot open targets file\n");
    printf("Exiting process\n");
    exit(1);
  }

  NT = 0;
  while (fscanf(fpin, "%lf", &x) != EOF) {
    fscanf(fpin, "%lf", &y);
    targets[NT].x = x-6.2;
    targets[NT].y = y;
    if (targets[NT].x < minx) minx = targets[NT].x;
    if (targets[NT].x > maxx) maxx = targets[NT].x;

    printf("Target %d at %f, %f\n", NT, targets[NT].x, targets[NT].y);
    NT++;
  }
  paper = (maxx-minx)/628.0; // Horizontal speed of paper, for funky
  
  fclose(fpin);
  /*
  NT = 600;
  for (i = 0; i < NT; i++) {
    // Funky trajectory
    //targets[i].x = (i/6.0) + 10*cos((i/6.0)/5.0);
    //targets[i].y = 20*sin((i/6.0)/10.0)-150;
    // Circle trajectory
    targets[i].x = 30*cos((i/6.0)/10.0) + 30;
    targets[i].y = 30*sin((i/6.0)/10.0)-150;

    if (targets[i].x < minx) minx = targets[i].x;
    if (targets[i].x > maxx) maxx = targets[i].x;
  }
  paper = (maxx-minx)/600.0; // Horizontal speed of paper, for funky
  paper = 0; // For circle
  */
  printf("Paper speed = %f\n", paper);
}

void display_targets()
{
  int i;
  
  for (i = 0; i < NT; i++) display_target(targets[i].x, targets[i].y);
  flush_graphics();
}

double pen_fitness (double penx, double peny)
{
  double temp;

  temp = sqrt((penx - targets[T_num].x)*(penx - targets[T_num].x) +
	      (peny - targets[T_num].y)*(peny - targets[T_num].y));
  T_num++;
  total = total + temp;
  //printf("\nDistance to pen from target %d = %f, total = %f", T_num, temp, total);
  return(temp);                                   // Return min d for pen
}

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
  //if (GRAPHICS && (individual == 1)) draw_link(v1, v3);
  if (foot) store_foot(pivots[v3].x, pivots[v3].y);
  pen_fitness(pivots[v3].x, pivots[v3].y); // This is the pen
}

// 4 Bar linkage simulation and evaluation using Law of Cosines.
double myeval (int ind)
{
  int i, j, r, index;
  double angle;
  double f, ce, frac, temp, indexf;
  
  prev_footx = -DBL_MAX;
  prev_footy = -DBL_MAX;
  
  individual = ind;
  //individual = 1;

  T_num = 0;
  total = 0;

  fix_unused(ind); // This should not change the fitness
  
  if (GRAPHICS && (individual == 1)) erase_window();
  
  for (j = 0; j <= 628; j++) {
    cams_used[ind][j] = 0;
    camv[j] = c[ind][j+1];    // camv
    camh[j] = c[ind][j+629+1]; // camh
    real_cam[j].r = 0;
    real_cam[j].theta = 0;
  }
  
  initialize_hit_matrix();
  
  pivots[0].x = 0;
  pivots[0].y = 0;
  pivots[1].x = 0;

  for (r = 0; r <= 628; r++) {
    //for (r = 0; r < 600; r++) {
    //for (r = 0; r < 100; r++) {

    pivots[0].x = pivots[0].x + paper;
    pivots[0].y = 0;

    //if (GRAPHICS && (individual == 1)) {
    if (0) {
      display_targets();
      draw_camv(r, r*paper, cams_used[ind]);
      draw_camh(r, r*paper);
      draw_camh_sideways(r, r*paper);
    }
    //printf("camh[%d] = %f\n", r, camh[r]);
    angle = atan2(camh[r]-75, 75.0);
    //printf("Angle = %f\n", angle);
    //fflush(stdout);

    //index = r + iround(100*angle);
    indexf = r + 100*angle;
    if (indexf >= 628) indexf = indexf - 628.0;
    if (indexf < 0) indexf = indexf + 628.0;

    f = camv[(int)floor(indexf)];
    ce = camv[(int)ceil(indexf)];
    frac = indexf - floor(indexf);
    temp = (1-frac)*f + frac*ce; // Linear interpolation of camv[indexf]
    cams_used[ind][(int)floor(indexf)] = 1;
    cams_used[ind][(int)ceil(indexf)] = 1;
    
    index = iround(indexf);
    if (index >= 628) index = index%628;
    if (index < 0) index = index + 628;


    //printf("Array index at %d\n", index);
    //pivots[1].x = pivots[0].x + camv[index]*sin(angle);
    //pivots[1].y = pivots[0].y - camv[index]*cos(angle);
    printf("GA cam point %d at %f %d\n", r, camv[index], r);

    pivots[1].x = pivots[0].x + temp*sin(angle);
    pivots[1].y = pivots[0].y - temp*cos(angle);
    real_cam[r].r = temp;
    real_cam[r].theta = (r/100.0)+angle;
    printf("Real cam point %d at %f %f\n", r, real_cam[r].r, real_cam[r].theta);

    //if (GRAPHICS && (individual == 1)) draw_link(0,1);

    //printf("Begin Law of Cam\n");
    fflush(stdout);
    law_of_cam(0, 1, 2, 100.0, 1);  
    //printf("Finished Law of Cam\n");
    fflush(stdout);

    //if (GRAPHICS && (individual == 1)) {
    if (0) {
      erase_feet();
      draw_feet();
      flush_graphics();
    }
    //usleep(10000);

    //if (GRAPHICS && (individual == 1)) {
    if (0) {
      erase_camv(r, r*paper);
      erase_camh(r, r*paper);
      erase_camh_sideways(r, r*paper);
      erase_link(0,1);
      erase_link(0,2);
      flush_graphics();
    }
    //usleep(100);
  }

  r--; // Get back to last state of r
  if (GRAPHICS && (individual == 1)) {
    //if (0) {
    erase_window();
    display_targets();
    draw_camv(r, r*paper, cams_used[ind]);
    draw_camh(r, r*paper);
    draw_camh_sideways(r, r*paper);
    draw_link(0,1);
    draw_link(0,2);
    draw_feet();
    display_info(total);
    flush_graphics();
    //take_snapshot(100000+gen_time);
  }

  printf("Individual %d, Total distance is %f\n", ind, total);
  fflush(stdout);
  return(50000.0 - total);
}
