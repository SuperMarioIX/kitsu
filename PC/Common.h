#pragma once
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <windowsx.h>
#include <wrl/client.h>
#include <d3d12.h>
#include <d3d11on12.h>
#include <dxgi1_6.h>
#include <d2d1_1.h>
#include <dwrite_1.h>
#include <xaudio2.h>
#include <nvsdk_ngx_helpers.h>
#include <nvsdk_ngx_helpers_d3d.h>
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <deque>
#include <fstream>
#include <stdexcept>
#include <string>
#include <vector>
#include "Native.h"

using Microsoft::WRL::ComPtr;
using namespace std;
using Resource = ComPtr<ID3D12Resource>;
using Clock = chrono::steady_clock;
constexpr int frames = 2;
constexpr auto windowFormat = DXGI_FORMAT_B8G8R8A8_UNORM;
constexpr auto hdr = DXGI_FORMAT_R16G16B16A16_FLOAT;
constexpr auto velocity = DXGI_FORMAT_R16G16_FLOAT;
constexpr auto depthFormat = DXGI_FORMAT_D32_FLOAT;
constexpr int shadowSize = 2048;
KDisplay display{};
HWND windowHandle{};
string lastError, adapterName;
wstring dataPath;
void check(HRESULT hr, const char *what) {
    if (FAILED(hr)) {
        char code[40];
        snprintf(code, sizeof code, " (0x%08lx)", (unsigned long)hr);
        throw runtime_error(string(what) + code);
    }
}
#define HR(x) check((x), #x)
wstring wide(const char *s) {
    int n = MultiByteToWideChar(CP_UTF8, 0, s, -1, nullptr, 0);
    wstring out(n, 0);
    if (n) {
        MultiByteToWideChar(CP_UTF8, 0, s, -1, out.data(), n);
        out.pop_back();
    }
    return out;
}
vector<char> readFile(const string &file) {
    ifstream in("Data/" + file, ios::binary | ios::ate);
    if (!in || in.tellg() <= 0)
        throw runtime_error("Missing Data/" + file);
    vector<char> data(static_cast<size_t>(in.tellg()));
    in.seekg(0);
    if (!in.read(data.data(), data.size()))
        throw runtime_error("Incomplete Data/" + file);
    return data;
}

ComPtr<ID3D12Device5> device;
ComPtr<ID3D12CommandQueue> queue12;
ComPtr<ID3D12GraphicsCommandList4> list;
ComPtr<IDXGISwapChain3> swapchain;
Resource back[frames];
unsigned current = 0;
ComPtr<ID3D12Fence> fence;
HANDLE completed{};
UINT64 submitted = 0;
struct Frame {
    ComPtr<ID3D12CommandAllocator> allocator;
    Resource constants, actors, previous;
    UINT64 done = 0;
} ringBuffer[frames];

void waitFor(UINT64 value) {
    if (fence->GetCompletedValue() >= value)
        return;
    HR(fence->SetEventOnCompletion(value, completed));
    if (WaitForSingleObject(completed, 30000) != WAIT_OBJECT_0)
        throw runtime_error("Timed out waiting for graphics device");
}
void idle() {
    HR(queue12->Signal(fence.Get(), ++submitted));
    waitFor(submitted);
}
void beginCommands() {
    current = swapchain->GetCurrentBackBufferIndex();
    Frame &f = ringBuffer[current];
    waitFor(f.done);
    HR(f.allocator->Reset());
    HR(list->Reset(f.allocator.Get(), nullptr));
}
void submit() {
    HR(list->Close());
    ID3D12CommandList *commands[] = {list.Get()};
    queue12->ExecuteCommandLists(1, commands);
}
void transition(ID3D12Resource *r, D3D12_RESOURCE_STATES before, D3D12_RESOURCE_STATES after) {
    if (before == after)
        return;
    D3D12_RESOURCE_BARRIER b{};
    b.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
    b.Transition = {r, D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES, before, after};
    list->ResourceBarrier(1, &b);
}
Resource buffer(UINT64 bytes, D3D12_HEAP_TYPE heap = D3D12_HEAP_TYPE_UPLOAD,
                D3D12_RESOURCE_STATES state = D3D12_RESOURCE_STATE_GENERIC_READ,
                D3D12_RESOURCE_FLAGS flags = D3D12_RESOURCE_FLAG_NONE) {
    D3D12_HEAP_PROPERTIES p{};
    p.Type = heap;
    p.CreationNodeMask = p.VisibleNodeMask = 1;
    D3D12_RESOURCE_DESC d{};
    d.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
    d.Width = bytes;
    d.Height = d.DepthOrArraySize = d.MipLevels = 1;
    d.SampleDesc.Count = 1;
    d.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
    d.Flags = flags;
    Resource r;
    HR(device->CreateCommittedResource(&p, D3D12_HEAP_FLAG_NONE, &d, state, nullptr, IID_PPV_ARGS(&r)));
    return r;
}
void upload(Resource &r, const void *src, size_t bytes) {
    if (!r || r->GetDesc().Width < bytes)
        r = buffer((bytes + 65535) & ~size_t(65535));
    void *dst = nullptr;
    D3D12_RANGE read{0, 0};
    HR(r->Map(0, &read, &dst));
    memcpy(dst, src, bytes);
    r->Unmap(0, nullptr);
}

void initDevice() {
    ComPtr<IDXGIFactory6> factory;
    HR(CreateDXGIFactory2(0, IID_PPV_ARGS(&factory)));
    DXGI_ADAPTER_DESC1 desc{};
    for (UINT i = 0;; i++) {
        ComPtr<IDXGIAdapter1> a;
        if (FAILED(factory->EnumAdapterByGpuPreference(i, DXGI_GPU_PREFERENCE_HIGH_PERFORMANCE,
                                                       IID_PPV_ARGS(&a))))
            break;
        HR(a->GetDesc1(&desc));
        if (desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE)
            continue;
        if (SUCCEEDED(D3D12CreateDevice(a.Get(), D3D_FEATURE_LEVEL_12_0, IID_PPV_ARGS(&device))))
            break;
    }
    if (!device)
        throw runtime_error("DirectX 12 feature level 12_0 required");
    char utf[600]{};
    WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, utf, sizeof utf, nullptr, nullptr);
    adapterName = utf;
    D3D12_FEATURE_DATA_D3D12_OPTIONS5 options{};
    D3D12_FEATURE_DATA_SHADER_MODEL model{D3D_SHADER_MODEL_6_5};
    display.canRT =
        SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS5, &options, sizeof options)) &&
        options.RaytracingTier >= D3D12_RAYTRACING_TIER_1_1 &&
        SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_SHADER_MODEL, &model, sizeof model)) &&
        model.HighestShaderModel >= D3D_SHADER_MODEL_6_5;
    D3D12_COMMAND_QUEUE_DESC q{};
    HR(device->CreateCommandQueue(&q, IID_PPV_ARGS(&queue12)));
    DXGI_SWAP_CHAIN_DESC1 s{};
    s.Width = display.width;
    s.Height = display.height;
    s.SampleDesc.Count = 1;
    s.Format = windowFormat;
    s.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
    s.BufferCount = frames;
    s.SwapEffect = DXGI_SWAP_EFFECT_FLIP_DISCARD;
    ComPtr<IDXGISwapChain1> base;
    HR(factory->CreateSwapChainForHwnd(queue12.Get(), windowHandle, &s, nullptr, nullptr, &base));
    HR(base.As(&swapchain));
    HR(factory->MakeWindowAssociation(windowHandle, DXGI_MWA_NO_ALT_ENTER));
    for (int i = 0; i < frames; i++) {
        HR(swapchain->GetBuffer(i, IID_PPV_ARGS(&back[i])));
        HR(device->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT,
                                          IID_PPV_ARGS(&ringBuffer[i].allocator)));
    }
    HR(device->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, ringBuffer[0].allocator.Get(),
                                 nullptr, IID_PPV_ARGS(&list)));
    HR(list->Close());
    HR(device->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&fence)));
    completed = CreateEventW(nullptr, FALSE, FALSE, nullptr);
    if (!completed)
        throw runtime_error("Could not create GPU fence event");
}
