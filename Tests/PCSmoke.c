// Headless C boundary for testing Swift frame generation on machines without DirectX.
// Does not emulate a GPU. Run with a temporary LOCALAPPDATA directory.
#include "Native.h"
#include <assert.h>
#include <stdio.h>
#include <math.h>
#include <string.h>
#include <stdlib.h>
static KDisplay display = {1920, 1080, 1920, 1080, 0, 0, 1, 1, 1};
static int frame, polled, worldCount, velocity, textCount, stackDepth, labels, switches;
int kOpen(const char *dir, int preset, int rt) {
    assert(dir && strstr(dir, "Kitsu"));
    if (getenv("TEST_NO_RTX"))
        display.canDLSS = display.canRT = 0;
    return 1;
}
void kClose(void) {
    assert(frame == 13 && labels > 0 && worldCount > 0 && textCount > 200);
    if (display.canDLSS)
        assert(velocity > 0 && switches == 2 && display.dlss == 1 && display.rt == 1);
    else
        assert(!switches && !display.rt && !display.dlss && !velocity);
    printf("PC host test passed. %d frames, %d world vertices, %d HUD labels, %d frames with history\n",
           frame, worldCount, textCount, velocity);
}
const char *kAdapter(void) { return "Test"; }
const char *kError(void) { return ""; }
KDisplay kDisplay(void) { return display; }
int kNext(KEvent *e) {
    if (polled++)
        return 0;
    static const int input[] = {-1, 1000, 18, 19, 1000, 18, -1, 13, -1, 46, 46, -1, -1};
    if (frame == 13) {
        *e = (KEvent){9};
        return 1;
    }
    *e = (KEvent){1, input[frame]};
    return e->key >= 0;
}
void kMouse(int a) {}
void kSettings(int a, int b) {
    assert(display.canDLSS && display.canRT);
    switches++;
    display.dlss = a;
    display.rt = b;
    display.rw = 1280;
    display.rh = 720;
}
void kAudio(int a, float b) {}
int kWorld(const void *v, int n) {
    assert(v && n > 1000 && n % 3 == 0);
    worldCount = n;
    const float *p = v;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < 4; j++)
            assert(isfinite(p[8 * i + j]));
    return 1;
}
int kRender(const void *s, const void *v, const void *old, int n, int cut) {
    if (!s) {
        assert(!n && cut && !v);
        return 1;
    }
    assert(n > 0 && n % 3 == 0 && v);
    for (int i = 0; i < 92; i++)
        assert(isfinite(((const float *)s)[i]));
    if (cut)
        assert(!old);
    if (old) {
        velocity++;
        for (int i = 0; i < n * 4; i++)
            assert(isfinite(((const float *)old)[i]));
    }
    return 1;
}
int kValidate(int quality, int rt) { return 0; }
int kPresent(int fps) {
    assert(stackDepth == 0 && fps > 0);
    frame++;
    polled = 0;
    return 1;
}
void hudSave(void) { stackDepth++; }
void hudRestore(void) {
    assert(stackDepth > 0);
    stackDepth--;
}
void hudTransform(double a, double b, double c, double d, double e) {}
void hudClip(double a, double b, double c, double d, double e) { assert(stackDepth); }
void hudBitmap(int a, double b, double c, double d, double e) { assert(a >= 0 && a <= 3); }
double hudText(const char *text, double a, double b, double c, int d, int e, double f, double g, double h,
               int i) {
    textCount++;
    if (strstr(text, "DLSS Super Resolution"))
        labels++;
    return c * strlen(text) * .5;
}
void hudRect(double a, double b, double c, double d, double e, int f, double g, double h) {}
void hudCircle(double a, double b, double c, int d, double e, double f, double g) {}
void hudPath(const double *a, int b, int c, double d, double e) {}
void hudGlow(double a, double b, double c, int d, double e) {}
void hudGradient(double a, double b, double c, double d, const int *e, const double *f, int g) {}
