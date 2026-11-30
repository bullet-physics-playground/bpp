/* pix.h   -   header for pix.c X grphics library 
 *
 * begun:   1/28/97   William Adams
 * revised: 2/20/97   william Adams
 */

typedef struct {short int x,y;} pix_point; /* matches Xlib's "XPoint" type but
					   is aliased here so that the user
					   doesn't have to deal with Xlib 
					   (also good for modularity if 
					   switch to non-Xlib implementation */

typedef int graphicarea;
typedef int duplicatearea;

enum {COPY,XOR,OR,AND,INVERT};   /* methods of writing pixels */

#define PIX_BAD_DISPLAY -1
#define PIX_TOO_MANY -2
#define PIX_BAD_STRING -3
#define PIX_BAD_FONT -4
#define PIX_BAD_DUPLICATE -5
#define PIX_COLORMAP_UNSUPPORTED -6




int create_colormap_PIX(void);
void select_colormap_PIX(int);
void set_colormapentry_PIX(int,int,unsigned short,unsigned short,unsigned short);
void set_entirecolormap_PIX(int,int,int, 
			unsigned short *, unsigned short *, unsigned short *);
void get_entirecolormap_PIX(int,int,int, 
			unsigned short *, unsigned short *, unsigned short *);
void delete_colormap_PIX(int);     

void flush_graphics_PIX(void);    /* externally visible functions */
duplicatearea create_duplicate_area_PIX(graphicarea, int, int,
				  unsigned int, unsigned int);
void delete_duplicate_area_PIX(duplicatearea);
unsigned long graphicarea_width_PIX(graphicarea);
unsigned long graphicarea_height_PIX(graphicarea);
unsigned long get_pixel_singleshot_PIX(graphicarea, int, int);
unsigned long get_pixel_PIX(duplicatearea, int, int);
void put_pixel_PIX(duplicatearea, int, int, unsigned long);
void copy_duplicate_to_area_PIX(duplicatearea, graphicarea, int, int,
			    unsigned int, unsigned int, int, int);
void clear_entire_PIX(graphicarea, unsigned long);
void clear_portion_PIX(graphicarea, int,int,unsigned int,unsigned int);
void draw_point_PIX(graphicarea, int,int,unsigned long);
void draw_line_PIX(graphicarea, int,int,int,int,unsigned long);
void draw_arc_PIX(graphicarea, int,int,unsigned int,unsigned int,int,int,unsigned long);
void fill_arc_PIX(graphicarea, int,int,unsigned int,unsigned int,int,int,unsigned long);
void draw_polygon_PIX(graphicarea, pix_point *,int,unsigned long);
void fill_convex_polygon_PIX(graphicarea, pix_point *,int,unsigned long);
void fill_concave_polygon_PIX(graphicarea, pix_point *,int,unsigned long);
void draw_rect_PIX(graphicarea, int,int,int,int,unsigned long);
void fill_rect_PIX(graphicarea, int,int,int,int,unsigned long);
void draw_rect_corners_PIX(graphicarea, int,int,int,int,unsigned long);
void fill_rect_corners_PIX(graphicarea, int,int,int,int,unsigned long);
void draw_text_PIX(graphicarea, int,int,char *,unsigned long);
void draw_text_opaque_PIX(graphicarea, int,int,char *,unsigned long);
void set_draw_function_PIX(int);
unsigned long get_named_color_PIX(char *);
void set_font_PIX(int);
int load_font_PIX(char *);
void delete_font_PIX(int);
graphicarea create_area_PIX(unsigned int,unsigned int,unsigned long);
void delete_area_PIX(graphicarea);
void copy_area_PIX(graphicarea, graphicarea, int, int,
	       unsigned int, unsigned int, int, int);
graphicarea initialize_graphics_PIX(int,char **,int,int,unsigned int,
				    unsigned int,char *,char *);
void close_graphics_PIX(void);
