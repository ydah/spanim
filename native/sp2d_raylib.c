#include "sp2d.h"
#include "raylib.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#define SP2D_MAX_TEXTURES 256
#define SP2D_MAX_SOUNDS 256

static Texture2D sp2d_textures[SP2D_MAX_TEXTURES];
static int sp2d_texture_active[SP2D_MAX_TEXTURES];
static Sound sp2d_sounds[SP2D_MAX_SOUNDS];
static int sp2d_sound_active[SP2D_MAX_SOUNDS];
static int sp2d_frame = 0;
static int sp2d_max_frames = -1;
static int sp2d_audio_ready = 0;

static Color sp2d_color(int r, int g, int b, int a) {
    Color color;
    color.r = (unsigned char)r;
    color.g = (unsigned char)g;
    color.b = (unsigned char)b;
    color.a = (unsigned char)a;
    return color;
}

static int sp2d_read_max_frames(void) {
    const char *value = getenv("SP2D_HEADLESS_FRAMES");
    char *end = NULL;
    long parsed = 0;

    if (value == NULL || value[0] == '\0') {
        return -1;
    }
    parsed = strtol(value, &end, 10);
    if (end == value || parsed < 0 || parsed > 1000000L) {
        return -1;
    }
    return (int)parsed;
}

static int sp2d_find_texture_slot(void) {
    int i;
    for (i = 1; i < SP2D_MAX_TEXTURES; i += 1) {
        if (!sp2d_texture_active[i]) {
            return i;
        }
    }
    return 0;
}

static int sp2d_find_sound_slot(void) {
    int i;
    for (i = 1; i < SP2D_MAX_SOUNDS; i += 1) {
        if (!sp2d_sound_active[i]) {
            return i;
        }
    }
    return 0;
}

void sp2d_init(int width, int height, const char *title, int fps) {
    sp2d_frame = 0;
    sp2d_max_frames = sp2d_read_max_frames();
    InitWindow(width, height, title);
    SetTargetFPS(fps);
}

int sp2d_should_close(void) {
    if (sp2d_max_frames >= 0 && sp2d_frame >= sp2d_max_frames) {
        return 1;
    }
    return WindowShouldClose() ? 1 : 0;
}

void sp2d_close(void) {
    int i;
    for (i = 1; i < SP2D_MAX_TEXTURES; i += 1) {
        if (sp2d_texture_active[i]) {
            UnloadTexture(sp2d_textures[i]);
            sp2d_texture_active[i] = 0;
        }
    }
    for (i = 1; i < SP2D_MAX_SOUNDS; i += 1) {
        if (sp2d_sound_active[i]) {
            UnloadSound(sp2d_sounds[i]);
            sp2d_sound_active[i] = 0;
        }
    }
    if (sp2d_audio_ready) {
        CloseAudioDevice();
        sp2d_audio_ready = 0;
    }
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
    sp2d_frame += 1;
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

int sp2d_load_texture(const char *path) {
    int id = sp2d_find_texture_slot();
    if (id == 0) {
        return 0;
    }
    sp2d_textures[id] = LoadTexture(path);
    sp2d_texture_active[id] = 1;
    return id;
}

void sp2d_unload_texture(int id) {
    if (id <= 0 || id >= SP2D_MAX_TEXTURES || !sp2d_texture_active[id]) {
        return;
    }
    UnloadTexture(sp2d_textures[id]);
    sp2d_texture_active[id] = 0;
}

void sp2d_draw_texture(int id, double x, double y, double scale, double rotation,
                       int r, int g, int b, int a) {
    Vector2 position = { (float)x, (float)y };
    if (id <= 0 || id >= SP2D_MAX_TEXTURES || !sp2d_texture_active[id]) {
        return;
    }
    DrawTextureEx(sp2d_textures[id], position, (float)rotation, (float)scale, sp2d_color(r, g, b, a));
}

int sp2d_load_sound(const char *path) {
    int id = sp2d_find_sound_slot();
    if (!sp2d_audio_ready) {
        InitAudioDevice();
        sp2d_audio_ready = IsAudioDeviceReady() ? 1 : 0;
    }
    if (!sp2d_audio_ready || id == 0) {
        return 0;
    }
    sp2d_sounds[id] = LoadSound(path);
    sp2d_sound_active[id] = 1;
    return id;
}

void sp2d_unload_sound(int id) {
    if (id <= 0 || id >= SP2D_MAX_SOUNDS || !sp2d_sound_active[id]) {
        return;
    }
    UnloadSound(sp2d_sounds[id]);
    sp2d_sound_active[id] = 0;
}

void sp2d_play_sound(int id) {
    if (id <= 0 || id >= SP2D_MAX_SOUNDS || !sp2d_sound_active[id]) {
        return;
    }
    PlaySound(sp2d_sounds[id]);
}

void sp2d_stop_sound(int id) {
    if (id <= 0 || id >= SP2D_MAX_SOUNDS || !sp2d_sound_active[id]) {
        return;
    }
    StopSound(sp2d_sounds[id]);
}

int sp2d_render_enabled(void) {
    const char *dir = getenv("SP2D_RENDER_DIR");
    return dir != NULL && dir[0] != '\0';
}

void sp2d_capture_frame(void) {
    const char *dir = getenv("SP2D_RENDER_DIR");
    const char *ext = getenv("SP2D_RENDER_EXT");
    char path[4096];

    if (dir == NULL || dir[0] == '\0') {
        return;
    }
    if (ext == NULL || ext[0] == '\0') {
        ext = "png";
    }
    snprintf(path, sizeof(path), "%s/%06d.%s", dir, sp2d_frame, ext);
    TakeScreenshot(path);
}

double sp2d_sin(double x) {
    return sin(x);
}

double sp2d_cos(double x) {
    return cos(x);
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
