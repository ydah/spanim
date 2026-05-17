#include "sp2d.h"

int main(void) {
    sp2d_init(320, 240, "fixture", 30);
    while (!sp2d_should_close()) {
        sp2d_begin_frame();
        sp2d_clear(1, 2, 3, 255);
        sp2d_draw_circle(10.0, 20.0, 5.0, 4, 5, 6, 255);
        sp2d_draw_rect(1.0, 2.0, 3.0, 4.0, 7, 8, 9, 255);
        sp2d_draw_rect_lines(2.0, 3.0, 4.0, 5.0, 1.5, 10, 11, 12, 255);
        sp2d_draw_line(0.0, 1.0, 2.0, 3.0, 2.5, 13, 14, 15, 255);
        sp2d_draw_text("hello", 4.0, 5.0, 16, 17, 18, 19, 255);
        sp2d_end_frame();
    }
    sp2d_close();
    return 0;
}
