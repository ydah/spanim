#ifndef SP2D_H
#define SP2D_H

#ifdef __cplusplus
extern "C" {
#endif

void sp2d_init(int width, int height, const char *title, int fps);
int sp2d_should_close(void);
void sp2d_close(void);

double sp2d_time(void);
double sp2d_frame_time(void);

void sp2d_begin_frame(void);
void sp2d_end_frame(void);
void sp2d_clear(int r, int g, int b, int a);

void sp2d_draw_circle(double x, double y, double radius,
                      int r, int g, int b, int a);
void sp2d_draw_rect(double x, double y, double w, double h,
                    int r, int g, int b, int a);
void sp2d_draw_rect_lines(double x, double y, double w, double h, double thickness,
                          int r, int g, int b, int a);
void sp2d_draw_line(double x1, double y1, double x2, double y2, double thickness,
                    int r, int g, int b, int a);
void sp2d_draw_text(const char *text, double x, double y, int size,
                    int r, int g, int b, int a);

int  sp2d_load_texture(const char *path);
void sp2d_unload_texture(int id);
void sp2d_draw_texture(int id, double x, double y, double scale, double rotation,
                       int r, int g, int b, int a);

int  sp2d_load_sound(const char *path);
void sp2d_unload_sound(int id);
void sp2d_play_sound(int id);
void sp2d_stop_sound(int id);

int sp2d_render_enabled(void);
void sp2d_capture_frame(void);

double sp2d_sin(double x);
double sp2d_cos(double x);

int sp2d_key_down(int key);
double sp2d_mouse_x(void);
double sp2d_mouse_y(void);

#ifdef __cplusplus
}
#endif

#endif
