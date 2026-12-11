#pragma once
#ifdef __cplusplus
extern "C" {
#endif
void gpu_init(int w,int h);
void gpu_present(void);
void gpu_capture(void *pixels,int pitch);
void *gpu_upload(int w,int h,const void *pixels,int pitch);
void gpu_free(void *texture);
void gpu_copy(void *texture,int sx,int sy,int sw,int sh,int x,int y,int w,int h,int alpha);
void gpu_rect(int x,int y,int w,int h,int r,int g,int b,int a);
void gpu_line(int x,int y,int x2,int y2,int r,int g,int b,int a);
void gpu_clear(int r,int g,int b);
#ifdef __cplusplus
}
#endif
