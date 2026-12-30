package ro.kitsu.arena.mobile;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.res.AssetFileDescriptor;
import android.graphics.*;
import android.media.*;
import android.opengl.GLSurfaceView;
import android.os.*;
import android.view.*;
import java.io.*;
import java.nio.ByteBuffer;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import javax.microedition.khronos.egl.EGLConfig;
import javax.microedition.khronos.opengles.GL10;

public final class Game extends Activity implements GLSurfaceView.Renderer {
  static { System.loadLibrary("Kitsu"); }
  private native void start(String folder, String inbox);
  private native void insets(float left, float right);
  private native void resize(int width, int height, int screenWidth,
                             int screenHeight);
  private native int frame(Bitmap pixels, double seconds);
  private native void touch(int phase, int id, float x, float y);
  private native void suspend();
  private native void goBack();

  private GLSurfaceView surface;
  private String titleSubtitle;
  private Bitmap pixels;
  private Canvas canvas;
  private final Paint brush =
      new Paint(Paint.ANTI_ALIAS_FLAG | Paint.SUBPIXEL_TEXT_FLAG);
  private final Path path = new Path();
  private final RectF rect = new RectF();
  private final Bitmap[] maps = new Bitmap[4];
  private final Typeface[] fonts = {Typeface.create("sans-serif-medium", 0),
                                    Typeface.DEFAULT_BOLD,
                                    Typeface.create("sans-serif-black", 0),
                                    Typeface.create("sans-serif-black", 2)};
  private SoundPool pool;
  private MediaPlayer music;
  private final int[] sounds = new int[14];
  private volatile boolean paused = true, failed;
  private boolean ready;
  private float gain = 0;
  private int cutoutLeft, cutoutRight, bufferWidth, bufferHeight;
  private long nextFrame;

  @Override
  public void onCreate(Bundle saved) {
    super.onCreate(saved);
    Window window = getWindow();
    if (Build.VERSION.SDK_INT >= 28) {
      WindowManager.LayoutParams attrs = window.getAttributes();
      attrs.layoutInDisplayCutoutMode = Build.VERSION.SDK_INT >= 30
          ? WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
          : WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
      window.setAttributes(attrs);
    }
    if (Build.VERSION.SDK_INT >= 30)
      window.setDecorFitsSystemWindows(false);
    window.setStatusBarColor(Color.TRANSPARENT);
    window.setNavigationBarColor(Color.TRANSPARENT);
    if (Build.VERSION.SDK_INT >= 29) {
      window.setStatusBarContrastEnforced(false);
      window.setNavigationBarContrastEnforced(false);
    }
    String name = getTitle().toString();
    titleSubtitle = name.replaceFirst("^Kitsu - ", "").toUpperCase(java.util.Locale.ROOT);
    surface = new GLSurfaceView(this);
    surface.setEGLContextClientVersion(3);
    surface.setEGLConfigChooser(8, 8, 8, 8, 24, 0);
    surface.setPreserveEGLContextOnPause(true);
    surface.setRenderer(this);
    surface.setOnTouchListener((v, event) -> {
      int action = event.getActionMasked();
      for (int i = 0; i < event.getPointerCount(); i++) {
        if (action != MotionEvent.ACTION_MOVE &&
            action != MotionEvent.ACTION_CANCEL && i != event.getActionIndex())
          continue;
        int id = event.getPointerId(i);
        int phase = action == MotionEvent.ACTION_MOVE ? 1
                    : action == MotionEvent.ACTION_CANCEL
                        ? 3
                        : (action == MotionEvent.ACTION_DOWN ||
                                   action == MotionEvent.ACTION_POINTER_DOWN
                               ? 0
                               : 2);
        float x = event.getX(i) / v.getWidth(),
              y = event.getY(i) / v.getHeight();
        surface.queueEvent(() -> {
          if (ready && !paused && pixels != null)
            touch(phase, id, x * pixels.getWidth(), y * pixels.getHeight());
        });
      }
      return true;
    });
    // Keep layout and touch coordinates at the full display size. Only the
    // backing buffer is scaled, independently of the camera cutout.
    surface.addOnLayoutChangeListener((v, l, t, r, b, ol, ot, or, ob) -> {
      int w = r - l, h = b - t;
      if (w <= 0 || h <= 0)
        return;
      float scale = Math.min(1f, Math.min(1664f / w, 960f / h));
      int bw = Math.round(w * scale), bh = Math.round(h * scale);
      if (bufferWidth != bw || bufferHeight != bh) {
        bufferWidth = bw;
        bufferHeight = bh;
        surface.getHolder().setFixedSize(bw, bh);
      }
      updateCutout();
    });
    if (Build.VERSION.SDK_INT >= 28) {
      surface.setOnApplyWindowInsetsListener((v, wi) -> {
        DisplayCutout d = wi.getDisplayCutout();
        cutoutLeft = d == null ? 0 : d.getSafeInsetLeft();
        cutoutRight = d == null ? 0 : d.getSafeInsetRight();
        updateCutout();
        return wi;
      });
    }
    setContentView(surface);
    window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
  }
  private void updateCutout() {
    float w = surface.getWidth();
    if (w <= 0)
      return;
    float left = cutoutLeft / w, right = cutoutRight / w;
    surface.queueEvent(() -> {
      if (ready)
        insets(left, right);
    });
  }
  @Override
  public void onWindowFocusChanged(boolean focus) {
    super.onWindowFocusChanged(focus);
    if (focus) {
      if (Build.VERSION.SDK_INT >= 30) {
        WindowInsetsController bars = getWindow().getInsetsController();
        if (bars != null) {
          bars.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
          bars.hide(WindowInsets.Type.systemBars());
        }
      } else {
        getWindow().getDecorView().setSystemUiVisibility(5894);
      }
    } else if (!paused)
      surface.queueEvent(() -> {
        if (ready)
          suspend();
      });
  }
  @Override
  public void onBackPressed() {
    surface.queueEvent(() -> {
      if (ready)
        goBack();
    });
  }
  @Override
  protected void onResume() {
    super.onResume();
    paused = false;
    surface.onResume();
  }
  @Override
  protected void onPause() {
    paused = true;
    CountDownLatch done = new CountDownLatch(1);
    surface.queueEvent(() -> {
      if (ready) {
        suspend();
        audio(-1, 0);
      }
      done.countDown();
    });
    try {
      done.await(2, TimeUnit.SECONDS);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
    surface.onPause();
    super.onPause();
  }
  @Override
  protected void onDestroy() {
    if (music != null)
      music.release();
    if (pool != null)
      pool.release();
    super.onDestroy();
  }
  private void loadAudio() throws IOException {
    AudioAttributes attrs = new AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_GAME)
                                .build();
    pool = new SoundPool.Builder()
               .setAudioAttributes(attrs)
               .setMaxStreams(12)
               .build();
    for (int i = 0; i < 14; i++) {
      try (AssetFileDescriptor fd = getAssets().openFd("fx" + i + ".wav")) {
        sounds[i] = pool.load(fd, 1);
      }
    }
    try (AssetFileDescriptor fd = getAssets().openFd("Kitsu.wav")) {
      music = new MediaPlayer();
      music.setAudioAttributes(attrs);
      music.setDataSource(fd);
      music.setLooping(true);
      music.prepare();
    }
  }
  private void audio(int fx, float v) {
    if (fx >= 0) {
      if (pool != null)
        pool.play(sounds[fx], v, v, 1, 0, 1);
    } else if (music != null && v != gain) {
      gain = v;
      music.setVolume(v, v);
      if (v > 0)
        music.start();
      else if (music.isPlaying())
        music.pause();
    }
  }
  private void error(Exception e) {
    failed = true;
    android.util.Log.e("Kitsu", "Unable to load game", e);
    runOnUiThread(()
                      -> new AlertDialog.Builder(this)
                             .setTitle(getTitle())
                             .setMessage(e.toString())
                             .setPositiveButton("OK", (d, b) -> finish())
                             .show());
  }
  public void onSurfaceCreated(GL10 gl, EGLConfig config) {
    try {
      if (pool == null)
        loadAudio();
      File base = getExternalFilesDir(null);
      File inbox = base == null ? null : new File(base, "Import");
      if (inbox != null)
        inbox.mkdirs();
      start(getFilesDir().getAbsolutePath(), inbox == null ? null : inbox.getAbsolutePath());
      ready = true;
    } catch (Exception e) {
      error(e);
    }
  }
  public void onSurfaceChanged(GL10 gl, int w, int h) {
    if (!ready || w <= 0 || h <= 0)
      return;
    float s = Math.min(1f, Math.min(1536f / w, 900f / h));
    pixels = Bitmap.createBitmap(Math.round(s * w), Math.round(s * h),
                                 Bitmap.Config.ARGB_8888);
    canvas = new Canvas(pixels);
    canvas.translate(0, pixels.getHeight());
    canvas.scale(1, -1);
    resize(pixels.getWidth(), pixels.getHeight(), w, h);
    surface.post(this::updateCutout);
  }
  public void onDrawFrame(GL10 gl) {
    if (paused || failed || !ready || pixels == null) {
      SystemClock.sleep(30);
      return;
    }
    // Include the previous buffer swap in the frame budget.
    long left = nextFrame - System.nanoTime();
    if (left >= 1000000L)
      SystemClock.sleep(left / 1000000L);
    long now = System.nanoTime();
    int fps = frame(pixels, now / 1e9);
    long interval = 1000000000L / Math.max(fps, 15);
    nextFrame = Math.max(nextFrame + interval, now + interval / 2);
  }
  // Called only by the rendering thread while Swift paints the portable Canvas.
  private void clearHUD() {
    pixels.eraseColor(0);
  }
  private void stack(boolean push) {
    if (push)
      canvas.save();
    else
      canvas.restore();
  }
  private void transform(float x, float y, float sx, float sy, float a) {
    canvas.translate(x, y);
    canvas.scale(sx, sy);
    if (a != 0)
      canvas.rotate((float)Math.toDegrees(a));
  }
  private void clip(float x, float y, float w, float h, float r) {
    path.reset();
    path.addRoundRect(x, y, x + w, y + h, r, r, Path.Direction.CW);
    canvas.clipPath(path);
  }
  private void map(int i, float x, float y, float w, float h) {
    int side = i == 3 ? 780 : 1450;
    if (maps[i] == null) {
      try (InputStream in = getAssets().open("map" + i + ".bgra")) {
        byte[] data = new byte[side * side * 4];
        new DataInputStream(in).readFully(data);
        for (int k = 0; k < data.length; k += 4) {
          byte b = data[k];
          data[k] = data[k + 2];
          data[k + 2] = b;
        }
        maps[i] = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888);
        maps[i].copyPixelsFromBuffer(ByteBuffer.wrap(data));
      } catch (IOException e) {
        error(e);
        return;
      }
    }
    rect.set(x, y, x + w, y + h);
    paint(0xffffff, 1, 0);
    brush.setFilterBitmap(true);
    canvas.drawBitmap(maps[i], null, rect, brush);
  }
  private void paint(int color, float a, float border) {
    brush.setShader(null);
    brush.setColor((color & 0xffffff) |
                   (Math.round(Math.max(0, Math.min(1, a)) * 255) << 24));
    brush.setStyle(border > 0 ? Paint.Style.STROKE : Paint.Style.FILL);
    brush.setStrokeWidth(border);
    brush.setStrokeJoin(Paint.Join.ROUND);
    brush.setStrokeCap(Paint.Cap.ROUND);
  }
  private float text(String s, float x, float y, float size, int font,
                     int color, float align, float a, float kern,
                     boolean measure) {
    if (size <= 0)
      return 0;
    // Keep the KITSU wordmark and use the Android edition name on its ribbon.
    if (s.equals("AWAKENING OF THE WORLDS") || s.equals("TREZIREA LUMILOR")) {
      s = titleSubtitle;
      kern = 1.5f;
    }
    paint(color, a, 0);
    brush.setTypeface(fonts[font]);
    brush.setTextSize(size);
    brush.setLetterSpacing(kern / size);
    float w = brush.measureText(s);
    if (!measure)
      canvas.drawText(s, x - w * align,
                      y - (brush.ascent() + brush.descent()) * 0.5f, brush);
    return w;
  }
  private void box(float x, float y, float w, float h, float r, int col,
                   float a, float b) {
    paint(col, a, b);
    canvas.drawRoundRect(x, y, x + w, y + h, r, r, brush);
  }
  private void disc(float x, float y, float r, int col, float a, float b,
                    float part) {
    paint(col, a, b);
    if (part >= 1)
      canvas.drawCircle(x, y, r, brush);
    else
      canvas.drawArc(x - r, y - r, x + r, y + r, -90, part * 360, false, brush);
  }
  private void lines(float[] xy, int col, float a, float b) {
    paint(col, a, b);
    path.rewind();
    path.moveTo(xy[0], xy[1]);
    for (int i = 2; i < xy.length; i += 2)
      path.lineTo(xy[i], xy[i + 1]);
    if (b == 0)
      path.close();
    canvas.drawPath(path, brush);
  }
  private void glow(float x, float y, float r, int col, float a) {
    if (r <= 0)
      return;
    paint(col, a, 0);
    brush.setShader(new RadialGradient(x, y, r, col | 0xff000000,
                                       col & 0xffffff, Shader.TileMode.CLAMP));
    canvas.drawCircle(x, y, r, brush);
  }
  private void gradient(float x, float y, float w, float h, int[] colors) {
    if (h <= 0)
      return;
    paint(0, 1, 0);
    brush.setShader(new LinearGradient(0, y, 0, y + h, colors, null,
                                       Shader.TileMode.CLAMP));
    canvas.drawRect(x, y, x + w, y + h, brush);
  }
}
