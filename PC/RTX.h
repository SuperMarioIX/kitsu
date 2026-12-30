#pragma once
#include "Common.h"

// NGX resources belong to the same adapter and command queue as the game.
// Feature creation, replacement and destruction only occur at idle boundaries.
struct SuperResolution {
    NVSDK_NGX_Parameter *parameters = nullptr;
    NVSDK_NGX_Handle *feature = nullptr;
    bool initialized = false;
    bool success(NVSDK_NGX_Result result, const char *stage) {
        if (NVSDK_NGX_SUCCEED(result))
            return true;
        fprintf(stderr, "DLSS %s failed (0x%08x). Using native rendering.\n", stage, (unsigned)result);
        return false;
    }
    void init() {
        initialized = success(NVSDK_NGX_D3D12_Init_with_ProjectID("2799c82f-f854-4109-aa6b-7771ef7f2551",
                                                                  NVSDK_NGX_ENGINE_TYPE_CUSTOM, "11.7.0",
                                                                  dataPath.c_str(), device.Get()),
                              "initialization");
        if (!initialized ||
            !success(NVSDK_NGX_D3D12_GetCapabilityParameters(&parameters), "capabilities"))
            return;
        int available = 0;
        display.canDLSS =
            NVSDK_NGX_SUCCEED(parameters->Get(NVSDK_NGX_Parameter_SuperSampling_Available, &available)) &&
            available != 0;
    }
    void release() {
        if (feature)
            NVSDK_NGX_D3D12_ReleaseFeature(feature);
        feature = nullptr;
        display.dlss = 0;
        display.rw = display.width;
        display.rh = display.height;
    }
    void close() {
        release();
        if (parameters)
            NVSDK_NGX_D3D12_DestroyParameters(parameters);
        if (initialized)
            NVSDK_NGX_D3D12_Shutdown1(device.Get());
    }
    void select(int mode) {
        release();
        if (!display.canDLSS || mode <= 0 || mode > 3)
            return;
        const auto preset = mode == 1   ? NVSDK_NGX_PerfQuality_Value_MaxQuality
                            : mode == 2 ? NVSDK_NGX_PerfQuality_Value_Balanced
                                        : NVSDK_NGX_PerfQuality_Value_MaxPerf;
        UINT w = 0, h = 0, maxW = 0, maxH = 0, minW = 0, minH = 0;
        float sharpness = 0;
        UINT outW = display.width, outH = display.height;
        if (!success(NGX_DLSS_GET_OPTIMAL_SETTINGS(parameters, outW, outH, preset, &w, &h, &maxW, &maxH,
                                                   &minW, &minH, &sharpness),
                     "optimal settings") ||
            !w || !h || w > outW || h > outH) {
            display.canDLSS = 0;
            return;
        }
        NVSDK_NGX_DLSS_Create_Params p{};
        p.Feature.InWidth = w;
        p.Feature.InHeight = h;
        p.Feature.InTargetWidth = outW;
        p.Feature.InTargetHeight = outH;
        p.Feature.InPerfQualityValue = preset;
        p.InFeatureCreateFlags = NVSDK_NGX_DLSS_Feature_Flags_IsHDR |
                                 NVSDK_NGX_DLSS_Feature_Flags_MVLowRes |
                                 NVSDK_NGX_DLSS_Feature_Flags_AutoExposure;
        beginCommands();
        auto result = NGX_D3D12_CREATE_DLSS_EXT(list.Get(), 1, 1, &feature, parameters, &p);
        submit();
        idle();
        if (!success(result, "feature creation") || !feature) {
            release();
            display.canDLSS = 0;
            return;
        }
        display.rw = w;
        display.rh = h;
        display.dlss = mode;
    }
    bool evaluate(ID3D12Resource *color, ID3D12Resource *depth, ID3D12Resource *motion,
                  ID3D12Resource *output, float dx, float dy, bool reset) {
        NVSDK_NGX_D3D12_DLSS_Eval_Params p{};
        p.Feature.pInColor = color;
        p.Feature.pInOutput = output;
        p.pInDepth = depth;
        p.pInMotionVectors = motion;
        p.InJitterOffsetX = dx;
        p.InJitterOffsetY = dy;
        p.InMVScaleX = p.InMVScaleY = 1;
        p.InReset = reset;
        p.InRenderSubrectDimensions.Width = display.rw;
        p.InRenderSubrectDimensions.Height = display.rh;
        return success(NGX_D3D12_EVALUATE_DLSS_EXT(list.Get(), feature, parameters, &p), "evaluation");
    }
} dlss;

Resource landscape, blas, tlas;
UINT groundCount = 0;
void uavBarrier(ID3D12Resource *r) {
    D3D12_RESOURCE_BARRIER b{};
    b.Type = D3D12_RESOURCE_BARRIER_TYPE_UAV;
    b.UAV.pResource = r;
    list->ResourceBarrier(1, &b);
}
struct Structure {
    D3D12_BUILD_RAYTRACING_ACCELERATION_STRUCTURE_DESC desc{};
    UINT64 scratchSize = 0;
    void allocate(Resource &target) {
        D3D12_RAYTRACING_ACCELERATION_STRUCTURE_PREBUILD_INFO info{};
        device->GetRaytracingAccelerationStructurePrebuildInfo(&desc.Inputs, &info);
        if (!info.ResultDataMaxSizeInBytes)
            throw runtime_error("Invalid ray tracing geometry");
        target = buffer(info.ResultDataMaxSizeInBytes, D3D12_HEAP_TYPE_DEFAULT,
                        D3D12_RESOURCE_STATE_RAYTRACING_ACCELERATION_STRUCTURE,
                        D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS);
        desc.DestAccelerationStructureData = target->GetGPUVirtualAddress();
        scratchSize = info.ScratchDataSizeInBytes;
    }
    void build(Resource &scratch, Resource &target) {
        desc.ScratchAccelerationStructureData = scratch->GetGPUVirtualAddress();
        list->BuildRaytracingAccelerationStructure(&desc, 0, nullptr);
        uavBarrier(target.Get());
    }
};
// The static triangles already contain the exact world and mountain displacement.
// Rebuild once per island/detail change, never in the normal frame loop.
void buildWorldAS() {
    tlas.Reset();
    blas.Reset();
    if (!display.rt || !groundCount)
        return;
    D3D12_RAYTRACING_GEOMETRY_DESC geo{};
    geo.Type = D3D12_RAYTRACING_GEOMETRY_TYPE_TRIANGLES;
    geo.Flags = D3D12_RAYTRACING_GEOMETRY_FLAG_OPAQUE;
    geo.Triangles.VertexBuffer = {landscape->GetGPUVirtualAddress(), 32};
    geo.Triangles.VertexCount = groundCount;
    geo.Triangles.VertexFormat = DXGI_FORMAT_R32G32B32_FLOAT;
    Structure bottom, top;
    auto &b = bottom.desc.Inputs;
    b.Type = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL;
    b.Flags = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_BUILD_FLAG_PREFER_FAST_TRACE;
    b.NumDescs = 1;
    b.DescsLayout = D3D12_ELEMENTS_LAYOUT_ARRAY;
    b.pGeometryDescs = &geo;
    auto &t = top.desc.Inputs;
    t.Type = D3D12_RAYTRACING_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL;
    t.Flags = b.Flags;
    t.NumDescs = 1;
    t.DescsLayout = D3D12_ELEMENTS_LAYOUT_ARRAY;
    Resource instances, scratch;
    try {
        bottom.allocate(blas);
        D3D12_RAYTRACING_INSTANCE_DESC instance{};
        instance.Transform[0][0] = instance.Transform[1][1] = instance.Transform[2][2] = 1;
        instance.InstanceMask = 255;
        instance.AccelerationStructure = blas->GetGPUVirtualAddress();
        upload(instances, &instance, sizeof instance);
        t.InstanceDescs = instances->GetGPUVirtualAddress();
        top.allocate(tlas);
        scratch =
            buffer(max(bottom.scratchSize, top.scratchSize), D3D12_HEAP_TYPE_DEFAULT,
                   D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS);
    } catch (const exception &e) {
        fprintf(stderr, "Ray tracing disabled. %s\n", e.what());
        tlas.Reset();
        blas.Reset();
        display.rt = display.canRT = 0;
        return;
    }
    beginCommands();
    bottom.build(scratch, blas);
    uavBarrier(scratch.Get());
    top.build(scratch, tlas);
    submit();
    idle();
}
void setWorld(const void *src, UINT count) {
    idle();
    tlas.Reset();
    blas.Reset();
    landscape.Reset();
    groundCount = count;
    if (!count)
        return;
    {
        const UINT64 bytes = UINT64(count) * 32;
        Resource staging;
        upload(staging, src, bytes);
        landscape = buffer(bytes, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_STATE_COPY_DEST);
        beginCommands();
        list->CopyBufferRegion(landscape.Get(), 0, staging.Get(), 0, bytes);
        transition(landscape.Get(), D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_GENERIC_READ);
        submit();
        idle();
    }
    buildWorldAS();
}
