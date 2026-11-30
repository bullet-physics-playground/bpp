
#include "header.h"
#include "pix.c"

#define MAX_X 2001  // Maximum number of pixels in a row
#define MAX_Y 2001  // Maximum number of rows

FILE *fpin;
FILE *fpout; 

unsigned char row_buf[3*MAX_X];        // Store all bytes in a row
unsigned char fin[MAX_X][MAX_Y][3];    // Input picture

int picw, pich;      // Picture width and height

void display_targets()
{
  int i, j;
  
  for (j = 0; j < pich; j++) {
    for (i = 0; i < picw; i++) {
      if (fin[i][j][0] == 0) display_target(i, j);
    }
  }
  flush_graphics();
}

// Get rid of comments from the input ppm file because they annoy me.
// Pray like hell they aren't more than 400 characters in length.
// Make this bigger if you think 400 is too small.
void absorb_comments()
{
  char c, buffer[400];

  while ((c = fgetc(fpin)) == '#') {
    ungetc(c, fpin);          // Really, not necessary.
    fgets(buffer, 400, fpin); 
    fputs(buffer, stdout);    // Send it to output so we can see it if we want.
  }
  ungetc(c, fpin);            // Necessary
}

// Input the original picture
void read_picture()
{
  int i, j;
  char magic[5], width[5], height[5], max[5];

  // Try to open ppm picture file for reading. Exit if fail.  
  if ((fpin = fopen("daisy5.ppm", "r")) == NULL) {
    printf("Cannot open ppm picture file\n");
    printf("Exiting process\n");
    exit(1);
  }

  absorb_comments();
  fscanf(fpin, "%s\n", magic);
  printf("%s\n", magic);

  absorb_comments();
  fscanf(fpin, "%s", width);
  picw = atoi(width);
  printf("%d\n", picw);

  absorb_comments();
  fscanf(fpin, "%s\n", height);
  pich = atoi(height);
  printf("%d\n", pich);

  absorb_comments();
  fgets(max, 5, fpin); // fscanf will read across line boundaries, so use fgets
  printf("%d\n", atoi(max));

   for (j = 0; j < pich; j++) {
     fread(row_buf, 1, 3*picw, fpin); // Read a row of a picture all at once
     for (i = 0; i < picw; i++) {
       //printf("Read in picture pixel %d %d\n", i, j);
       fin[i][j][0] = row_buf[3*i];
       fin[i][j][1] = row_buf[3*i+1];
       fin[i][j][2] = row_buf[3*i+2];
     }
   }
   fclose(fpin);
}

int main(argc, argv)
int argc;
char *argv[];
{
  int x = 0, y = 0;
  XEvent event;
  
  if (GRAPHICS) init_graphics(WIDTH, HEIGHT);
  init_center(WIDTH, HEIGHT); 
  erase_window();

  if ((fpout = fopen("targets", "w")) == NULL) {
    printf("Cannot open targets file\n");
    printf("Exiting process\n");
    exit(1);
  }

  read_picture();
  display_targets();

  /* record loop */
  while (1) {
    XNextEvent(display, &event);
    display_targets();
    display_point(x, y);
    /* keyboard events */
    if (event.type == KeyPress) {
      printf( "KeyPress: %x\n", event.xkey.keycode );

      if ( event.xkey.keycode == 0x6f) {
	erase_point(x, y);
	y--;
	display_point(x, y);
      }
      else if ( event.xkey.keycode == 0x74) {
	erase_point(x, y);
	y++;
	display_point(x, y);
      }
      else if ( event.xkey.keycode == 0x72) {
	erase_point(x, y);
	x++;
	display_point(x, y);
      }
      else if ( event.xkey.keycode == 0x71) {
	erase_point(x, y);
	x--;
	display_point(x, y);
      }
      //else if ( event.xkey.keycode == 0x41) {
      //fprintf(fpout, "%d %d\n", x, y);
      //printf("Add %d %d to trajectory\n", x, y);
      //}

      /* exit on ESC key press */

      if ( event.xkey.keycode == 0x09 ) {
	fclose(fpout);
	break;
      }
      
      if (fin[x][y][0] == 0) {
	fprintf(fpout, "%d %d\n", x, y);
	printf("Add %d %d to trajectory\n", x, y);
      }
    }
    //else if (event.type == KeyRelease) {
    //  printf( "KeyRelease: %x\n", event.xkey.keycode );
    //}
  }
  
  sleep(1);
  return(EXIT_SUCCESS);
}
