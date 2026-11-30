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
;  File: conv.c                                             *
;************************************************************/

#include "header.h"

int reevaluations;

/* Report some statistics. */

void report()
{
   double compute_online_perf(), compute_offline_perf();

   offline_perf = compute_offline_perf();
   online_perf  = compute_online_perf();

   printf("Online Perf: %f, Offline Perf: %f, Best: %f\n",
	  online_perf, offline_perf, best);
   printf("Re-evaluations: %d\n", reevaluations);
}
