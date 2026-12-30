#include "Native.h"
#include "Shaders.h"
#include <GLES3/gl3.h>
#include <algorithm>
#include <android/bitmap.h>
#include <android/log.h>
#include <cmath>
#include <cstring>
#include <jni.h>
#include <vector>

extern "C" {
int gameStart(const char *, const char *);
void gameInsets(float, float);
void gamePaint();
void gameSuspend();
void gameBack();
void gameTouch(int, int, float, float);
void gameResize(int, int);
int gameFrame(double);
}

namespace {
struct Vertex {
  float p[4];
  uint16_t color[4], normal[4];
};
static_assert(sizeof(Vertex) == 32);
struct Cell {
  float lo[3] = {1e6f, 1e6f, 1e6f}, hi[3] = {-1e6f, -1e6f, -1e6f};
  int start = 0, count = 0;
  bool detail = false;
  bool inRange(const float *eye) const {
    if (!detail)
      return true;
    float dx = eye[0] - std::clamp(eye[0], lo[0], hi[0]);
    float dz = eye[2] - std::clamp(eye[2], lo[2], hi[2]);
    return dx * dx + dz * dz <= 190.f * 190.f;
  }
  // The Swift matrix is column major, with Metal depth in [0,w].
  bool visible(const float *m) const {
    for (int axis = 0; axis < 3; axis++)
      for (int sign : {1, -1}) {
        int w = (axis == 2 && sign == 1) ? 0 : 1;
        float d = m[15] * w + m[12 + axis] * sign;
        for (int k = 0; k < 3; k++) {
          float f = m[4 * k + 3] * w + m[4 * k + axis] * sign;
          d += f * (f > 0 ? hi[k] + .35f : lo[k] - .35f);
        }
        if (d < 0)
          return false;
      }
    return true;
  }
};
std::vector<Cell> chunks;
GLuint scene, actorScene, sky, ui, terrain, elements, actors, block, overlay;
int width, height;
double lastPaint;
bool repaint = true;
const char *triangle = R"(#version 300 es
out vec2 pos;
void main(){
 pos=vec2(gl_VertexID==1 ? 3. : -1.,gl_VertexID==2 ? 3. : -1.);
 gl_Position=vec4(pos,1.,1.);
})";
const char *hud = R"(#version 300 es
precision highp float;
uniform sampler2D sheet;
in vec2 pos;
out vec4 result;
void main(){ result=texture(sheet,vec2(pos.x,-pos.y)*.5+.5); }
)";

GLuint shader(GLenum stage, const char *src) {
  GLuint s = glCreateShader(stage);
  glShaderSource(s, 1, &src, nullptr);
  glCompileShader(s);
  GLint ok = 0;
  glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
  if (!ok) {
    char log[2048] = {};
    glGetShaderInfoLog(s, sizeof(log), nullptr, log);
    __android_log_print(ANDROID_LOG_ERROR, "Kitsu", "%s", log);
    return 0;
  }
  return s;
}
GLuint program(const char *vert, const char *frag) {
  auto v = shader(GL_VERTEX_SHADER, vert), f = shader(GL_FRAGMENT_SHADER, frag);
  if (!v || !f)
    return 0;
  GLuint p = glCreateProgram();
  glAttachShader(p, v);
  glAttachShader(p, f);
  glLinkProgram(p);
  glDeleteShader(v);
  glDeleteShader(f);
  GLint ok = 0;
  glGetProgramiv(p, GL_LINK_STATUS, &ok);
  if (!ok) {
    char log[2048] = {};
    glGetProgramInfoLog(p, sizeof(log), nullptr, log);
    __android_log_print(ANDROID_LOG_ERROR, "Kitsu", "%s", log);
    return 0;
  }
  auto idx = glGetUniformBlockIndex(p, "Scene");
  if (idx != GL_INVALID_INDEX)
    glUniformBlockBinding(p, idx, 0);
  return p;
}
void buffer(GLuint id) {
  glBindBuffer(GL_ARRAY_BUFFER, id);
  for (int i = 0; i < 3; i++) {
    glEnableVertexAttribArray(i);
    glVertexAttribPointer(i, 4, i == 0 ? GL_FLOAT : GL_HALF_FLOAT, GL_FALSE,
                          sizeof(Vertex),
                          reinterpret_cast<void *>(i == 0   ? 0
                                                   : i == 1 ? 16
                                                            : 24));
  }
}
JNIEnv *env;
jobject host;
struct Methods {
  jmethodID stack, transform, clip, map, text, box, disc, lines, glow, gradient,
      audio, clearHUD;
} call;
void bind(JNIEnv *e, jobject obj) {
  env = e;
  host = obj;
}
void fail(const char *s) {
  env->ThrowNew(env->FindClass("java/lang/IllegalStateException"), s);
}
} // namespace

extern "C" int32_t kWorld(const void *data, int32_t count) {
  chunks.clear();
  glBindBuffer(GL_ARRAY_BUFFER, terrain);
  glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, elements);
  if (!count) {
    glBufferData(GL_ARRAY_BUFFER, 0, nullptr, GL_STATIC_DRAW);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, 0, nullptr, GL_STATIC_DRAW);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
    return 1;
  }
  auto points = static_cast<const Vertex *>(data);
  // Consecutive triangles share corners. A bounded cache keeps identical
  // vertices once, including their exact normal, color and clipping height.
  // A collision simply costs an extra vertex and never merges a hard edge.
  struct Link { int original = -1, compact = 0; };
  std::vector<Link> cache(4096);
  std::vector<uint32_t> indices(count);
  int unique = 0;
  for (int i = 0; i < count; ++i) {
    uint32_t bits[3];
    std::memcpy(bits, points[i].p, sizeof(bits));
    uint32_t hash = (bits[0] * 0x9e3779b1u) ^ (bits[1] * 0xc2b2ae35u) ^
                    (bits[2] * 0x85ebca6bu);
    auto &hit = cache[hash >> 20];
    if (hit.original < 0 ||
        std::memcmp(points + i, points + hit.original, sizeof(Vertex)) != 0)
      hit = {i, unique++};
    indices[i] = hit.compact;
  }
  glBufferData(GL_ARRAY_BUFFER, unique * sizeof(Vertex), nullptr, GL_STATIC_DRAW);
  auto target = static_cast<Vertex *>(
      glMapBufferRange(GL_ARRAY_BUFFER, 0, unique * sizeof(Vertex),
                       GL_MAP_WRITE_BIT | GL_MAP_INVALIDATE_BUFFER_BIT));
  if (!target) {
    fail("Insufficient graphics memory for terrain");
    return 0;
  }
  uint32_t next = 0;
  for (int i = 0; i < count; ++i)
    if (indices[i] == next)
      target[next++] = points[i];
  glUnmapBuffer(GL_ARRAY_BUFFER);
  // Sort triangles into tiles while uploading them. Do not retain a second
  // world on the CPU.
  // Keep the continuous ground, mountains and water visible to the horizon.
  // Distant props have their own ranges so skipping them cannot open holes.
  constexpr int cells = 64 * 64;
  std::vector<Cell> grid(2 * cells);
  std::vector<uint16_t> tiles(count / 3);
  for (int i = 0; i < count; i += 3) {
    auto axis = [&](int k) {
      return std::clamp(
          int((points[i].p[k] + points[i + 1].p[k] + points[i + 2].p[k]) /
                  78.f +
              32),
          0, 63);
    };
    int tile = axis(2) * 64 + axis(0);
    _Float16 material;
    std::memcpy(&material, &points[i].normal[3], sizeof(material));
    if (material != 4 && material != 11 && material != 12 && material != 13) {
      tile += cells;
      grid[tile].detail = true;
    }
    tiles[i / 3] = tile;
    grid[tile].count += 3;
  }
  int offset = 0;
  for (auto &c : grid) {
    c.start = offset;
    offset += c.count;
    c.count = 0;
  }
  glBufferData(GL_ELEMENT_ARRAY_BUFFER, count * sizeof(uint32_t), nullptr, GL_STATIC_DRAW);
  auto ordered = static_cast<uint32_t *>(
      glMapBufferRange(GL_ELEMENT_ARRAY_BUFFER, 0, count * sizeof(uint32_t),
                       GL_MAP_WRITE_BIT | GL_MAP_INVALIDATE_BUFFER_BIT));
  if (!ordered) {
    fail("Insufficient graphics memory for terrain indices");
    return 0;
  }
  for (int i = 0; i < count; i += 3) {
    auto &c = grid[tiles[i / 3]];
    std::memcpy(ordered + c.start + c.count, indices.data() + i, 3 * sizeof(uint32_t));
    c.count += 3;
    for (int j = i; j < i + 3; j++)
      for (int k = 0; k < 3; k++) {
        c.lo[k] = std::min(c.lo[k], points[j].p[k]);
        c.hi[k] = std::max(c.hi[k], points[j].p[k]);
      }
  }
  glUnmapBuffer(GL_ELEMENT_ARRAY_BUFFER);
  glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
  for (auto &c : grid)
    if (c.count > 0)
      chunks.push_back(c);
  __android_log_print(ANDROID_LOG_INFO, "Kitsu", "Loaded %d vertices for %d indices", unique, count);
  return 1;
}
extern "C" int32_t kRender(const void *camera, const void *stream, const void *,
                           int32_t n, int32_t arena) {
  glEnable(GL_DEPTH_TEST);
  glDepthFunc(GL_LEQUAL);
  glBindBuffer(GL_UNIFORM_BUFFER, block);
  glBufferSubData(GL_UNIFORM_BUFFER, 0, 368, camera);
  if (!arena) {
    glUseProgram(scene);
    buffer(terrain);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, elements);
    // The eye follows two 4x4 matrices in Scene.
    auto vp = static_cast<const float *>(camera);
    auto eye = vp + 32;
    int start = 0, len = 0;
    auto flush = [&]() {
      if (len)
        glDrawElements(GL_TRIANGLES, len, GL_UNSIGNED_INT,
                       reinterpret_cast<const void *>(start * sizeof(uint32_t)));
      len = 0;
    };
    for (auto &c : chunks) {
      if (c.inRange(eye) && c.visible(vp)) {
        if (!len)
          start = c.start;
        len += c.count;
      } else
        flush();
    }
    flush();
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
  }
  glUseProgram(actorScene);
  buffer(actors);
  glBufferData(GL_ARRAY_BUFFER, n * sizeof(Vertex), stream, GL_STREAM_DRAW);
  glDrawArrays(GL_TRIANGLES, 0, n);
  for (int i = 0; i < 3; i++)
    glDisableVertexAttribArray(i);
  glUseProgram(sky);
  glDrawArrays(GL_TRIANGLES, 0, 3);
  glDisable(GL_DEPTH_TEST);
  return 1;
}

// JNI references are borrowed from the current render/input callback only.
#define JNI(name)                                                              \
  extern "C" JNIEXPORT void JNICALL Java_ro_kitsu_arena_mobile_Game_##name
JNI(start)(JNIEnv *e, jobject obj, jstring folder, jstring inbox) {
  bind(e, obj);
  auto c = e->GetObjectClass(obj);
  auto method = [&](const char *name, const char *sig) {
    return e->GetMethodID(c, name, sig);
  };
  call = {method("stack", "(Z)V"),
          method("transform", "(FFFFF)V"),
          method("clip", "(FFFFF)V"),
          method("map", "(IFFFF)V"),
          method("text", "(Ljava/lang/String;FFFIIFFFZ)F"),
          method("box", "(FFFFFIFF)V"),
          method("disc", "(FFFIFFF)V"),
          method("lines", "([FIFF)V"),
          method("glow", "(FFFIF)V"),
          method("gradient", "(FFFF[I)V"),
          method("audio", "(IF)V"),
          method("clearHUD", "()V")};
  if (e->ExceptionCheck())
    return;
  scene = program(ground_vert, ground_frag);
  actorScene = program(actor_vert, ground_frag);
  sky = program(triangle, sky_frag);
  ui = program(triangle, hud);
  if (!scene || !actorScene || !sky || !ui) {
    fail("OpenGL ES shader compilation failed");
    return;
  }
  glGenBuffers(1, &terrain);
  glGenBuffers(1, &elements);
  glGenBuffers(1, &actors);
  glGenBuffers(1, &block);
  glBindBuffer(GL_UNIFORM_BUFFER, block);
  glBufferData(GL_UNIFORM_BUFFER, 368, nullptr, GL_DYNAMIC_DRAW);
  glBindBufferBase(GL_UNIFORM_BUFFER, 0, block);
  glGenTextures(1, &overlay);
  glBindTexture(GL_TEXTURE_2D, overlay);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
  const char *path = e->GetStringUTFChars(folder, nullptr);
  const char *incoming = inbox ? e->GetStringUTFChars(inbox, nullptr) : nullptr;
  int ok = gameStart(path, incoming);
  if (incoming)
    e->ReleaseStringUTFChars(inbox, incoming);
  e->ReleaseStringUTFChars(folder, path);
  if (!ok)
    fail("Could not open Kitsu saves");
  else if (ok > 1)
    __android_log_print(ANDROID_LOG_INFO, "Kitsu", "Verified save in slot %d", ok - 1);
  else if (ok < 0)
    __android_log_print(ANDROID_LOG_WARN, "Kitsu", "Import deferred: %s",
                        ok == -2 ? "all slots in use" : "unreadable or invalid save");
}
JNI(insets)(JNIEnv *e, jobject obj, jfloat left, jfloat right) {
  bind(e, obj);
  gameInsets(left, right);
  repaint = true;
}
JNI(resize)(JNIEnv *e, jobject obj, jint w, jint h, jint screenWidth,
            jint screenHeight) {
  glViewport(0, 0, screenWidth, screenHeight);
  bind(e, obj);
  width = w;
  height = h;
  glBindTexture(GL_TEXTURE_2D, overlay);
  glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE,
               nullptr);
  gameResize(w, h);
  repaint = true;
}
JNI(touch)(JNIEnv *e, jobject obj, jint phase, jint id, jfloat x, jfloat y) {
  bind(e, obj);
  gameTouch(phase, id, x, y);
  if (phase != 1)
    repaint = true;
}
JNI(suspend)(JNIEnv *e, jobject obj) {
  bind(e, obj);
  gameSuspend();
  repaint = true;
}
JNI(goBack)(JNIEnv *e, jobject obj) {
  bind(e, obj);
  gameBack();
  repaint = true;
}
extern "C" JNIEXPORT jint JNICALL Java_ro_kitsu_arena_mobile_Game_frame(
    JNIEnv *e, jobject obj, jobject bitmap, jdouble now) {
  bind(e, obj);
  glClearColor(.06f, .09f, .18f, 1);
  glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
  int fps = gameFrame(now);
  if (e->ExceptionCheck())
    return 15;
  // Reuse the last transparent HUD between updates. Keep input, camera and
  // world simulation at full rate and refresh immediately on button presses.
  glBindTexture(GL_TEXTURE_2D, overlay);
  if (repaint || fps <= 30 || now - lastPaint >= 1. / 32.) {
    e->CallVoidMethod(obj, call.clearHUD);
    gamePaint();
    if (e->ExceptionCheck())
      return 15;
    void *pixels = nullptr;
    AndroidBitmapInfo info;
    if (AndroidBitmap_getInfo(e, bitmap, &info) != 0 ||
        AndroidBitmap_lockPixels(e, bitmap, &pixels) != 0)
      return 15;
    glPixelStorei(GL_UNPACK_ROW_LENGTH, info.stride / 4);
    glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, width, height, GL_RGBA,
                    GL_UNSIGNED_BYTE, pixels);
    glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
    AndroidBitmap_unlockPixels(e, bitmap);
    repaint = false;
    lastPaint = now;
  }
  glUseProgram(ui);
  glEnable(GL_BLEND);
  glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
  glDrawArrays(GL_TRIANGLES, 0, 3);
  glDisable(GL_BLEND);
  const GLenum depth = GL_DEPTH;
  glInvalidateFramebuffer(GL_FRAMEBUFFER, 1, &depth);
  return fps;
}
extern "C" {
void kAudio(int32_t fx, float v) {
  env->CallVoidMethod(host, call.audio, fx, v);
}
void hudSave() { env->CallVoidMethod(host, call.stack, JNI_TRUE); }
void hudRestore() { env->CallVoidMethod(host, call.stack, JNI_FALSE); }
void hudTransform(double x, double y, double sx, double sy, double a) {
  env->CallVoidMethod(host, call.transform, x, y, sx, sy, a);
}
void hudClip(double x, double y, double w, double h, double r) {
  env->CallVoidMethod(host, call.clip, x, y, w, h, r);
}
void hudBitmap(int i, double x, double y, double w, double h) {
  env->CallVoidMethod(host, call.map, i, x, y, w, h);
}
double hudText(const char *value, double x, double y, double size, int font,
               int col, double align, double a, double kern, int measure) {
  jstring s = env->NewStringUTF(value);
  auto w = env->CallFloatMethod(host, call.text, s, x, y, size, font, col,
                                align, a, kern, measure);
  env->DeleteLocalRef(s);
  return w;
}
void hudRect(double x, double y, double w, double h, double r, int col,
             double a, double b) {
  env->CallVoidMethod(host, call.box, x, y, w, h, r, col, a, b);
}
void hudCircle(double x, double y, double r, int col, double a, double b,
               double part) {
  env->CallVoidMethod(host, call.disc, x, y, r, col, a, b, part);
}
void hudGlow(double x, double y, double r, int col, double a) {
  env->CallVoidMethod(host, call.glow, x, y, r, col, a);
}
void hudPath(const double *xy, int n, int col, double a, double b) {
  std::vector<float> data(xy, xy + 2 * n);
  auto arr = env->NewFloatArray(2 * n);
  env->SetFloatArrayRegion(arr, 0, 2 * n, data.data());
  env->CallVoidMethod(host, call.lines, arr, col, a, b);
  env->DeleteLocalRef(arr);
}
void hudGradient(double x, double y, double w, double h, const int *colors,
                 const double *opacity, int n) {
  std::vector<jint> rgba(n);
  for (int i = 0; i < n; i++)
    rgba[i] =
        colors[i] | (uint32_t(std::clamp(opacity[i], 0., 1.) * 255 + .5) << 24);
  auto arr = env->NewIntArray(n);
  env->SetIntArrayRegion(arr, 0, n, rgba.data());
  env->CallVoidMethod(host, call.gradient, x, y, w, h, arr);
  env->DeleteLocalRef(arr);
}
}
