#pragma once
#include "RTX.h"

enum Target { Sun, Depth, Color, Motion, Upscaled, GlowA, GlowB, TargetCount };
ComPtr<ID3D12DescriptorHeap> views, rtvs, dsvs;
ComPtr<ID3D12RootSignature> root;
using Pipeline = ComPtr<ID3D12PipelineState>;
Pipeline paint, traced, sun, sky, highlights, blur, post;
constexpr auto psRead = D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE;
constexpr auto computeRead = D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
constexpr auto writeRT = D3D12_RESOURCE_STATE_RENDER_TARGET;
constexpr auto writeDepth = D3D12_RESOURCE_STATE_DEPTH_WRITE;
constexpr auto writeUAV = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
constexpr auto presentState = D3D12_RESOURCE_STATE_PRESENT;
constexpr UINT sceneSize = 368;
struct Uniforms {
    unsigned char scene[sceneSize], past[sceneSize];
    float x, y, w, h, encoded, pad[3];
} constants{};
static_assert(sizeof(Uniforms) == 768);
bool resetHistory = true, fallbackNextFrame = false;
UINT sequence = 0, dlssFrames = 0, tracedFrames = 0, sceneFrames = 0;

void makeHeap(ComPtr<ID3D12DescriptorHeap> &heap, D3D12_DESCRIPTOR_HEAP_TYPE type, UINT count,
              bool visible = false) {
    D3D12_DESCRIPTOR_HEAP_DESC d{};
    d.NumDescriptors = count;
    d.Type = type;
    if (visible)
        d.Flags = D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE;
    HR(device->CreateDescriptorHeap(&d, IID_PPV_ARGS(&heap)));
}
D3D12_CPU_DESCRIPTOR_HANDLE cpu(ID3D12DescriptorHeap *heap, UINT slot) {
    auto c = heap->GetCPUDescriptorHandleForHeapStart();
    c.ptr += slot * device->GetDescriptorHandleIncrementSize(heap->GetDesc().Type);
    return c;
}
D3D12_GPU_DESCRIPTOR_HANDLE gpu(UINT slot) {
    auto g = views->GetGPUDescriptorHandleForHeapStart();
    g.ptr += slot * device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);
    return g;
}
struct Texture {
    Resource r;
    D3D12_RESOURCE_STATES state{};
    D3D12_CPU_DESCRIPTOR_HANDLE view{};
    void use(D3D12_RESOURCE_STATES dest) {
        transition(r.Get(), state, dest);
        state = dest;
    }
    void create(Target index, int w, int h, DXGI_FORMAT format, D3D12_RESOURCE_FLAGS flags) {
        r.Reset();
        const bool depth = flags == D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL;
        D3D12_RESOURCE_DESC d{};
        d.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        d.Width = w;
        d.Height = h;
        d.DepthOrArraySize = d.MipLevels = d.SampleDesc.Count = 1;
        d.Format = depth ? DXGI_FORMAT_R32_TYPELESS : format;
        d.Flags = flags;
        D3D12_HEAP_PROPERTIES p{};
        p.Type = D3D12_HEAP_TYPE_DEFAULT;
        p.CreationNodeMask = p.VisibleNodeMask = 1;
        D3D12_CLEAR_VALUE clear{};
        clear.Format = format;
        clear.DepthStencil.Depth = 1;
        state = depth                                                 ? writeDepth
                : flags == D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS ? writeUAV
                                                                      : writeRT;
        HR(device->CreateCommittedResource(&p, D3D12_HEAP_FLAG_NONE, &d, state, depth ? &clear : nullptr,
                                           IID_PPV_ARGS(&r)));
        if (depth) {
            D3D12_DEPTH_STENCIL_VIEW_DESC desc{};
            desc.Format = depthFormat;
            desc.ViewDimension = D3D12_DSV_DIMENSION_TEXTURE2D;
            view = cpu(dsvs.Get(), index);
            device->CreateDepthStencilView(r.Get(), &desc, view);
        } else if (state == writeRT) {
            view = cpu(rtvs.Get(), index);
            device->CreateRenderTargetView(r.Get(), nullptr, view);
        }
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = depth ? DXGI_FORMAT_R32_FLOAT : format;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        srv.Texture2D.MipLevels = 1;
        device->CreateShaderResourceView(r.Get(), &srv, cpu(views.Get(), index));
    }
} tex[TargetCount];

void configure(int quality, int ray) {
    idle();
    dlssFrames = tracedFrames = sceneFrames = 0;
    if (!tex[Color].r || quality != display.dlss || fallbackNextFrame) {
        fallbackNextFrame = false;
        dlss.select(quality);
        int w = display.rw, h = display.rh;
        tex[Upscaled].r.Reset();
        tex[Depth].create(Depth, w, h, depthFormat, D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL);
        tex[Color].create(Color, w, h, hdr, D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET);
        tex[Motion].create(Motion, w, h, velocity, D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET);
        if (dlss.feature)
            tex[Upscaled].create(Upscaled, display.width, display.height, hdr,
                                 D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS);
    }
    if (display.rt != (ray && display.canRT)) {
        display.rt = ray && display.canRT;
        buildWorldAS();
    }
    resetHistory = true;
}
enum Binding { FrameData, DrawData, ShadowSRV, ColorSRV, GlowSRV, WorldAS, OldVertices };
void makeSignature() {
    D3D12_ROOT_PARAMETER params[7]{};
    params[FrameData].ParameterType = D3D12_ROOT_PARAMETER_TYPE_CBV;
    params[DrawData].ParameterType = D3D12_ROOT_PARAMETER_TYPE_32BIT_CONSTANTS;
    params[DrawData].Constants = {1, 0, 2};
    D3D12_DESCRIPTOR_RANGE ranges[3]{};
    for (UINT i = 0; i < 3; i++) {
        ranges[i] = {D3D12_DESCRIPTOR_RANGE_TYPE_SRV, 1, i, 0, 0};
        auto &param = params[ShadowSRV + i];
        param.ParameterType = D3D12_ROOT_PARAMETER_TYPE_DESCRIPTOR_TABLE;
        param.DescriptorTable = {1, &ranges[i]};
        param.ShaderVisibility = D3D12_SHADER_VISIBILITY_PIXEL;
    }
    params[WorldAS].ParameterType = D3D12_ROOT_PARAMETER_TYPE_SRV;
    params[WorldAS].Descriptor = {3, 0};
    params[WorldAS].ShaderVisibility = D3D12_SHADER_VISIBILITY_PIXEL;
    params[OldVertices].ParameterType = D3D12_ROOT_PARAMETER_TYPE_SRV;
    params[OldVertices].Descriptor = {4, 0};
    params[OldVertices].ShaderVisibility = D3D12_SHADER_VISIBILITY_VERTEX;
    D3D12_STATIC_SAMPLER_DESC sm[2]{};
    for (UINT i = 0; i < 2; i++) {
        auto &s = sm[i];
        s.Filter = i ? D3D12_FILTER_MIN_MAG_MIP_LINEAR : D3D12_FILTER_COMPARISON_MIN_MAG_LINEAR_MIP_POINT;
        s.AddressU = s.AddressV = s.AddressW = D3D12_TEXTURE_ADDRESS_MODE_CLAMP;
        s.ShaderRegister = i;
        s.MaxAnisotropy = 1;
        s.ComparisonFunc = D3D12_COMPARISON_FUNC_LESS_EQUAL;
        s.MaxLOD = D3D12_FLOAT32_MAX;
        s.ShaderVisibility = D3D12_SHADER_VISIBILITY_PIXEL;
    }
    D3D12_ROOT_SIGNATURE_DESC d{7, params, 2, sm,
                                D3D12_ROOT_SIGNATURE_FLAG_ALLOW_INPUT_ASSEMBLER_INPUT_LAYOUT};
    ComPtr<ID3DBlob> blob, err;
    auto result = D3D12SerializeRootSignature(&d, D3D_ROOT_SIGNATURE_VERSION_1, &blob, &err);
    if (FAILED(result) && err)
        throw runtime_error((const char *)err->GetBufferPointer());
    HR(result);
    HR(device->CreateRootSignature(0, blob->GetBufferPointer(), blob->GetBufferSize(),
                                   IID_PPV_ARGS(&root)));
}

Pipeline pipeline(string vs, string ps, bool depth, bool finalPass = false) {
    D3D12_GRAPHICS_PIPELINE_STATE_DESC d{};
    d.pRootSignature = root.Get();
    auto vert = readFile(vs + ".dxil");
    auto pixel = ps.empty() ? vector<char>{} : readFile(ps + ".dxil");
    d.VS = {vert.data(), vert.size()};
    if (!pixel.empty())
        d.PS = {pixel.data(), pixel.size()};
    D3D12_INPUT_ELEMENT_DESC layout[] = {
        {"POSITION", 0, DXGI_FORMAT_R32G32B32A32_FLOAT, 0, 0, D3D12_INPUT_CLASSIFICATION_PER_VERTEX_DATA,
         0},
        {"COLOR", 0, DXGI_FORMAT_R16G16B16A16_SINT, 0, 16, D3D12_INPUT_CLASSIFICATION_PER_VERTEX_DATA, 0},
        {"NORMAL", 0, DXGI_FORMAT_R16G16B16A16_SINT, 0, 24, D3D12_INPUT_CLASSIFICATION_PER_VERTEX_DATA,
         0}};
    if (vs != "screen")
        d.InputLayout = {layout, 3};
    d.SampleMask = UINT_MAX;
    d.SampleDesc.Count = 1;
    d.PrimitiveTopologyType = D3D12_PRIMITIVE_TOPOLOGY_TYPE_TRIANGLE;
    auto &raster = d.RasterizerState;
    raster.FillMode = D3D12_FILL_MODE_SOLID;
    raster.CullMode = D3D12_CULL_MODE_NONE;
    raster.DepthClipEnable = TRUE;
    if (ps.empty()) {
        raster.DepthBias = 80;
        raster.SlopeScaledDepthBias = 1.18f;
        raster.DepthBiasClamp = .003f;
    }
    auto &ds = d.DepthStencilState;
    ds.DepthEnable = depth;
    ds.DepthWriteMask = depth ? D3D12_DEPTH_WRITE_MASK_ALL : D3D12_DEPTH_WRITE_MASK_ZERO;
    ds.DepthFunc = D3D12_COMPARISON_FUNC_LESS_EQUAL;
    ds.FrontFace = ds.BackFace = {D3D12_STENCIL_OP_KEEP, D3D12_STENCIL_OP_KEEP, D3D12_STENCIL_OP_KEEP,
                                  D3D12_COMPARISON_FUNC_ALWAYS};
    if (depth)
        d.DSVFormat = depthFormat;
    auto &blend = d.BlendState.RenderTarget[0];
    blend.SrcBlend = blend.SrcBlendAlpha = D3D12_BLEND_ONE;
    blend.DestBlend = blend.DestBlendAlpha = D3D12_BLEND_ZERO;
    blend.BlendOp = blend.BlendOpAlpha = D3D12_BLEND_OP_ADD;
    blend.LogicOp = D3D12_LOGIC_OP_NOOP;
    blend.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
    if (!ps.empty()) {
        d.NumRenderTargets = depth ? 2 : 1;
        d.RTVFormats[0] = finalPass ? windowFormat : hdr;
        if (depth)
            d.RTVFormats[1] = velocity;
    }
    Pipeline result;
    HR(device->CreateGraphicsPipelineState(&d, IID_PPV_ARGS(&result)));
    return result;
}
void initRenderer(int quality, int ray) {
    makeHeap(views, D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV, TargetCount, true);
    makeHeap(rtvs, D3D12_DESCRIPTOR_HEAP_TYPE_RTV, TargetCount + frames);
    makeHeap(dsvs, D3D12_DESCRIPTOR_HEAP_TYPE_DSV, 2);
    for (int i = 0; i < frames; i++)
        device->CreateRenderTargetView(back[i].Get(), nullptr, cpu(rtvs.Get(), TargetCount + i));
    makeSignature();
    sun = pipeline("shadow", "", true);
    paint = pipeline("geom", "shade", true);
    sky = pipeline("screen", "sky", true);
    post = pipeline("screen", "post", false, true);
    highlights = pipeline("screen", "highlights", false);
    blur = pipeline("screen", "blur", false);
    if (display.canRT) {
        try {
            traced = pipeline("geom", "rayShade", true);
        } catch (const exception &e) {
            display.canRT = 0;
            fprintf(stderr, "DXR unavailable. %s\n", e.what());
        }
    }
    tex[Sun].create(Sun, shadowSize, shadowSize, depthFormat, D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL);
    for (auto i : {GlowA, GlowB})
        tex[i].create(i, display.width / 4, display.height / 4, hdr,
                      D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET);
    dlss.init();
    configure(quality, ray);
}
float halton(UINT n, UINT base) {
    float x = 0, f = 1;
    while (n) {
        f /= base;
        x += f * (n % base);
        n /= base;
    }
    return x - .5f;
}
void viewport(int w, int h) {
    D3D12_VIEWPORT v{0, 0, float(w), float(h), 0, 1};
    D3D12_RECT r{0, 0, w, h};
    list->RSSetViewports(1, &v);
    list->RSSetScissorRects(1, &r);
}
void bindFrame(const Frame &f) {
    ID3D12DescriptorHeap *heaps[] = {views.Get()};
    list->SetDescriptorHeaps(1, heaps);
    list->SetGraphicsRootSignature(root.Get());
    list->SetGraphicsRootConstantBufferView(FrameData, f.constants->GetGPUVirtualAddress());
    list->IASetPrimitiveTopology(D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
}
void args(float x, float y) {
    float values[] = {x, y};
    list->SetGraphicsRoot32BitConstants(DrawData, 2, values, 0);
}
void geometry(Resource &resource, UINT count, bool actor, bool history) {
    if (!count)
        return;
    D3D12_VERTEX_BUFFER_VIEW vb{resource->GetGPUVirtualAddress(), count * 32, 32};
    list->IASetVertexBuffers(0, 1, &vb);
    args(actor ? 1.f : 0.f, history ? 1.f : 0.f);
    list->DrawInstanced(count, 1, 0, 0);
}
void glowPass(Pipeline &p, Target src, Target dst, float dx, float dy) {
    tex[dst].use(writeRT);
    list->SetPipelineState(p.Get());
    list->SetGraphicsRootDescriptorTable(ColorSRV, gpu(src));
    list->OMSetRenderTargets(1, &tex[dst].view, FALSE, nullptr);
    args(dx, dy);
    list->DrawInstanced(3, 1, 0, 0);
    tex[dst].use(psRead);
}

void renderWorld(const void *scene, const void *vertices, const void *previous, UINT count, bool cut) {
    if (fallbackNextFrame)
        configure(0, display.rt);
    beginCommands();
    auto &frame = ringBuffer[current];
    auto output = cpu(rtvs.Get(), TargetCount + current);
    transition(back[current].Get(), presentState, writeRT);
    if (!scene || !count) {
        float black[] = {.055f, .08f, .14f, 1};
        list->ClearRenderTargetView(output, black, 0, nullptr);
        resetHistory = true;
        submit();
        return;
    }
    cut |= resetHistory;
    resetHistory = false;
    if (cut)
        sequence = 0;
    memcpy(constants.past, cut ? scene : constants.scene, sceneSize);
    memcpy(constants.scene, scene, sceneSize);
    constants.w = float(display.rw);
    constants.h = float(display.rh);
    const bool scaling = dlss.feature != nullptr;
    constants.encoded = scaling ? 1.f : 0.f;
    const float ratio = float(display.width) / constants.w;
    const UINT phases = max(8u, UINT(round(8 * ratio * ratio)));
    sequence = sequence % phases + 1;
    constants.x = scaling ? halton(sequence, 2) : 0;
    constants.y = scaling ? halton(sequence, 3) : 0;
    upload(frame.constants, &constants, sizeof constants);
    upload(frame.actors, vertices, size_t(count) * 32);
    bool history = scaling && !cut && previous;
    if (history)
        upload(frame.previous, previous, size_t(count) * 16);
    bindFrame(frame);
    list->SetGraphicsRootShaderResourceView(
        OldVertices, (history ? frame.previous : frame.actors)->GetGPUVirtualAddress());
    bool trace = display.rt && tlas && traced;
    if (trace)
        list->SetGraphicsRootShaderResourceView(WorldAS, tlas->GetGPUVirtualAddress());
    viewport(shadowSize, shadowSize);
    tex[Sun].use(writeDepth);
    list->OMSetRenderTargets(0, nullptr, FALSE, &tex[Sun].view);
    list->ClearDepthStencilView(tex[Sun].view, D3D12_CLEAR_FLAG_DEPTH, 1, 0, 0, nullptr);
    list->SetPipelineState(sun.Get());
    if (!trace)
        geometry(landscape, groundCount, false, false);
    geometry(frame.actors, count, true, false);
    tex[Sun].use(psRead);
    list->SetGraphicsRootDescriptorTable(ShadowSRV, gpu(Sun));
    viewport(display.rw, display.rh);
    tex[Color].use(writeRT);
    tex[Motion].use(writeRT);
    tex[Depth].use(writeDepth);
    D3D12_CPU_DESCRIPTOR_HANDLE colors[] = {tex[Color].view, tex[Motion].view};
    list->OMSetRenderTargets(2, colors, FALSE, &tex[Depth].view);
    list->ClearDepthStencilView(tex[Depth].view, D3D12_CLEAR_FLAG_DEPTH, 1, 0, 0, nullptr);
    list->SetPipelineState(trace ? traced.Get() : paint.Get());
    geometry(landscape, groundCount, false, false);
    geometry(frame.actors, count, true, history);
    list->SetPipelineState(sky.Get());
    list->DrawInstanced(3, 1, 0, 0);
    list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    Target full = Color;
    if (scaling) {
        for (auto i : {Color, Motion, Depth})
            tex[i].use(computeRead);
        tex[Upscaled].use(writeUAV);
        if (dlss.evaluate(tex[Color].r.Get(), tex[Depth].r.Get(), tex[Motion].r.Get(),
                          tex[Upscaled].r.Get(), constants.x, constants.y, cut)) {
            full = Upscaled;
            ++dlssFrames;
        } else {
            display.canDLSS = 0;
            fallbackNextFrame = true;
        }
        // NGX may replace the heaps, root signature and other graphics state.
        bindFrame(frame);
    }
    tex[full].use(psRead);
    const int w = display.width, h = display.height;
    viewport(w / 4, h / 4);
    glowPass(highlights, full, GlowA, 1.f / w, 1.f / h);
    glowPass(blur, GlowA, GlowB, 4.f / w, 0);
    glowPass(blur, GlowB, GlowA, 0, 4.f / h);
    viewport(w, h);
    list->SetPipelineState(post.Get());
    list->SetGraphicsRootDescriptorTable(ColorSRV, gpu(full));
    list->SetGraphicsRootDescriptorTable(GlowSRV, gpu(GlowA));
    list->OMSetRenderTargets(1, &output, FALSE, nullptr);
    list->DrawInstanced(3, 1, 0, 0);
    ++sceneFrames;
    if (trace)
        ++tracedFrames;
    // D3D11On12 acquires the back buffer as RENDER_TARGET and releases as PRESENT.
    submit();
}
