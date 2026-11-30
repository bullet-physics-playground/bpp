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
;  File: term.c                                             *
;************************************************************/

#include "header.h"

/* Return true if the GA should terminate. One can define
   lots of different termination functions, based on the
   number of evaluations, convergence, etc... NOTE, convergence
   metrics have been removed from this real-valued GA. You would
   need to add them back in. */

int termination () { return(gen_time == 1000000); }
//int termination () { return(gen_time == 2); }

