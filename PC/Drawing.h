#pragma once
#include "Common.h"
#include <d2d1_1helper.h>
#include <unordered_map>

using Matrix = D2D1::Matrix3x2F;
ComPtr<ID3D11On12Device> wrappedDevice;
ComPtr<ID3D11DeviceContext> context;
ComPtr<ID3D11Resource> wrapped[frames];
ComPtr<ID2D1Factory1> factory2D;
ComPtr<ID2D1DeviceContext> dc;
ComPtr<ID2D1Bitmap1> targets[frames], maps[4];
ComPtr<ID2D1SolidColorBrush> solid;
ComPtr<IDWriteFactory> fonts;
ComPtr<ID2D1StrokeStyle> rounded;
struct CanvasState {
    Matrix transform;
    int clips;
};
vector<CanvasState> states;
int clips = 0;

void initDrawing() {
    ComPtr<ID3D11Device> d11;
    IUnknown *queues[] = {queue12.Get()};
    HR(D3D11On12CreateDevice(device.Get(), D3D11_CREATE_DEVICE_BGRA_SUPPORT, nullptr, 0, queues, 1, 0,
                             &d11, &context, nullptr));
    HR(d11.As(&wrappedDevice));
    HR(D2D1CreateFactory(D2D1_FACTORY_TYPE_SINGLE_THREADED, IID_PPV_ARGS(&factory2D)));
    ComPtr<IDXGIDevice> dxgi;
    HR(d11.As(&dxgi));
    ComPtr<ID2D1Device> d2;
    HR(factory2D->CreateDevice(dxgi.Get(), &d2));
    HR(d2->CreateDeviceContext(D2D1_DEVICE_CONTEXT_OPTIONS_NONE, &dc));
    HR(DWriteCreateFactory(DWRITE_FACTORY_TYPE_SHARED, __uuidof(IDWriteFactory),
                           reinterpret_cast<IUnknown **>(fonts.GetAddressOf())));
    HR(dc->CreateSolidColorBrush(D2D1::ColorF(0u), &solid));
    auto style = D2D1::StrokeStyleProperties(D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
                                             D2D1_CAP_STYLE_ROUND, D2D1_LINE_JOIN_ROUND);
    HR(factory2D->CreateStrokeStyle(style, nullptr, 0, &rounded));
    auto fmt = D2D1::PixelFormat(windowFormat, D2D1_ALPHA_MODE_PREMULTIPLIED);
    auto options =
        D2D1::BitmapProperties1(D2D1_BITMAP_OPTIONS_TARGET | D2D1_BITMAP_OPTIONS_CANNOT_DRAW, fmt);
    for (int i = 0; i < frames; i++) {
        D3D11_RESOURCE_FLAGS flags{};
        flags.BindFlags = D3D11_BIND_RENDER_TARGET;
        HR(wrappedDevice->CreateWrappedResource(back[i].Get(), &flags, D3D12_RESOURCE_STATE_RENDER_TARGET,
                                                D3D12_RESOURCE_STATE_PRESENT, IID_PPV_ARGS(&wrapped[i])));
        ComPtr<IDXGISurface> surface;
        HR(wrapped[i].As(&surface));
        HR(dc->CreateBitmapFromDxgiSurface(surface.Get(), &options, &targets[i]));
    }
    auto properties = D2D1::BitmapProperties1(D2D1_BITMAP_OPTIONS_NONE, fmt);
    for (UINT i = 0; i < 4; i++) {
        auto data = readFile("map" + to_string(i) + ".bgra");
        UINT w = i == 3 ? 780 : 1450;
        if (data.size() != w * w * 4)
            throw runtime_error("Invalid minimap");
        HR(dc->CreateBitmap(D2D1::SizeU(w, w), data.data(), w * 4, &properties, &maps[i]));
    }
}
void beginDrawing() {
    ID3D11Resource *draw[] = {wrapped[current].Get()};
    wrappedDevice->AcquireWrappedResources(draw, 1);
    dc->SetTarget(targets[current].Get());
    dc->BeginDraw();
    dc->SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE);
    dc->SetTransform(Matrix(1, 0, 0, -1, 0, float(display.height)));
}
void finishDrawing() {
    if (!states.empty() || clips)
        throw runtime_error("Unbalanced HUD drawing");
    HRESULT result = dc->EndDraw();
    dc->SetTarget(nullptr);
    ID3D11Resource *draw[] = {wrapped[current].Get()};
    wrappedDevice->ReleaseWrappedResources(draw, 1);
    context->Flush();
    HR(result);
}
Matrix transform() {
    Matrix m;
    dc->GetTransform(&m);
    return m;
}
void hudSave() { states.push_back({transform(), clips}); }
void hudRestore() {
    if (states.empty())
        return;
    auto state = states.back();
    while (clips > state.clips) {
        dc->PopLayer();
        --clips;
    }
    dc->SetTransform(state.transform);
    states.pop_back();
}
void hudTransform(double x, double y, double sx, double sy, double angle) {
    Matrix m = Matrix::Rotation(float(angle * 57.295779513)) * Matrix::Scale(float(sx), float(sy)) *
               Matrix::Translation(float(x), float(y));
    dc->SetTransform(m * transform());
}
D2D1_RECT_F box(double x, double y, double w, double h) {
    return D2D1::RectF(float(x), float(y), float(x + w), float(y + h));
}
D2D1_COLOR_F rgba(int col, double a) { return D2D1::ColorF(UINT32(col), float(clamp(a, 0., 1.))); }
ID2D1Brush *inkBrush(int col, double a) {
    solid->SetColor(rgba(col, a));
    return solid.Get();
}
void hudClip(double x, double y, double w, double h, double r) {
    ComPtr<ID2D1RoundedRectangleGeometry> mask;
    auto rect = D2D1::RoundedRect(box(x, y, w, h), float(r), float(r));
    if (FAILED(factory2D->CreateRoundedRectangleGeometry(rect, &mask)))
        return;
    auto layer = D2D1::LayerParameters1(D2D1::InfiniteRect(), mask.Get());
    dc->PushLayer(layer, nullptr);
    ++clips;
}
void hudBitmap(int index, double x, double y, double w, double h) {
    if (index < 0 || index >= 4)
        return;
    auto rect = box(x, y, w, h);
    dc->DrawBitmap(maps[index].Get(), &rect, 1, D2D1_INTERPOLATION_MODE_LINEAR, nullptr, nullptr);
}
void hudRect(double x, double y, double w, double h, double r, int color, double alpha, double border) {
    if (w <= 0 || h <= 0 || alpha <= 0)
        return;
    auto rect = D2D1::RoundedRect(box(x, y, w, h), float(r), float(r));
    auto brush = inkBrush(color, alpha);
    if (border > 0)
        dc->DrawRoundedRectangle(rect, brush, float(border));
    else
        dc->FillRoundedRectangle(rect, brush);
}
void hudPath(const double *xy, int n, int color, double alpha, double stroke) {
    if (n < 2 || alpha <= 0)
        return;
    auto point = [xy](int i) { return D2D1::Point2F(float(xy[i * 2]), float(xy[i * 2 + 1])); };
    auto brush = inkBrush(color, alpha);
    if (n == 2 && stroke > 0) {
        dc->DrawLine(point(0), point(1), brush, float(stroke), rounded.Get());
        return;
    }
    ComPtr<ID2D1PathGeometry> geom;
    ComPtr<ID2D1GeometrySink> sink;
    if (FAILED(factory2D->CreatePathGeometry(&geom)) || FAILED(geom->Open(&sink)))
        return;
    sink->BeginFigure(point(0), stroke > 0 ? D2D1_FIGURE_BEGIN_HOLLOW : D2D1_FIGURE_BEGIN_FILLED);
    for (int i = 1; i < n; i++)
        sink->AddLine(point(i));
    sink->EndFigure(stroke > 0 ? D2D1_FIGURE_END_OPEN : D2D1_FIGURE_END_CLOSED);
    if (FAILED(sink->Close()))
        return;
    if (stroke > 0)
        dc->DrawGeometry(geom.Get(), brush, float(stroke), rounded.Get());
    else
        dc->FillGeometry(geom.Get(), brush);
}
void hudCircle(double x, double y, double r, int color, double alpha, double stroke, double part) {
    if (r <= 0 || part <= 0 || alpha <= 0)
        return;
    if (part < .9999) {
        double p[130];
        int steps = 1 + int(63 * part);
        for (int i = 0; i <= steps; i++) {
            double a = 6.283185307 * part * i / steps;
            p[2 * i] = x + r * sin(a);
            p[2 * i + 1] = y - r * cos(a);
        }
        hudPath(p, steps + 1, color, alpha, stroke);
        return;
    }
    auto e = D2D1::Ellipse(D2D1::Point2F(float(x), float(y)), float(r), float(r));
    auto brush = inkBrush(color, alpha);
    if (stroke > 0)
        dc->DrawEllipse(e, brush, float(stroke));
    else
        dc->FillEllipse(e, brush);
}
void hudGlow(double x, double y, double r, int color, double alpha) {
    if (alpha <= 0 || r <= 0)
        return;
    auto p = D2D1::Point2F(float(x), float(y));
    D2D1_GRADIENT_STOP stops[] = {{0, rgba(color, alpha)}, {1, rgba(color, 0)}};
    ComPtr<ID2D1GradientStopCollection> palette;
    if (FAILED(dc->CreateGradientStopCollection(stops, 2, &palette)))
        return;
    ComPtr<ID2D1RadialGradientBrush> brush;
    auto desc = D2D1::RadialGradientBrushProperties(p, D2D1::Point2F(), float(r), float(r));
    if (SUCCEEDED(dc->CreateRadialGradientBrush(desc, palette.Get(), &brush)))
        dc->FillEllipse(D2D1::Ellipse(p, float(r), float(r)), brush.Get());
}
void hudGradient(double x, double y, double w, double h, const int *colors, const double *alpha, int n) {
    if (n < 2)
        return;
    vector<D2D1_GRADIENT_STOP> stops(n);
    for (int i = 0; i < n; i++)
        stops[i] = {float(i) / (n - 1), rgba(colors[i], alpha[i])};
    ComPtr<ID2D1GradientStopCollection> palette;
    if (FAILED(dc->CreateGradientStopCollection(stops.data(), n, &palette)))
        return;
    ComPtr<ID2D1LinearGradientBrush> brush;
    auto desc =
        D2D1::LinearGradientBrushProperties(D2D1::Point2F(0, float(y)), D2D1::Point2F(0, float(y + h)));
    if (SUCCEEDED(dc->CreateLinearGradientBrush(desc, palette.Get(), &brush)))
        dc->FillRectangle(box(x, y, w, h), brush.Get());
}
double hudText(const char *text, double x, double y, double size, int font, int color, double align,
               double alpha, double kern, int measure) {
    if (!*text || size <= 0)
        return 0;
    static unordered_map<string, ComPtr<IDWriteTextLayout>> cache;
    if (cache.size() >= 3000)
        cache.clear();
    string key = to_string(font) + "/" + to_string(size) + "/" + to_string(kern) + "/" + text;
    auto &layout = cache[key];
    if (!layout) {
        ComPtr<IDWriteTextFormat> fmt;
        auto weight = font == 0   ? DWRITE_FONT_WEIGHT_SEMI_BOLD
                      : font == 1 ? DWRITE_FONT_WEIGHT_BOLD
                                  : DWRITE_FONT_WEIGHT_BLACK;
        auto style = font == 3 ? DWRITE_FONT_STYLE_ITALIC : DWRITE_FONT_STYLE_NORMAL;
        if (FAILED(fonts->CreateTextFormat(L"Segoe UI", nullptr, weight, style,
                                           DWRITE_FONT_STRETCH_NORMAL, float(size), L"en-US", &fmt)))
            return 0;
        wstring value = wide(text);
        if (FAILED(fonts->CreateTextLayout(value.c_str(), UINT32(value.size()), fmt.Get(), 8192, 2048,
                                           &layout)))
            return 0;
        ComPtr<IDWriteTextLayout1> spacing;
        if (kern && SUCCEEDED(layout.As(&spacing)))
            spacing->SetCharacterSpacing(0, float(kern), 0, {0, UINT32(value.size())});
    }
    DWRITE_TEXT_METRICS m{};
    layout->GetMetrics(&m);
    if (!measure) {
        auto p = D2D1::Point2F(float(x - align * m.width), float(y - m.height * .5));
        dc->DrawTextLayout(p, layout.Get(), inkBrush(color, alpha));
    }
    return m.width;
}
