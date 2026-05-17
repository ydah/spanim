#include "sp2d.h"
#include "raylib.h"

static Color sp2d_color(int r, int g, int b, int a) {
    Color color;
    color.r = (unsigned char)r;
    color.g = (unsigned char)g;
    color.b = (unsigned char)b;
    color.a = (unsigned char)a;
    return color;
}

void sp2d_init(int width, int height, const char *title, int fps) {
    InitWindow(width, height, title);
    SetTargetFPS(fps);
}

int sp2d_should_close(void) {
    return WindowShouldClose() ? 1 : 0;
}

void sp2d_close(void) {
    CloseWindow();
}

double sp2d_time(void) {
    return GetTime();
}

double sp2d_frame_time(void) {
    return GetFrameTime();
}

void sp2d_begin_frame(void) {
    BeginDrawing();
}

void sp2d_end_frame(void) {
    EndDrawing();
}

void sp2d_clear(int r, int g, int b, int a) {
    ClearBackground(sp2d_color(r, g, b, a));
}

void sp2d_draw_circle(double x, double y, double radius,
                      int r, int g, int b, int a) {
    DrawCircle((int)x, (int)y, (float)radius, sp2d_color(r, g, b, a));
}

void sp2d_draw_rect(double x, double y, double w, double h,
                    int r, int g, int b, int a) {
    DrawRectangle((int)x, (int)y, (int)w, (int)h, sp2d_color(r, g, b, a));
}

void sp2d_draw_rect_lines(double x, double y, double w, double h, double thickness,
                          int r, int g, int b, int a) {
    Rectangle rec = { (float)x, (float)y, (float)w, (float)h };
    DrawRectangleLinesEx(rec, (float)thickness, sp2d_color(r, g, b, a));
}

void sp2d_draw_line(double x1, double y1, double x2, double y2, double thickness,
                    int r, int g, int b, int a) {
    Vector2 start = { (float)x1, (float)y1 };
    Vector2 end = { (float)x2, (float)y2 };
    DrawLineEx(start, end, (float)thickness, sp2d_color(r, g, b, a));
}

void sp2d_draw_text(const char *text, double x, double y, int size,
                    int r, int g, int b, int a) {
    DrawText(text, (int)x, (int)y, size, sp2d_color(r, g, b, a));
}

int sp2d_key_down(int key) {
    return IsKeyDown(key) ? 1 : 0;
}

double sp2d_mouse_x(void) {
    return (double)GetMouseX();
}

double sp2d_mouse_y(void) {
    return (double)GetMouseY();
}
