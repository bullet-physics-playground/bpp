/***********************************************************************
 *             NOTICE OF COMPUTER PROGRAM USE RESTRICTIONS             *
 *                                                                     *
 *  The program was developed by the Navy Center for Applied           *
 *  Research in Artificial Intelligence.  Its distribution and         *
 *  use are governed by a Software Use Agreement.                      *
 *                                                                     *
 ***********************************************************************
 *  pix.c  -  General graphics routines implemented in X        *
 *                                                              *
 *  Begun: 1/28/97   William Adams                              *
 *  Last Revision: 2/20/97   William Adams                      *
 *                                                              *
 ****************************************************************
 *                                                              *
 *  Usage:  The client program should include the file          *
 *          "pix.h" and link to "pix.o".  Add the x11/R5        *
 *          directories for compilation.                        *
 *                                                              *
 *  gcc client.c pix.o -o client -L/usr/local/x11/R5/lib -lX11  *
 *                                                              *
 *  gcc pix.c -c -I/usr/local/x11/R5/include                    * 
 *                                                              *
 ****************************************************************
 *                                                              *
 *  Icon bitmap: To change the icon bitmap, use the SunOS       *
 *    "Icon Editor", draw in black&white, set the format        *
 *    to "X Bitmap", and save it.  Then import the file into    *
 *    here and edit the names to match.                         *
 *                                                              *
 ****************************************************************/


#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <stdio.h>
#include <string.h>
#include "pix.h"

#define icon_bitmap_width 64
#define icon_bitmap_height 64

static char icon_bitmap_bits[] = {
   0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
   0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
   0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
   0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x07, 0x00, 0x00,
   0x00, 0x00, 0x00, 0x00, 0xf0, 0x18, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
   0x0f, 0x60, 0x00, 0x00, 0x00, 0x00, 0x00, 0xf0, 0x00, 0x80, 0x01, 0x00,
   0x00, 0x00, 0x00, 0x0f, 0x00, 0x00, 0x06, 0x00, 0x00, 0x00, 0xf0, 0x00,
   0x00, 0x00, 0x18, 0x00, 0x00, 0x00, 0x0f, 0x00, 0x00, 0x00, 0x60, 0x00,
   0x00, 0xf0, 0x00, 0x00, 0x00, 0x00, 0x80, 0x01, 0x00, 0x0f, 0x00, 0x00,
   0x00, 0x00, 0x00, 0x06, 0xf0, 0x00, 0x70, 0x00, 0x00, 0x00, 0x00, 0x08,
   0x0e, 0x00, 0x90, 0x07, 0x00, 0x00, 0x00, 0x12, 0x0e, 0x00, 0x20, 0x78,
   0x00, 0x00, 0x40, 0x20, 0x32, 0x00, 0x20, 0x80, 0x07, 0x00, 0x08, 0x48,
   0xc2, 0x00, 0x40, 0x00, 0x78, 0x00, 0x10, 0x41, 0x02, 0x03, 0x40, 0x00,
   0x80, 0x07, 0x01, 0x50, 0x02, 0x0c, 0x80, 0x00, 0x00, 0x38, 0x22, 0x82,
   0x02, 0x30, 0x80, 0x00, 0x00, 0xaf, 0x00, 0x80, 0x02, 0x40, 0x00, 0x01,
   0xf0, 0x50, 0x88, 0x90, 0x02, 0x80, 0x01, 0x01, 0x0f, 0x52, 0x02, 0x84,
   0x02, 0x00, 0x06, 0xf2, 0x80, 0x94, 0x80, 0x80, 0x02, 0x00, 0x18, 0x0e,
   0x10, 0x90, 0x10, 0x80, 0x02, 0x00, 0x60, 0x04, 0x02, 0xa9, 0x04, 0x80,
   0x02, 0x00, 0x80, 0x4b, 0x44, 0x08, 0x01, 0x80, 0x02, 0x00, 0x00, 0x92,
   0x00, 0x28, 0x01, 0x80, 0x02, 0x00, 0x00, 0x25, 0x48, 0x06, 0x02, 0x80,
   0x02, 0x00, 0x80, 0x48, 0x01, 0x04, 0x02, 0x80, 0x02, 0x00, 0x80, 0x90,
   0x40, 0x04, 0x04, 0x80, 0x02, 0x00, 0x40, 0x10, 0x09, 0x02, 0x04, 0x80,
   0x02, 0x00, 0x40, 0x10, 0x01, 0x02, 0x04, 0x80, 0x02, 0x00, 0x20, 0x20,
   0x02, 0x02, 0x08, 0x80, 0x02, 0x00, 0x10, 0x20, 0x04, 0x02, 0x08, 0x80,
   0x02, 0x00, 0x10, 0x20, 0x08, 0x01, 0x10, 0x80, 0x02, 0x00, 0x08, 0x20,
   0x10, 0x01, 0x1c, 0x80, 0x02, 0x00, 0x04, 0x20, 0x20, 0xc1, 0x03, 0x80,
   0x02, 0x00, 0x04, 0x20, 0xc0, 0x3c, 0x00, 0x80, 0x02, 0x00, 0xfe, 0xff,
   0xff, 0x03, 0x00, 0x80, 0x02, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80,
   0x02, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80, 0x02, 0x00, 0x00, 0x20,
   0x00, 0x00, 0x00, 0x80, 0x02, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80,
   0x02, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80, 0x02, 0x00, 0x00, 0x20,
   0x00, 0x00, 0x00, 0x80, 0x02, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80,
   0x02, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80, 0x0c, 0x00, 0x00, 0x20,
   0x00, 0x00, 0x00, 0x80, 0x30, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80,
   0xc0, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80, 0x00, 0x03, 0x00, 0x20,
   0x00, 0x00, 0x00, 0x80, 0x00, 0x0c, 0x00, 0x20, 0x00, 0x00, 0x00, 0x80,
   0x00, 0x30, 0x00, 0x20, 0x00, 0x00, 0x00, 0xc0, 0x00, 0x40, 0x00, 0x20,
   0x00, 0x00, 0x00, 0x3c, 0x00, 0x80, 0x01, 0x20, 0x00, 0x00, 0xc0, 0x03,
   0x00, 0x00, 0x06, 0x20, 0x00, 0x00, 0x3c, 0x00, 0x00, 0x00, 0x18, 0x20,
   0x00, 0x80, 0x03, 0x00, 0x00, 0x00, 0x60, 0x20, 0x00, 0x78, 0x00, 0x00,
   0x00, 0x00, 0x80, 0x21, 0x80, 0x07, 0x00, 0x00, 0x00, 0x00, 0x00, 0x26,
   0x78, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xb8, 0x07, 0x00, 0x00, 0x00,
   0x00, 0x00, 0x00, 0x60, 0x00, 0x00, 0x00, 0x00};


#define MAXFONTS 10
#define MAXDRAWABLES 10
#define MAXDUPLICATES 10
#define MAXCOLORMAPS 10

Display *display;
Window win;
GC gc;
int screen_num;
XFontStruct *font_info[MAXFONTS];
int currentfont;
unsigned long curcolor;
struct {Drawable d; int width,height;
	unsigned long backcolor;} drawables[MAXDRAWABLES];
XImage *duplicates[MAXDUPLICATES];
struct {Colormap cm; int valid;} cmap[MAXCOLORMAPS];
int currentcmap;

#define set_color_PIX(color)  if (color!=curcolor) {  \
                            XSetForeground(display,gc,(color)); \
			    curcolor=color; \
			  }


int create_colormap_PIX()  /* create a colormap using the current as prototype */
{
  int i,j;
  XVisualInfo visual_info;
  Visual *visual,newvisual;
  XColor colorcell;

         /* check to see if custom colormaps are supported */
  if (!XMatchVisualInfo(display,screen_num,DefaultDepth(display,screen_num),
		       PseudoColor,&visual_info))
    return(PIX_COLORMAP_UNSUPPORTED);  /* cannot support custom colormaps */
    
  visual = DefaultVisual(display,screen_num);

  if (visual->class != PseudoColor) {  /* window not created with proper 
					  visual for private colormaps */
    return(PIX_COLORMAP_UNSUPPORTED);
  }

  memcpy((char *)(&newvisual),(char *)visual,sizeof(Visual));
  newvisual.map_entries = 256;

  for (i=0; i<MAXCOLORMAPS; i++) {   /* can support colormaps, so set one up */
    if (!cmap[i].valid) {
      cmap[i].cm = XCreateColormap(display,RootWindow(display,screen_num),&newvisual,AllocAll);
      cmap[i].valid = 1;
      for (j=0; j<256; j++) {  /* copy all colors from current colormap */
	colorcell.pixel = j;   /* for the intial colors */
	XQueryColor(display,cmap[currentcmap].cm,&colorcell);
	XStoreColor(display,cmap[i].cm,&colorcell); 
      }
      return(i);
    }
  }
  return(PIX_TOO_MANY);
}


void select_colormap_PIX(int c)   /* choose a colormap for the window */
{
  if (cmap[c].valid) {
    XSetWindowColormap(display,win,cmap[c].cm);
    currentcmap = c;
  }
}


void set_colormapentry_PIX(int c, int i,   /* set up a color in a colormap */
		       unsigned short r, unsigned short g, unsigned short b)
{
  XColor colorcell;

  if (cmap[c].valid) {
    colorcell.pixel = i;
    colorcell.red   = (r<<8)+r;  /* need 16 bit values (<<8 does the bulk, */
    colorcell.green = (g<<8)+g;  /* and using the value in the lower byte */
    colorcell.blue  = (b<<8)+b;  /* spreads them out so 0->0 and 255->65535 */
                                 /* (else 255->65280)) */
    colorcell.flags = DoRed|DoGreen|DoBlue;
    XStoreColor(display,cmap[c].cm,&colorcell); 
  }  
}


void set_entirecolormap_PIX(int c,int start,int count,  /* set all colors */
			unsigned short *r, unsigned short *g, 
			unsigned short *b)
{
  XColor *colorcell;
  int i;
  
  if (cmap[c].valid) {
    colorcell = (XColor *)malloc(count*sizeof(XColor));
    for (i=0; i<count; i++) {
      colorcell[i].pixel = start+i;
      colorcell[i].red   = (r[i]<<8)+r[i];
      colorcell[i].green = (g[i]<<8)+g[i];
      colorcell[i].blue  = (b[i]<<8)+b[i];
      colorcell[i].flags = DoRed|DoGreen|DoBlue;
    }
    XStoreColors(display,cmap[c].cm,colorcell,count);
    free(colorcell);
  }  
}


void get_entirecolormap_PIX(int c,int start,int count,  /* read all colors */
			unsigned short *r, unsigned short *g, 
			unsigned short *b)
{
  XColor *colorcell;
  int i;
  short int upperbyte;

  if (cmap[c].valid) {
    colorcell = (XColor *)malloc(count*sizeof(XColor));
    for (i=0; i<count; i++) {
      colorcell[i].pixel = start+i;
      colorcell[i].flags = DoRed|DoGreen|DoBlue;
    }
    XQueryColors(display,cmap[c].cm,colorcell,count);
    for (i=0; i<count; i++) {
      upperbyte = colorcell[i].red>>8;   /* back from 16bit to 8bit */
      r[i] = (colorcell[i].red-upperbyte)>>8;
      upperbyte = colorcell[i].green>>8;
      g[i] = (colorcell[i].green-upperbyte)>>8;
      upperbyte = colorcell[i].blue>>8;
      b[i] = (colorcell[i].blue-upperbyte)>>8;
    }
    free(colorcell);
  }  
}



void delete_colormap_PIX(int c)     /* delete the colormap */
{
  if ((c>0) && (cmap[c].valid)) {  /* don't free original colormap */
    if (c==currentcmap) {  /* if freeing the current one then switch
			     back to the original before freeing it*/
      select_colormap_PIX(0);
    }
    XFreeColormap(display,cmap[c].cm);
  }
}



void flush_graphics_PIX()
{
  XFlush(display);
}


duplicatearea create_duplicate_area_PIX(graphicarea w, int x, int y, 
			   unsigned int width, unsigned int height)
{
  int i;
  for (i=0; i<MAXDUPLICATES; i++) {
    if (duplicates[i]==NULL) {
      duplicates[i] = XGetImage(display,drawables[w].d,x,y,width,height,
				   AllPlanes,XYPixmap);
      return(i);
    }
  }
  return(-1);
}


void delete_duplicate_area_PIX(duplicatearea w)
{
  if (duplicates[w] != NULL) {
    XDestroyImage(duplicates[w]);
    duplicates[w] = NULL;
  }
}


unsigned long graphicarea_width_PIX(graphicarea w)
{
  return(drawables[w].width);
}


unsigned long graphicarea_height_PIX(graphicarea w)
{
  return(drawables[w].height);
}


unsigned long get_pixel_singleshot_PIX(graphicarea w, int x, int y)
{
  unsigned long val;
  XImage *xi;

  xi = XGetImage(display,drawables[w].d,x,y,1,1,AllPlanes,XYPixmap);
  val = XGetPixel(xi,0,0);
  XDestroyImage(xi);
  return(val);
}


unsigned long get_pixel_PIX(duplicatearea w, int x, int y)
{
  unsigned long val;

  val = XGetPixel(duplicates[w],x,y);
  return(val);
}


void put_pixel_PIX(duplicatearea w, int x, int y, unsigned long color)
{
  if (duplicates[w] != NULL) {   /* be sure it was duplicated first! */
    XPutPixel(duplicates[w],x,y,color);
  }
}


void copy_duplicate_to_area_PIX(duplicatearea src, graphicarea dst, 
			    int sx, int sy, 
			    unsigned int width, unsigned int height, 
			    int dx, int dy)
{
  XPutImage(display,drawables[dst].d,gc,duplicates[src],
	    sx,sy,dx,dy,width,height);
}


void clear_entire_PIX(graphicarea w, unsigned long color)
{
  unsigned long tempcolor;

  if (w==0) {  /* if the real window */
    XSetWindowBackground(display,drawables[w].d,color);
    XSetBackground(display,gc,color);
    XClearWindow(display,drawables[w].d);
  }
  else {
    tempcolor = curcolor;  /* save current color */
    drawables[w].backcolor = color;    /* set new background color */
    set_color_PIX(drawables[w].backcolor);
    XFillRectangle(display,drawables[w].d,gc,0,0,
		   (unsigned int)(drawables[w].width),
		   (unsigned int)(drawables[w].height));
    set_color_PIX(tempcolor);  /* restore current color */
  }
}


void clear_portion_PIX(graphicarea w, int x, int y, 
		   unsigned int width, unsigned int height )
{
  unsigned long tempcolor;

  if (w==0) {  /* if the real window */
    XClearArea(display,drawables[w].d,x,y,width,height,False); 
           /*clears to WINDOW color, not GC background color*/
  }
  else {
    tempcolor = curcolor;  /* save current color */
    set_color_PIX(drawables[w].backcolor);
    XFillRectangle(display,drawables[w].d,gc,x,y,width,height);
    set_color_PIX(tempcolor);  /* restore current color */
  }
}


void draw_point_PIX(graphicarea w, int x, int y, unsigned long color )
{
  set_color_PIX(color);
  XDrawPoint(display,drawables[w].d,gc,x,y);
}


void draw_line_PIX(graphicarea w, int x1, int y1, int x2, int y2, 
	       unsigned long color )
{
  set_color_PIX(color);
  XDrawLine(display,drawables[w].d,gc,x1,y1,x2,y2);
}


void draw_arc_PIX(graphicarea w, int x, int y, 
	      unsigned int width, unsigned int height, int start, int length, 
	      unsigned long color )
{
  set_color_PIX(color);
  start*=64;  /* Xlib uses 1/64 of a degree increments */
  length*=64;
  XDrawArc(display,drawables[w].d,gc,x,y,width,height,start,length);
}




void fill_arc_PIX(graphicarea w, int x, int y, 
	      unsigned int width, unsigned int height, int start, int length, 
	      unsigned long color )
{
  set_color_PIX(color);
  start*=64;  /* Xlib uses in 1/64 of a degree increments */
  length*=64;
  XFillArc(display,drawables[w].d,gc,x,y,width,height,start,length);
}



void draw_polygon_PIX(graphicarea w, pix_point *points, int npoints, 
		  unsigned long color ) 
{
  set_color_PIX(color);
  XDrawLines(display,drawables[w].d,gc,(XPoint *)points,npoints,
	     CoordModeOrigin);
  XDrawLine(display,drawables[w].d,gc,(int)(points[0].x),(int)(points[0].y),
	    (int)(points[npoints-1].x),(int)(points[npoints-1].y));
}


void fill_convex_polygon_PIX(graphicarea w, pix_point *points, int npoints, 
			 unsigned long color ) 
{
  set_color_PIX(color);
  XFillPolygon(display,drawables[w].d,gc,(XPoint *)points,npoints,Convex,
	       CoordModeOrigin);
}


void fill_concave_polygon_PIX(graphicarea w, pix_point *points, int npoints, 
			  unsigned long color ) 
{
  set_color_PIX(color);
  XFillPolygon(display,drawables[w].d,gc,(XPoint *)points,npoints,Nonconvex,
	       CoordModeOrigin);
}



void draw_rect_PIX(graphicarea w, int x, int y, int width, int height, 
	       unsigned long color )
{
  set_color_PIX(color);
  XDrawRectangle(display,drawables[w].d,gc,x,y,
		 (unsigned int)(width-1),(unsigned int)(height-1));
}


void fill_rect_PIX(graphicarea w, int x, int y, int width, int height, 
	       unsigned long color )
{
  set_color_PIX(color);
  XFillRectangle(display,drawables[w].d,gc,x,y,
		 (unsigned int)width,(unsigned int)height);
}


void draw_rect_corners_PIX(graphicarea w, int x1, int y1, int x2, int y2, 
			unsigned long color )
{
  int i;

  set_color_PIX(color);
  if (x2<x1) {             /* be sure x1,y1 are minimum of the coords given */
    i=x1;  x1=x2;  x2=i; }
  if (y2<y1) {
    i=y1;  y1=y2;  y2=i; }
  XDrawRectangle(display,drawables[w].d,gc,x1,y1,
		 (unsigned int)(x2-x1),(unsigned int)(y2-y1));
}


void fill_rect_corners_PIX(graphicarea w, int x1, int y1, int x2, int y2, 
			unsigned long color )
{
  int i;

  set_color_PIX(color);
  if (x2<x1) {             /* be sure x1,y1 are minimum of the coords given */
    i=x1;  x1=x2;  x2=i; }
  if (y2<y1) {
    i=y1;  y1=y2;  y2=i; }
  XFillRectangle(display,drawables[w].d,gc,x1,y1,
		 (unsigned int)(x2-x1+1),(unsigned int)(y2-y1+1));
}


void draw_text_PIX(graphicarea w, int x, int y, char *text, 
		unsigned long color )
{
  int len;

  set_color_PIX(color);
  len = strlen(text);
  XDrawString(display,drawables[w].d,gc,x,y,text,len);
}


void draw_text_opaque_PIX(graphicarea w, int x, int y, char *text, 
		      unsigned long color)
{
  int len,width,height;

  len = strlen(text);
  set_color_PIX(color);
  XDrawImageString(display,drawables[w].d,gc,x,y,text,len);
}


void set_draw_function_PIX( int function )
{
  switch (function) {
  case COPY:   {XSetFunction(display,gc,GXcopy);    break;}
  case XOR:    {XSetFunction(display,gc,GXxor);     break;}
  case OR:     {XSetFunction(display,gc,GXor);      break;}
  case AND:    {XSetFunction(display,gc,GXand);     break;}
  case INVERT: {XSetFunction(display,gc,GXinvert);  break;}
  }
}



unsigned long get_named_color_PIX( char *colorname ) 
{
  XColor alloc_color,exact_color;

  if (XAllocNamedColor(display,cmap[0].cm,
		       colorname,&alloc_color,&exact_color))
    return((unsigned long)alloc_color.pixel);
  else {
    return(999);  /* error */
  }
}


unsigned long get_rgb_color_PIX(int red, int green, int blue) 
{
  XColor alloc_color;
  
  alloc_color.red = red;
  alloc_color.green = green;
  alloc_color.blue = blue;
  alloc_color.flags = DoRed|DoGreen|DoBlue;
  
  if (XAllocColor(display,cmap[0].cm,&alloc_color))
    return(alloc_color.pixel);
  else {
    return(999);
  }
}


void set_font_PIX( int desiredfont )
{
                     /* only if a valid font number */
  if (font_info[desiredfont]!=NULL) {
    currentfont = desiredfont;
    XSetFont(display,gc,font_info[currentfont]->fid);
  }
}


int load_font_PIX( char *font_name )
{
  int i;

  for (i=0; i<MAXFONTS; i++) { /* look for free slot */
    if (font_info[i]==NULL) {  
      if ((font_info[i] = XLoadQueryFont(display,font_name)) == NULL) {
	return(PIX_BAD_FONT);
      }
      return(i);
    }
  }
  return(PIX_TOO_MANY);
}



void delete_font_PIX( int desiredfont )
{
                     /* only if a valid font number */
  if (font_info[desiredfont]!=NULL) {
    XUnloadFont(display,font_info[desiredfont]->fid);
    font_info[desiredfont] = NULL;    /* free up slot for re-use */
  }
}



void makeGC_PIX( Window win, GC *gc )
{
  unsigned long valuemask = 0;
  XGCValues values;

  *gc = XCreateGC(display,win,valuemask,&values);

  /* set up a default context */
  set_font_PIX(currentfont);
  curcolor = BlackPixel(display,screen_num);
  XSetForeground(display,*gc,curcolor);
}



graphicarea create_area_PIX(unsigned int width, unsigned int height, 
			    unsigned long backcolor)
{
  int i;

  if ((width>0) && (height>0)) {
    for (i=0; i<MAXDRAWABLES; i++) { /* look for free slot */
      if (drawables[i].width==0) {
	drawables[i].d = XCreatePixmap(display,win,width,height,
				       DisplayPlanes(display,screen_num));
	drawables[i].width = width;
	drawables[i].height = height;
	drawables[i].backcolor = backcolor;
	clear_entire_PIX(i,backcolor);
	return(i);
      }
    }
  }
  return(-1);
}


void delete_area_PIX(graphicarea w)
{
  if (w!=0) {  /* not the actual window! */
    if (drawables[w].width != 0) {          /* only free it if it's defined */
      XFreePixmap(display,drawables[w].d);
      drawables[w].width = 0;
    }
  }
}


void copy_area_PIX(graphicarea src, graphicarea dst, int sx, int sy, 
		   unsigned int width, unsigned int height, int dx, int dy)
{
  XCopyArea(display,drawables[src].d,drawables[dst].d,gc,
	    sx,sy,width,height,dx,dy);
}


graphicarea initialize_graphics_PIX( int argc, char **argv, int x, int y, unsigned int width, unsigned int height, char *window_name, char *icon_name )
{
  unsigned int border_width = 4;
  Pixmap icon_pixmap;
  XSizeHints size_hints;
  XEvent report;
  char *display_name = NULL;
  int setup;
  XWMHints wm_hints;
  XClassHint class_hints;
  XTextProperty windowName,iconName;
  int i;


  if ((display=XOpenDisplay(display_name)) == NULL) {
    return(PIX_BAD_DISPLAY);
  }

  screen_num = DefaultScreen(display);

  win = XCreateSimpleWindow(display,RootWindow(display,screen_num),
			    x,y,width,height,border_width,
			    BlackPixel(display,screen_num),
			    WhitePixel(display,screen_num)); 


  icon_pixmap = XCreateBitmapFromData(display,win,icon_bitmap_bits,
				      icon_bitmap_width,icon_bitmap_height);

  size_hints.flags = PPosition | PSize | PMinSize;
  size_hints.min_width = width;
  size_hints.min_height = height;

  if (XStringListToTextProperty(&window_name,1,&windowName) == 0) {
    return(PIX_BAD_STRING);
  }
  if (XStringListToTextProperty(&icon_name,1,&iconName) == 0) {
    return(PIX_BAD_STRING);
  }
  wm_hints.initial_state = NormalState;
  wm_hints.input = True;
  wm_hints.icon_pixmap = icon_pixmap;
  wm_hints.flags = StateHint | IconPixmapHint | InputHint;
  class_hints.res_name = argv[0];
  class_hints.res_class = "BasicWin";
  XSetWMProperties(display,win,&windowName,&iconName,argv,argc,
		   &size_hints,&wm_hints,&class_hints);

  XSelectInput(display,win,ExposureMask|StructureNotifyMask);

  for (i=0; i<MAXFONTS; i++)   /* set all fonts as unused (do before */
    font_info[i] = NULL;       /* loading the default font) */

  if ((currentfont=load_font_PIX("9x15"))<0)
    return(currentfont);   /* return the error number */

  makeGC_PIX(win,&gc);
  XMapWindow(display,win);

  setup = 0;   /* wait for Xserver to process it and get it onscreen */
  while (!setup) {
    XNextEvent(display,&report);
    if (report.type == Expose) {
      setup = 1;
    }
  }

  drawables[0].d = win;
  drawables[0].width = width;
  drawables[0].height = height;
  drawables[0].backcolor = WhitePixel(display,screen_num);

  for (i=1; i<MAXDRAWABLES; i++)   /* set all other drawables as unused */
    drawables[i].width = 0;   

  for (i=0; i<MAXDUPLICATES; i++)  /* set all duplicates as unused */
    duplicates[i] = NULL;

  cmap[0].cm = DefaultColormap(display,screen_num); /* get default colormap */
  cmap[0].valid = 1;
  for (i=1; i<MAXCOLORMAPS; i++)   /* set all other colormaps as unused */
    cmap[i].valid = 0;
  currentcmap = 0;


  clear_entire_PIX(0,WhitePixel(display,screen_num)); 
  set_color_PIX(BlackPixel(display,screen_num));  

  return(0);  /* drawable number */
}



void close_graphics_PIX()
{
  int i;

  for (i=0; i<MAXFONTS; i++)       /* delete all fonts */
    delete_font_PIX(i);

  for (i=1; i<MAXDRAWABLES; i++)   /* delete drawables except 0! (the window)*/
    delete_area_PIX(i);

  for (i=0; i<MAXDUPLICATES; i++)  /* delete all duplicates */
    delete_duplicate_area_PIX(i);

  for (i=0; i<MAXCOLORMAPS; i++)   /* delete all colormaps */
    delete_colormap_PIX(i);

  XFreeGC(display,gc);
  XCloseDisplay(display);
}



print_postscript_PIX(graphicarea src, int x, int y, 
		 unsigned int width, unsigned int height, char *filename,
		 int dpi, double leftmargin, double topmargin)
{
  duplicatearea image;
  XColor colorcell[256];
  FILE *outfile;
  int i,j;
  char tempstr[5],*buf;
  int pixel;

  return(0);   /* does not work yet !!!!!!!!!!!!!!!!! */

  image = create_duplicate_area_PIX(src,x,y,width,height);
  buf = (char *)malloc(sizeof(char)*(width*6+1));

  outfile = fopen(filename,"w");
  fprintf(outfile,"%%!PS-Adobe-2.0\n"); /* let printer know it's PostScript*/
  fprintf(outfile,"%%Creator: pix X graphics library\n");

  /* Set up a font (just in case we need to print something in the future,
     it's nice to have this in the code and not have to dig through the
     manuals). */
  
  fprintf(outfile,"/Times-Roman findfont\n");
  fprintf(outfile,"15 scalefont\n");
  fprintf(outfile,"setfont\n");
  fprintf(outfile,"gsave\n");
  
  //fprintf(outfile,"/picstr string def\n",width*6);
  fprintf(outfile,"/picstr string def\n"); // too many arguments for format
  fprintf(outfile,"0 0 moveto\n");  /* just to be safe */
  fprintf(outfile,"%d %d translate\n",
	  (int)(leftmargin*dpi),
	  (int)((11.0-topmargin)*dpi)-height);
  fprintf(outfile,"%d %d scale\n",width,height);


  fprintf(outfile,"/colorimage where\n  {pop}\n  {}\n");


  fprintf(outfile,"%d %d 8\n",width,height);
  fprintf(outfile,"[%d 0 0 -%d 0 %d]\n",width,height,height);
  fprintf(outfile,"{currentfile picstr readhexstring pop}\n");
  fprintf(outfile,"false 3 colorimage\n");
  fflush(outfile);
  
  for (i=0; i<256; i++)     /* get RGB for all colors */
    colorcell[i].pixel = i;
  XQueryColors(display,cmap[currentcmap].cm,colorcell,256);

  for (j=0; j<height; j++) {
    strcpy(buf,"");
    for (i=0; i<width; i++) {

      /* get RGB values for the pixel */
      pixel = get_pixel_PIX(image,i,j);

      //sprintf(tempstr,"%02.2x%02.2x%02.2x",
      sprintf(tempstr,"%2.2x%2.2x%2.2x", // warning: '0' flag ignored
	      colorcell[pixel].red>>8,colorcell[pixel].green>>8,
	      colorcell[pixel].blue>>8);

      strcat(buf,tempstr);
    }
    fprintf(outfile,"%s\n",buf);
    fflush(outfile);
  }
  fprintf(outfile,"grestore\n");
  fprintf(outfile,"showpage\n");
  fclose(outfile);
  delete_duplicate_area_PIX(image);
}

/* Functions added by WMS */

graphicarea pw1, pw2;
int cm;
unsigned long myred, mygreen, myblue, myyellow, myblack, mywhite,
myviolet, mypurple;

struct my_color {
  int r;
  int g;
  int b;
};

struct my_color my_cm[256];
unsigned long mycm[256];

int CENTERX, CENTERY;

void init_center (w, h)
int w, h;
{
  CENTERX = w/2;
  CENTERY = h/2;
}

void init_graphics (w, h)
int w, h;
{
  int argc;
  char **argv;

  char* dummy_args[] = { "dummyname", "arg1", "arg2 with spaces", "arg3", NULL };

  int i, j;
  double temp;

  argv = dummy_args;
  argc = sizeof(dummy_args)/sizeof(dummy_args[0]) - 1;

  pw1 = initialize_graphics_PIX(argc, argv, 0, 0, w, h,
				"Linkage Demo", "LD");

  myred = get_named_color_PIX("red");
  mygreen = get_named_color_PIX("green");
  myblue = get_named_color_PIX("blue");
  myyellow = get_named_color_PIX("yellow");
  myblack = get_named_color_PIX("black");
  mywhite = get_named_color_PIX("white");
  mypurple = get_named_color_PIX("purple");
  myviolet = get_named_color_PIX("violet");

  //cm = create_colormap_PIX();
  //set_colormapentry_PIX(cm,0,0,0,0); /* Indigo */
  //set_colormapentry_PIX(cm,1,255,255,1); /* Yellow */
  //set_colormapentry_PIX(cm,2,255,88,1); /* Orange */
  //set_colormapentry_PIX(cm,3,255,1,128); /* Red */
  //set_colormapentry_PIX(cm,4,1,255,1); /* Green */
  //set_colormapentry_PIX(cm,5,1,1,255); /* Blue */
  //set_colormapentry_PIX(cm,6,255,255,255); /* White */
  //set_colormapentry_PIX(cm,7,128,1,178); /* Violet */
  /*  for (i = 8; i < 132; i++) {
      j = ((i-8)*247/132 + 8);*/

  for (i = 0; i < 256; i++) {
    temp = i;
    mycm[i] = get_rgb_color_PIX(256*temp, 256*temp, 256*temp);
  }
}

void flush_graphics ()
{
  flush_graphics_PIX();
}

void draw_axis(x1, y1, x2, y2)
int x1, y1, x2, y2;
{
  draw_line_PIX(pw1, x1, y1, x2, y2, myblue);
}

void draw_line(x1, y1, x2, y2, color)
double x1, y1, x2, y2;
unsigned long color;
{
  draw_line_PIX(pw1, CENTERX + (int)x1, CENTERY + (int)y1, 
		  CENTERX + (int)x2, CENTERY + (int)y2, color);
}

void erase_line(x1, y1, x2, y2)
double x1, y1, x2, y2;
{
  draw_line_PIX(pw1, CENTERX + (int)x1, CENTERY + (int)y1, 
		CENTERX + (int)x2, CENTERY + (int)y2, myblack);
}

void display_foot (x, y, n)
int x, y, n;
{
  unsigned long color;

  if (n == 1) color = myred;
  if (n == 2) color = mygreen;
  if (n == 3) color = myyellow;
  if (n == 4) color = myblue;
  if (n == 5) color = mywhite;
  if (n == 6) color = mypurple;
  draw_point_PIX(pw1, x, y, color);
}

void fill_trajectory(x1, y1, x2, y2, z)
double x1, y1, x2, y2, z;
{
  double x, y, t, tempz1, tempz2;
  double diffy, diff, inc;

  diff = fabs(x1 - x2);
  diffy = fabs(y1 - y2);
  if (diffy > diff) diff = diffy;
  inc = 0.5/diff;

  for (t = 0; t <= 1; t = t + inc) {
    //for (t = 0; t <= 1; t++) { // No fill
    x = (1.0 - t)*x1 + t*x2; 
    y = (1.0 - t)*y1 + t*y2;
    //printf("%f %f %f\n", x, y, z);
    tempz1 = (t*z/2.0) - 15;
    tempz2 = ((2+t*z)/2.0) - 15;
    if (tempz1 < 0) {
      tempz1 = 0;
      tempz2 = 2;
      //printf("%f %f %f\n", x/2, y/2, 0);
      //printf("%f %f %f\n", x/2, y/2, 2);
    }
    //printf("%f %f %f\n", x/2, y/2, (t*z/2.0));
    //printf("%f %f %f\n", x/2, y/2, ((2+t*z)/2.0));
    printf("%f %f %f\n", x/2, y/2, tempz1);
    printf("%f %f %f\n", x/2, y/2, tempz2);
  }
}

void fill_trajectory_base(x1, y1, x2, y2, z)
double x1, y1, x2, y2, z;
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
    //printf("%f %f %f\n", x, y, z);
    printf("%f %f %f\n", x/2, y/2, 0.0);
    printf("%f %f %f\n", x/2, y/2, 2.0);
    printf("%f %f %f\n", x/2, y/2, 4.0);
  }
}

void draw_camv(int rot, int paper)
{
  int i, j;

  j = rot;
  // Make 0 degree position of cam at top. 270 degrees
  for (i = 471; i <= 627+471; i++) {
    if (j >= 628) j = j - 628;
    else if (j < 0) j = j + 628;
    draw_point_PIX(pw1, CENTERX+(int)(camv[j]*cos(i/100.0))+paper,
		   CENTERY+(int)(camv[j]*sin(i/100.0)), mywhite);
    flush_graphics();
    //usleep(100);
    j++;
  }
}

void erase_camv(int rot, int paper)
{
  int i, j;

  j = rot;
  for (i = 471; i <= 627+471; i++) {
    if (j >= 628) j = j - 628;
    else if (j < 0) j = j + 628;
    draw_point_PIX(pw1, CENTERX+(int)(camv[j]*cos(i/100.0)) + paper,
		   CENTERY+(int)(camv[j]*sin(i/100.0)), myblack);
    j++;
  }
}

void draw_camh(int rot, int paper)
{
  int z;
  double i, j;
  double f, c, frac, temp, temp1;
  unsigned long color;
  
  j = (double)rot;
  // Make 0 degree position of cam at top.
  for (i = 471.0; i <= 627+471.0; i = i + .1) {

    if (j >= 628) j = j - 628;
    else if (j < 0) j = j + 628;

    // Interpolate color
    frac = j - floor(j);
    f = camv[(int)floor(j)];
    c = camv[(int)ceil(j)];
    temp = (1-frac)*f + frac*c;
    //printf("j = %f, f = %f, c = %f, z = %f\n", j, f, c, temp);

    color = mycm[(int)(50+round(10*(60-temp)))]; // From 40-60
    //printf("j = %f, index = %d\n", j, (int)(50+round(10*(60-temp))));

    // Interpolation of camh shape
    frac = j - floor(j);
    f = camh[(int)floor(j)];
    c = camh[(int)ceil(j)];
    temp1 = (1-frac)*f + frac*c;

    draw_line(0.0, 0.0,
    	      0.0+(int)(round(temp1*cos(i/100.0))+paper),
    	      0.0+(int)(round(temp1*sin(i/100.0))), color);

    if (j < 240) 
      fill_trajectory(6*cos(i/100.0), 6*sin(i/100.0), 
		      temp1*cos(i/100.0),
		      temp1*sin(i/100.0), temp);
    else { // A nice circular base
      fill_trajectory_base(6*cos(i/100.0), 6*sin(i/100.0),
		      25*cos(i/100.0), 25*sin(i/100.0), -10);
    }
    
    //printf("%f %f %f\n", temp1*cos(i/100.0), temp1*sin(i/100.0), temp);
    fflush(stdout);
    j = j + .1;
  }
  flush_graphics();

  // Make central disk
  /*
  for (i = 0.0; i <= 627.0; i = i + .1) {
    for (z = 0; z <= 8; z = z + 1) {
      fill_trajectory_base(0.0*cos(i/100.0), 0.0*sin(i/100.0),
			   10.0*cos(i/100.0), 10.0*sin(i/100.0), z+0.0);
      fflush(stdout);
    }
  }
  */
}

void draw_camh_good(int rot, int paper)
{
  double i, j;
  unsigned long color;
  
  j = (double)rot;
  // Make 0 degree position of cam at top.
  for (i = 471.0; i <= 627+471.0; i = i + 0.1) {
    color = mycm[50+(int)(10*(60-camv[(int)j]))]; // From 40-60
    printf("j = %f, index = %d\n", j, 50+(int)(10*(60-camv[(int)j])));
    if (j >= 628) j = j - 628;
    else if (j < 0) j = j + 628;
    draw_point_PIX(pw1, 400+(int)(camh[(int)j]*cos(i/100.0))+paper,
		   400+(int)(camh[(int)j]*sin(i/100.0)), mycm[50]);
    draw_line(0.0, 0.0,
	      0.0+(int)(.9*camh[(int)j]*cos(i/100.0))+paper,
	      0.0+(int)(.9*camh[(int)j]*sin(i/100.0)), mycm[50]);
    draw_line(0.0+(int)(.9*camh[(int)j]*cos(i/100.0))+paper,
	      0.0+(int)(.9*camh[(int)j]*sin(i/100.0)),
	      0.0+(int)(camh[(int)j]*cos(i/100.0))+paper,
	      0.0+(int)(camh[(int)j]*sin(i/100.0)), color);

    flush_graphics();
    //usleep(100);
    j = j + 0.1;
  }
}

void erase_camh(int rot, int paper)
{
  int i, j;

  j = rot;
  for (i = 471; i <= 627+471; i++) {
    if (j >= 628) j = j - 628;
    else if (j < 0) j = j + 628;
    draw_point_PIX(pw1, 150+(int)(camh[j]*cos(i/100.0)) + paper,
		   150+(int)(camh[j]*sin(i/100.0)), myblack);
    j++;
  }
}

void draw_camh_sideways(int rot, int paper)
{
  int i, j;

  j = rot;
  i = j + 314;

  if (j >= 628) j = j - 628;
  if (i >= 628) i = i - 628;

  draw_line(-75+camh[j]+paper, -75.0,
	    -75-camh[i]+paper, -75.0, -1);
  flush_graphics();
  //usleep(100);
}

void erase_camh_sideways(int rot, int paper)
{
  int i, j;

  j = rot;
  i = j + 314;

  if (j >= 628) j = j - 628;
  if (i >= 628) i = i - 628;

  erase_line(-75+camh[j]+paper, -75.0,
	    -75-camh[i]+paper, -75.0, -1);
  flush_graphics();
  //usleep(100);
}

void display_pivot (x, y)
double x, y;
{
  fill_arc_PIX(pw1, (int)(CENTERX + x - 4), (int)(CENTERY + y - 4), 
	       8, 8, 0, 360, mywhite);
}

void erase_pivot (x, y)
double x, y;
{
  fill_arc_PIX(pw1, (int)(CENTERX + x - 4), (int)(CENTERY + y - 4), 
	       8, 8, 0, 360, myblack);
}

void display_target (x, y)
double x, y;
{
  draw_point_PIX(pw1, CENTERX + (int)x, CENTERY + (int)y, myred);
}

void erase_point (x, y)
double x, y;
{
  fill_arc_PIX(pw1, (int)x-4, (int)y-4, 8, 8, 0, 360, myblack);
}

void erase_window ()
{
  clear_entire_PIX(pw1, 0);
}

void display_info (fit, r, s, st, g, a, l, ground, m)
double fit, r, s, st, g, a, l, ground, m;
{
  char str[400];
 
  sprintf(str,"Fitness = %2.2f, Rise/Run = %f, Flat = %f, Stride = %f", fit, r, s, st);
  draw_text_PIX(pw1, 20, 20, str, mywhite);
  sprintf(str,"g = %2.2f, a = %2.2f", g, a);
  draw_text_PIX(pw1, 20, 40, str, mywhite);
  sprintf(str,"l = %2.2f, ground_ang = %2.2f", l, ground);
  draw_text_PIX(pw1, 20, 60, str, mywhite);
  sprintf(str,"min linkage ratio = %2.4f", m);
  draw_text_PIX(pw1, 20, 80, str, mywhite);

}


