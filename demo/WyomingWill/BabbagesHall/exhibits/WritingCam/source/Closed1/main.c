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

void take_snapshot (int k)
{
  int status;
  char buf[100];

  if ((SNAPSHOTS) && (GRAPHICS)) {
    sprintf(buf, "import -silent -window 'Cam Demo' linkage%d.gif", k);
    if (fork() == 0)
      execlp("/bin/sh", "sh", "-c", buf, (char *) 0);
    wait(&status);
  }
}

void init_targets ()
{
  int i;
  double x, y;
  FILE *fpin;             // Target coordinates file

  if ((fpin = fopen("targets", "r")) == NULL) {
    printf("Cannot open targets file\n");
    printf("Exiting process\n");
    exit(1);
  }

  NT = 0;
  while (fscanf(fpin, "%lf", &x) != EOF) {
    fscanf(fpin, "%lf", &y);
    // For alien
    //targets[NT].x = x;
    //targets[NT].y = y;
    // For Daisy
    targets[NT].x = x-25;
    targets[NT].y = y-175;
    //targets[NT].y = y-80;

    printf("Target %d at %f, %f\n", NT, targets[NT].x, targets[NT].y);
    fflush(stdout);
    NT++;
  }
  fclose(fpin);
  paper = 0;
  printf("Paper speed = %f\n", paper);
}

void display_targets()
{
  int i;

  for (i = 0; i < NT; i++) display_target(targets[i].x, targets[i].y);
  flush_graphics();
}

void draw_link (int i, int j)
{
  if (GRAPHICS) {
    display_pivot(pivots[i].x, pivots[i].y);
    display_pivot(pivots[j].x, pivots[j].y);
    draw_line(pivots[i].x, pivots[i].y, pivots[j].x, pivots[j].y, 0);
  }
}

void erase_link (int i, int j)
{
  if (GRAPHICS) {
    erase_pivot(pivots[i].x, pivots[i].y);
    erase_pivot(pivots[j].x, pivots[j].y);
    erase_line(pivots[i].x, pivots[i].y, pivots[j].x, pivots[j].y);
  }
}

int main(argc, argv)
int argc;
char *argv[];
{
  int r, index, paper = 0;
  double angle, angle1, pen_length;
  FILE *fpout;             

  camh_x = atoi(argv[1]);
  camh_y = atoi(argv[2]);
  pen_length = atoi(argv[3]);
  
  if (GRAPHICS) init_graphics(WIDTH, HEIGHT);
  init_center(WIDTH, HEIGHT); 
  init_targets();

  if (GRAPHICS) erase_window();

  for (r = 0; r <= 627; r++) {
    camv[r] = -1;
    camh[r] = -1;
  }
  
  for (r = 0; r <= 627; r++) {
    pivots[0].x = 0;
    pivots[0].y = 0;

    pivots[2].x = targets[r].x;
    pivots[2].y = targets[r].y;

    angle1 = atan2(targets[r].y, targets[r].x);
    angle = atan2(targets[r].x, -targets[r].y);

    // Counterclockwise
    //index = r + (int)100*angle;
    //if (index >= 628) break;
    //else if (index < 0) index = index + 628;

    // Let's see if this goes to the left.
    index = r - (int)(100*angle);
    if (index >= 628) index = index - 628;
    if (index < 0) index = index + 628;

    pivots[1].x = pivots[2].x - pen_length*cos(angle1);
    pivots[1].y = pivots[2].y - pen_length*sin(angle1); 

    camv[index] = sqrt(pivots[1].x*pivots[1].x + pivots[1].y*pivots[1].y);
    //camh[r] = 75 + 75*tan(angle);
    camh[r] = camh_x + camh_y*tan(angle);
    printf("Angle %f, tan(angle) = %f, Camh[%d] = %f, Index = %d, camv[%d] = %f\n",
	   angle, tan(angle), r, camh[r], index, index, camv[index]);
    fflush(stdout);
    if (GRAPHICS) {
      //if (0) {
      display_targets();
      draw_link(0,1);
      draw_link(0,2);
      draw_camv(r, r*paper, 1);
      draw_camh(r, r*paper);
      draw_camh_sideways(r, r*paper);
      flush_graphics();
      //take_snapshot(100000+r);
    }
    usleep(100000);

    if (GRAPHICS) {
      //if (0) {
      erase_camv(r, r*paper);
      erase_camh(r, r*paper);
      erase_camh_sideways(r, r*paper);
      erase_link(0,1);
      erase_link(0,2);
      flush_graphics();
    }
    //usleep(100);
  }

  if ((fpout = fopen("camv", "w")) == NULL) {
    printf("Cannot open camv file\n");
    printf("Exiting process\n");
    exit(1);
  }
  for (r = 0; r <= 627; r++) {
    //fprintf(fpout, "%d %f\n", r, camv[r]);

    if (camv[r] != -1)
      fprintf(fpout, "%d %f\n", r, camv[r]);
    // One -1's
    else if ((camv[r-1] != -1) && (camv[r+1] != -1))
      fprintf(fpout, "%d %f\n", r, camv[r-1]+(camv[r+1]-camv[r-1])/2.0);
    // Two -1's in a row
    else if ((camv[r-1] != -1) && (camv[r+2] != -1)) {
      fprintf(fpout, "%d %f\n", r, camv[r-1]+(camv[r+2]-camv[r-1])/3.0);
      fprintf(fpout, "%d %f\n", r+1, camv[r-1]+2.0*(camv[r+2]-camv[r-1])/3.0);
      //fprintf(fpout, "%d %f\n", r, (2.0*camv[r-1]/3.0)+(1.0*camv[r+2]/3.0));
      //fprintf(fpout, "%d %f\n", r+1, (1.0*camv[r-1]/3.0)+(2.0*camv[r+2]/3.0));
      r++;
    }
    // Three -1's in a row
    else if ((camv[r-1] != -1) && (camv[r+3] != -1)) {
      fprintf(fpout, "%d %f\n", r, camv[r-1]+(camv[r+3]-camv[r-1])/4.0);
      fprintf(fpout, "%d %f\n", r+1, camv[r-1]+2.0*(camv[r+3]-camv[r-1])/4.0);
      fprintf(fpout, "%d %f\n", r+2, camv[r-1]+3.0*(camv[r+3]-camv[r-1])/4.0);
      r = r + 2;
    }
    else fprintf(fpout, "%d %f\n", r, camv[r]);
  }
  fclose(fpout);

  if ((fpout = fopen("camh", "w")) == NULL) {
    printf("Cannot open camh file\n");
    printf("Exiting process\n");
    exit(1);
  }
  for (r = 0; r <= 627; r++) {
    if (camh[r] == -1) camh[r] = camh[r-1];
    if (r < 240) // Only using part of the cam
      fprintf(fpout, "%d %f\n", r, camh[r]);
    else
      fprintf(fpout, "%d %f\n", r, 10.0);
  }
  fclose(fpout);

  r--;
  if (GRAPHICS) {
    //if (0) {
    display_targets();
    draw_link(0,1);
    draw_link(0,2);
    draw_camv(r, r*paper, 1);
    draw_camh(r, r*paper);
    draw_camh_sideways(r, r*paper);
    flush_graphics();
    take_snapshot(100000);
  }

  return(EXIT_SUCCESS);
}
