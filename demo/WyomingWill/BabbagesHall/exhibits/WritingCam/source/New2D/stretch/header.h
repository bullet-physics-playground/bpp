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
;  File: header.h                                           *
;************************************************************/

#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <unistd.h>

#define TWO_PI (2.0 * M_PI)

#define MAX_BITS 1001          // Maximum length of chromosomes 
#define MAX_POP  501           // Maximum population size 

#define CROSS_OVER .6          // Crossover rate of 60% 

int sh[MAX_POP];	       // Shuffle array 

double p1[MAX_POP][MAX_BITS];  // Population 1 
double p2[MAX_POP][MAX_BITS];  // Population 2 
double b[MAX_BITS];	       // Best Individual seen so far 
double f[MAX_POP];	       // Fitness array 
double v1[MAX_POP];	       // Holds prior fitness values - useful
			       // for avoiding evaluation of individuals 
double v2[MAX_POP];	       // Holds prior fitness values - useful
                               //  for avoiding evaluation of individuals 
double (*c)[MAX_BITS];	       // Current population pointer 
double (*o)[MAX_BITS];	       // Old population pointer 

double *c_value;               // Current prior fitness value pointer 
double *o_value;               // Old prior fitness value pointer 

int size;		       // Current size of population 
int length;		       // Current size of individual 
int gen_time;		       // Number of generations 
int bits;		       // Total number of bits 
int evals;		       // Number of evaluations done this trial 
int iteration;		       // How many iterations of the GA so far 
int new_best;                  // Set to 1 if we have a NEW best individual 
int use_best;                  // Set to 1 if initialize with "best" file
int reevaluations;             // The number of re-evaluated individuals 

double total_fitness;	       // Total Fitness of everyone 
double total_best_fitness;     // Total fitness of the best ever eval 
double total_computed_fitness; // Total fitness of every eval'ed individual 
double best;		       // Best individual seen so far 
double solution;               // The actual solution to the problem 
double offline_perf;           // The current offline performance 
double online_perf;            // The current online performance 
double conv;                   // The current population convergence 
double paper;

// Code for the linkage simulation

#define SNAPSHOTS 1           // Take snapshots?
#define GRAPHICS  1           // Visualize or not?
#define LINKAGE   1           // Visualize linkage or not?
#define VERBOSE   1           // Verbosity?
#define GSTEP     1           // Graphics visualization time step

#define WIDTH     800        // Graphics window width
#define HEIGHT    800        // Graphics window height

struct target {               // Location of points on target trajectory
  double x, y;
  double d;                   // Closest distance
} targets[500];

struct pivot {                // Pivots are what used to be particles
  double x, y;
} pivots[15];

double footy_array[1000001];  // Array to hold y position of foot
double footx_array[1000001];  // Array to hold y position of foot
int asize;                    // Number of elements in above array

double camh_orig[700];             // r of cam for 360 degree values
double camv_orig[700];             // r of cam for 360 degree values

double camh[700];             // r of cam for 360 degree values
double camv[700];             // r of cam for 360 degree values
