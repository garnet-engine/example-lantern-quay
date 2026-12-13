cbuffer QuayPoolParameters_std140 : register(b9, space0)
{
    float parameters_time : packoffset(c0);
};


static float3 input_worldPosition;
static float4 entryPointParam_quayPoolFragment;

struct SPIRV_Cross_Input
{
    float3 input_worldPosition : TEXCOORD0;
    float3 garnet_link1 : TEXCOORD1;
    float2 garnet_link2 : TEXCOORD2;
    float4 garnet_link3 : TEXCOORD3;
    float3 garnet_link4 : TEXCOORD4;
    float2 garnet_link5 : TEXCOORD5;
    float2 garnet_link6 : TEXCOORD6;
    float2 garnet_link7 : TEXCOORD7;
    float4 garnet_link8 : TEXCOORD8;
    float4 garnet_link9 : TEXCOORD9;
    float4 garnet_link10 : TEXCOORD10;
    float4 garnet_link_position : SV_Position;
};

struct SPIRV_Cross_Output
{
    float4 entryPointParam_quayPoolFragment : SV_Target0;
};

void frag_main()
{
    entryPointParam_quayPoolFragment = float4(float3(0.0130000002682209014892578125f, 0.085000000894069671630859375f, 0.108000002801418304443359375f) + (float3(0.0579999983310699462890625f, 0.319999992847442626953125f, 0.439999997615814208984375f) * ((pow(1.0f - abs(sin((dot(input_worldPosition.xz, float2(5.69999980926513671875f, 4.0f)) + (1.0499999523162841796875f * parameters_time)) + (0.85000002384185791015625f * sin((input_worldPosition.z * 3.7999999523162841796875f) - (0.89999997615814208984375f * parameters_time)))) * sin(dot(input_worldPosition.xz, float2(-4.19999980926513671875f, 7.400000095367431640625f)) - (0.819999992847442626953125f * parameters_time))), 6.0f) * 0.17000000178813934326171875f) + (0.660000026226043701171875f * exp((-1.2200000286102294921875f) * length(input_worldPosition.xz - float2(4.0f, -2.900000095367431640625f)))))), 1.0f);
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    input_worldPosition = stage_input.input_worldPosition;
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output.entryPointParam_quayPoolFragment = entryPointParam_quayPoolFragment;
    return stage_output;
}
