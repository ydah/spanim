#include "sp2d.h"

#include <stdio.h>
#include <stdlib.h>

static int sp2d_frame = 0;
static double sp2d_t = 0.0;
static double sp2d_dt = 1.0 / 60.0;
static int sp2d_max_frames = 3;

static int sp2d_read_max_frames(void) {
    const char *value = getenv("SP2D_HEADLESS_FRAMES");
    char *end = NULL;
    long parsed = 0;

    if (value == NULL || value[0] == '\0') {
        return 3;
    }

    parsed = strtol(value, &end, 10);
    if (end == value || parsed < 0 || parsed > 1000000L) {
        return 3;
    }
    return (int)parsed;
}

void sp2d_init(int width, int height, const char *title, int fps) {
    sp2d_frame = 0;
    sp2d_t = 0.0;
    sp2d_max_frames = sp2d_read_max_frames();
    if (fps <= 0) {
        fps = 60;
    }
    sp2d_dt = 1.0 / (double)fps;
    printf("init %d %d %s %d\n", width, height, title == NULL ? "" : title, fps);
}

int sp2d_should_close(void) {
    return sp2d_frame >= sp2d_max_frames ? 1 : 0;
}

void sp2d_close(void) {
    printf("close\n");
}

double sp2d_time(void) {
    return sp2d_t;
}

double sp2d_frame_time(void) {
    return sp2d_dt;
}

void sp2d_begin_frame(void) {
    printf("begin %d\n", sp2d_frame);
}

void sp2d_end_frame(void) {
    printf("end %d\n", sp2d_frame);
    sp2d_frame += 1;
    sp2d_t += sp2d_dt;
}

void sp2d_clear(int r, int g, int b, int a) {
    printf("clear %d %d %d %d\n", r, g, b, a);
}

void sp2d_draw_circle(double x, double y, double radius,
                      int r, int g, int b, int a) {
    printf("circle %.2f %.2f %.2f %d %d %d %d\n", x, y, radius, r, g, b, a);
}

void sp2d_draw_rect(double x, double y, double w, double h,
                    int r, int g, int b, int a) {
    printf("rect %.2f %.2f %.2f %.2f %d %d %d %d\n", x, y, w, h, r, g, b, a);
}

void sp2d_draw_rect_lines(double x, double y, double w, double h, double thickness,
                          int r, int g, int b, int a) {
    printf("rect_lines %.2f %.2f %.2f %.2f %.2f %d %d %d %d\n",
           x, y, w, h, thickness, r, g, b, a);
}

void sp2d_draw_line(double x1, double y1, double x2, double y2, double thickness,
                    int r, int g, int b, int a) {
    printf("line %.2f %.2f %.2f %.2f %.2f %d %d %d %d\n",
           x1, y1, x2, y2, thickness, r, g, b, a);
}

void sp2d_draw_text(const char *text, double x, double y, int size,
                    int r, int g, int b, int a) {
    printf("text %s %.2f %.2f %d %d %d %d %d\n",
           text == NULL ? "" : text, x, y, size, r, g, b, a);
}

int sp2d_key_down(int key) {
    (void)key;
    return 0;
}

double sp2d_mouse_x(void) {
    return 0.0;
}

double sp2d_mouse_y(void) {
    return 0.0;
}
