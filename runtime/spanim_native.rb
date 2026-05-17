module SpanimNative
  ffi_func :sp2d_init, [:int, :int, :str, :int], :void
  ffi_func :sp2d_should_close, [], :bool
  ffi_func :sp2d_close, [], :void

  ffi_func :sp2d_time, [], :double
  ffi_func :sp2d_frame_time, [], :double

  ffi_func :sp2d_begin_frame, [], :void
  ffi_func :sp2d_end_frame, [], :void
  ffi_func :sp2d_clear, [:int, :int, :int, :int], :void

  ffi_func :sp2d_draw_circle, [:double, :double, :double, :int, :int, :int, :int], :void
  ffi_func :sp2d_draw_rect, [:double, :double, :double, :double, :int, :int, :int, :int], :void
  ffi_func :sp2d_draw_rect_lines, [:double, :double, :double, :double, :double, :int, :int, :int, :int], :void
  ffi_func :sp2d_draw_line, [:double, :double, :double, :double, :double, :int, :int, :int, :int], :void
  ffi_func :sp2d_draw_text, [:str, :double, :double, :int, :int, :int, :int, :int], :void

  ffi_func :sp2d_key_down, [:int], :bool
  ffi_func :sp2d_mouse_x, [], :double
  ffi_func :sp2d_mouse_y, [], :double
end
