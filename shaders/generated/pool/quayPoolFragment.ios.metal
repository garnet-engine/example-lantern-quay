#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct QuayPoolParameters_std140
{
    float time;
};

struct quayPoolFragment_out
{
    float4 entryPointParam_quayPoolFragment [[color(0)]];
};

struct quayPoolFragment_in
{
    float3 input_worldPosition [[user(locn0)]];
};

fragment quayPoolFragment_out quayPoolFragment(quayPoolFragment_in in [[stage_in]], constant QuayPoolParameters_std140& parameters [[buffer(9)]])
{
    quayPoolFragment_out out = {};
    out.entryPointParam_quayPoolFragment = float4(float3(0.0130000002682209014892578125, 0.085000000894069671630859375, 0.108000002801418304443359375) + (float3(0.0579999983310699462890625, 0.319999992847442626953125, 0.439999997615814208984375) * ((powr(1.0 - abs(sin((dot(in.input_worldPosition.xz, float2(5.69999980926513671875, 4.0)) + (1.0499999523162841796875 * parameters.time)) + (0.85000002384185791015625 * sin((in.input_worldPosition.z * 3.7999999523162841796875) - (0.89999997615814208984375 * parameters.time)))) * sin(dot(in.input_worldPosition.xz, float2(-4.19999980926513671875, 7.400000095367431640625)) - (0.819999992847442626953125 * parameters.time))), 6.0) * 0.17000000178813934326171875) + (0.660000026226043701171875 * exp((-1.2200000286102294921875) * length(in.input_worldPosition.xz - float2(4.0, -2.900000095367431640625)))))), 1.0);
    return out;
}

