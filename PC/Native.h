#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
// Single-threaded PC host. All pointers passed by Swift are borrowed only for the call.
typedef struct {
    int32_t kind, key, x, y;
} KEvent;
typedef struct {
    int32_t width, height, rw, rh, dlss, rt, canDLSS, canRT, active;
} KDisplay;
int32_t kOpen(const char *folder, int32_t quality, int32_t rt);
const char *kAdapter(void);
const char *kError(void);
KDisplay kDisplay(void);
int32_t kNext(KEvent *event);
void kMouse(int32_t locked);
void kSettings(int32_t quality, int32_t rt);
void kAudio(int32_t sound, float volume);
int32_t kWorld(const void *vertices, int32_t count);
int32_t kRender(const void *scene, const void *vertices, const void *previous, int32_t count,
                int32_t cut);
int32_t kPresent(int32_t fps);
int32_t kValidate(int32_t expectedQuality, int32_t expectedRT);
void kClose(void);

void hudSave(void);
void hudRestore(void);
void hudTransform(double x, double y, double sx, double sy, double angle);
void hudClip(double x, double y, double w, double h, double r);
void hudBitmap(int32_t index, double x, double y, double w, double h);
double hudText(const char *text, double x, double y, double size, int32_t font, int32_t color,
               double align, double alpha, double kern, int32_t measure);
void hudRect(double x, double y, double w, double h, double r, int32_t color, double alpha,
             double border);
void hudCircle(double x, double y, double r, int32_t color, double alpha, double border, double part);
void hudPath(const double *xy, int32_t points, int32_t color, double alpha, double stroke);
void hudGlow(double x, double y, double r, int32_t color, double alpha);
void hudGradient(double x, double y, double w, double h, const int32_t *colors, const double *alpha,
                 int32_t n);
#ifdef __cplusplus
}
#endif
