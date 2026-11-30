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
    targets[NT].x = x-25;
    targets[NT].y = y-175;
    if (targets[NT].x < minx) minx = targets[NT].x;
    if (targets[NT].x > maxx) maxx = targets[NT].x;

    printf("Target %d at %f, %f\n", NT, targets[NT].x, targets[NT].y);
    fflush(stdout);
    NT++;
  }
  paper = (maxx-minx)/628.0; // Horizontal speed of paper, for funky
  
  fclose(fpin);
  printf("Paper speed = %f\n", paper);
}

void display_targets()
{
  int i;
  
  for (i = 0; i < NT; i++) display_target(targets[i].x, targets[i].y);
  flush_graphics();
}

double pen_fitness (double penx, double peny, int i, int r)
{
  double temp, u01();

  temp = sqrt((penx - targets[T_num].x)*(penx - targets[T_num].x) +
	      (peny - targets[T_num].y)*(peny - targets[T_num].y));
  if (temp > worst) {
    //if (u01() < 0.5) worst_allele = i;
    //else
    worst_allele = r+628;
    worst = temp;
  }
  total = total + temp;
  printf("\nDistance to pen from target %d = %f, total = %f\n", T_num, temp, total);
  T_num++;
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

double law_of_cam (v1, v2, v3, l, foot, i, r)
int v1, v2, v3, foot, i, r;
double l;
{
  double slope = compute_angle(v1, v2);

  // Distance and angle of two known points - the baseline
  pivots[v3].x = pivots[v2].x + cos(slope) * l;
  pivots[v3].y = pivots[v2].y + sin(slope) * l;
  //if (GRAPHICS && (individual == 1)) draw_link(v1, v3);
  if (foot) store_foot(pivots[v3].x, pivots[v3].y);
  pen_fitness(pivots[v3].x, pivots[v3].y, i, r); // This is the pen
}

// 4 Bar linkage simulation and evaluation using Law of Cosines.
double myeval (int ind)
{
  int i, j, r, index;
  double angle;

  camh_x = 60.0;
  camh_y = 60.0;
    
  prev_footx = -DBL_MAX;
  prev_footy = -DBL_MAX;
  
  individual = ind;
  //individual = 1;

  paper = 0.0;
  T_num = 0;
  total = 0;
  worst = 0.0;
  
  fix_unused(ind); // This should not change the fitness
  
  if (GRAPHICS && (individual == 1)) erase_window();
  
  for (j = 0; j <= 627; j++) {
    cams_used[ind][j] = 0;
    camv[j] = c[ind][j+1];    // camv
    camh[j] = c[ind][j+628+1]; // camh
  }
  
  initialize_hit_matrix();
  
  pivots[0].x = 0;
  pivots[0].y = 0;
  pivots[1].x = 0;

  for (r = 0; r <= 627; r++) {
    pivots[0].x = pivots[0].x + paper;
    pivots[0].y = 0;

    //if (GRAPHICS && (individual == 1)) {
    if (0) {
      display_targets();
      draw_camv(r, r*paper, cams_used[ind]);
      draw_camh(r, r*paper);
      draw_camh_sideways(r, r*paper);
      display_pivot(-camh_x, -camh_y);
    }
    
    //angle = atan2(camh[r]-camh_x, camh_y);
    //printf("Angle %f, camh[%d] = %f\n", angle, r, camh[r]);
    //printf("Angle = %f\n", angle);
    //fflush(stdout);

    // I think this is what decides the direction of the cam.
    // It increases to the right.
    //index = r + (int)(100*angle);
    //if (index >= 628) break;
    //if (index < 0) index = index + 628;

    // Let's see if this goes to the left.
    //index = r - (int)(100*angle);
    //if (index >= 628) index = index - 628;
    //if (index < 0) index = index + 628;
    index = r;
    
    cams_used[ind][index] = 1;
    //printf("Index = %d, Angle = %f\n", index, angle);
    //fflush(stdout);

    pivots[1].x = pivots[0].x + camh[index] - camh_x;
    pivots[1].y = pivots[0].y - camv[index] - camh_y;

    law_of_cam(0, 1, 2, 50.0, 1, index+1, r+1);
    //law_of_cam(0, 1, 2, 100.0, 1, index+1, r+1);
    //law_of_cam(0, 1, 2, 150.0, 1, index+1, r+1);

    printf("Distance from 0-1 = %f and from 0-2 = %f\n",
	   euclidean_distance(0,1), euclidean_distance(0,2)); 

    if (GRAPHICS && (individual == 1)) {
      //if (0) {
      //draw_link(0,1);
      //erase_feet();
      //draw_feet();
      //flush_graphics();
      display_targets();
      draw_camv(r, r*paper, cams_used[ind]);
      draw_camh(r, r*paper);
      draw_camh_sideways(r, r*paper);
      display_pivot(-camh_x, -camh_y);
      draw_link(0,1);
      draw_link(0,2);
      draw_feet();
      display_info(total);

      usleep(10000);
      erase_camv(r, r*paper);
      erase_camh(r, r*paper);
      erase_camh_sideways(r, r*paper);
      erase_link(0,1);
      erase_link(0,2);
      flush_graphics();
    }
  }

  r--; // Get back to last state of r
  if (GRAPHICS && (individual == 1)) {
    //if (0) {
    erase_window();
    display_targets();
    draw_camv(r, r*paper, cams_used[ind]);
    draw_camh(r, r*paper);
    draw_camh_sideways(r, r*paper);
    display_pivot(-camh_x, -camh_y);
    draw_link(0,1);
    draw_link(0,2);
    draw_feet();
    display_info(total);
    flush_graphics();
    take_snapshot(100000+gen_time);
  }

  printf("Individual %d, Total distance is %2.10f\n", ind, total);
  fflush(stdout);
  //return(50000.0 - total);
  return(500000.0 - total);
}
