cbuffer QuayWaterParameters_std140 : register(b9, space0)
{
    float parameters_time : packoffset(c0);
    float parameters_night : packoffset(c0.y);
    float parameters_yaw : packoffset(c0.z);
    float parameters_pitch : packoffset(c0.w);
};


static float3 input_worldPosition;
static float4 entryPointParam_quayWaterFragment;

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
    float4 entryPointParam_quayWaterFragment : SV_Target0;
};

void frag_main()
{
    float _922 = sin((dot(input_worldPosition.xz, float2(3.900000095367431640625f, 5.69999980926513671875f)) + (1.35000002384185791015625f * parameters_time)) + sin((1.25f * input_worldPosition.x) - (0.699999988079071044921875f * parameters_time)));
    float _932 = sin((dot(input_worldPosition.xz, float2(-1.7999999523162841796875f, 11.0f)) - (1.60000002384185791015625f * parameters_time)) + (1.17999994754791259765625f * sin(dot(input_worldPosition.xz, float2(1.309999942779541015625f, 0.88999998569488525390625f)) + (0.2700000107288360595703125f * parameters_time))));
    float _936 = sin(dot(input_worldPosition.xz, float2(9.6000003814697265625f, -4.19999980926513671875f)) + (1.10000002384185791015625f * parameters_time));
    float3 _944 = normalize(float3((0.119999997317790985107421875f * _922) + (0.039999999105930328369140625f * _936), 1.0f, (0.20000000298023223876953125f * _932) + (0.0599999986588954925537109375f * _936)));
    float _946 = cos(parameters_pitch);
    float3 _951 = float3(sin(parameters_yaw) * _946, sin(parameters_pitch), cos(parameters_yaw) * _946);
    float _973 = smoothstep(0.7599999904632568359375f, 0.9900000095367431640625f, ((_922 * 0.62000000476837158203125f) + (_932 * 0.2700000107288360595703125f)) + (_936 * 0.1500000059604644775390625f));
    float _1018;
    do
    {
        if (input_worldPosition.z < (-37.0f))
        {
            _1018 = length(input_worldPosition.xz - float2(clamp(input_worldPosition.x, -22.0f, -16.0f), -37.0f));
            break;
        }
        if (input_worldPosition.z <= (-36.810001373291015625f))
        {
            float _1034 = (input_worldPosition.z - (-37.0f)) * 5.26319599151611328125f;
            _1018 = min(abs(input_worldPosition.x - lerp(-22.0f, -22.7600002288818359375f, _1034)) * 0.2425338923931121826171875f, abs(input_worldPosition.x - lerp(-16.0f, -15.2399997711181640625f, _1034)) * 0.2425338923931121826171875f);
            break;
        }
        if (input_worldPosition.z <= (-36.189998626708984375f))
        {
            float _1049 = (input_worldPosition.z - (-36.810001373291015625f)) * 1.61289608478546142578125f;
            _1018 = min(abs(input_worldPosition.x - lerp(-22.7600002288818359375f, -25.2399997711181640625f, _1049)) * 0.24253667891025543212890625f, abs(input_worldPosition.x - lerp(-15.2399997711181640625f, -12.7600002288818359375f, _1049)) * 0.24253667891025543212890625f);
            break;
        }
        if (input_worldPosition.z <= (-35.240001678466796875f))
        {
            float _1064 = (input_worldPosition.z - (-36.189998626708984375f)) * 1.0526349544525146484375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-25.2399997711181640625f, -26.56999969482421875f, _1064)) * 0.58123695850372314453125f, abs(input_worldPosition.x - lerp(-12.7600002288818359375f, -10.85999965667724609375f, _1064)) * 0.44721233844757080078125f);
            break;
        }
        if (input_worldPosition.z <= (-32.759998321533203125f))
        {
            float _1079 = (input_worldPosition.z - (-35.240001678466796875f)) * 0.4032252728939056396484375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-26.56999969482421875f, -28.43000030517578125f, _1079)) * 0.800000250339508056640625f, abs(input_worldPosition.x - lerp(-10.85999965667724609375f, -7.139999866485595703125f, _1079)) * 0.55470073223114013671875f);
            break;
        }
        if (input_worldPosition.z <= (-31.2399997711181640625f))
        {
            float _1094 = (input_worldPosition.z - (-32.759998321533203125f)) * 0.657895386219024658203125f;
            _1018 = min(abs(input_worldPosition.x - lerp(-28.43000030517578125f, -28.8099994659423828125f, _1094)) * 0.970142543315887451171875f, abs(input_worldPosition.x - lerp(-7.139999866485595703125f, -5.61999988555908203125f, _1094)) * 0.707106411457061767578125f);
            break;
        }
        if (input_worldPosition.z <= (-28.7600002288818359375f))
        {
            float _1109 = (input_worldPosition.z - (-31.2399997711181640625f)) * 0.4032258689403533935546875f;
            _1018 = min(abs(input_worldPosition.x - lerp(-28.8099994659423828125f, -28.1900005340576171875f, _1109)) * 0.9701426029205322265625f, abs(input_worldPosition.x - lerp(-5.61999988555908203125f, -4.38000011444091796875f, _1109)) * 0.894427120685577392578125f);
            break;
        }
        if (input_worldPosition.z <= (-27.43000030517578125f))
        {
            float _1124 = (input_worldPosition.z - (-28.7600002288818359375f)) * 0.751879751682281494140625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-28.1900005340576171875f, -27.6200008392333984375f, _1124)) * 0.919145107269287109375f, abs(input_worldPosition.x - lerp(-4.38000011444091796875f, -3.4300000667572021484375f, _1124)) * 0.81373345851898193359375f);
            break;
        }
        if (input_worldPosition.z <= (-25.56999969482421875f))
        {
            float _1139 = (input_worldPosition.z - (-27.43000030517578125f)) * 0.53763425350189208984375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-27.6200008392333984375f, -26.3799991607666015625f, _1139)) * 0.83204996585845947265625f, abs(input_worldPosition.x - lerp(-3.4300000667572021484375f, -1.5699999332427978515625f, _1139)) * 0.7071068286895751953125f);
            break;
        }
        if (input_worldPosition.z <= (-24.2399997711181640625f))
        {
            float _1154 = (input_worldPosition.z - (-25.56999969482421875f)) * 0.751879751682281494140625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-26.3799991607666015625f, -25.43000030517578125f, _1154)) * 0.813733756542205810546875f, abs(input_worldPosition.x - lerp(-1.5699999332427978515625f, 1.31799983978271484375f, _1154)) * 0.418300151824951171875f);
            break;
        }
        if (input_worldPosition.z <= (-21.7600002288818359375f))
        {
            float _1169 = (input_worldPosition.z - (-24.2399997711181640625f)) * 0.4032258689403533935546875f;
            _1018 = min(abs(input_worldPosition.x - lerp(-25.43000030517578125f, -23.56999969482421875f, _1169)) * 0.79999983310699462890625f, abs(input_worldPosition.x - lerp(1.31799983978271484375f, 8.881999969482421875f, _1169)) * 0.311550617218017578125f);
            break;
        }
        if (input_worldPosition.z <= (-20.5249996185302734375f))
        {
            float _1184 = (input_worldPosition.z - (-21.7600002288818359375f)) * 0.80971622467041015625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-23.56999969482421875f, -22.8099994659423828125f, _1184)) * 0.851658344268798828125f, abs(input_worldPosition.x - lerp(8.881999969482421875f, 11.7889995574951171875f, _1184)) * 0.3910134732723236083984375f);
            break;
        }
        if (input_worldPosition.z <= (-18.9750003814697265625f))
        {
            float _1199 = (input_worldPosition.z - (-20.5249996185302734375f)) * 0.64516162872314453125f;
            _1018 = min(abs(input_worldPosition.x - lerp(-22.8099994659423828125f, -22.1900005340576171875f, _1199)) * 0.928476870059967041015625f, abs(input_worldPosition.x - lerp(11.7889995574951171875f, 13.7110004425048828125f, _1199)) * 0.6277520656585693359375f);
            break;
        }
        if (input_worldPosition.z <= (-17.645000457763671875f))
        {
            float _1214 = (input_worldPosition.z - (-18.9750003814697265625f)) * 0.751879751682281494140625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-22.1900005340576171875f, -21.6200008392333984375f, _1214)) * 0.919145107269287109375f, abs(input_worldPosition.x - lerp(13.7110004425048828125f, 14.50899982452392578125f, _1214)) * 0.857493102550506591796875f);
            break;
        }
        if (input_worldPosition.z <= (-14.854999542236328125f))
        {
            float _1229 = (input_worldPosition.z - (-17.645000457763671875f)) * 0.358422815799713134765625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-21.6200008392333984375f, -20.3799991607666015625f, _1229)) * 0.913811385631561279296875f, abs(input_worldPosition.x - lerp(14.50899982452392578125f, 15.1909999847412109375f, _1229)) * 0.971399009227752685546875f);
            break;
        }
        if (input_worldPosition.z <= (-13.2399997711181640625f))
        {
            float _1244 = (input_worldPosition.z - (-14.854999542236328125f)) * 0.619195163249969482421875f;
            _1018 = min(abs(input_worldPosition.x - lerp(-20.3799991607666015625f, -19.8099994659423828125f, _1244)) * 0.94299042224884033203125f, abs(input_worldPosition.x - lerp(15.1909999847412109375f, 15.3239994049072265625f, _1244)) * 0.99662625789642333984375f);
            break;
        }
        if (input_worldPosition.z <= (-10.7600002288818359375f))
        {
            float _1259 = (input_worldPosition.z - (-13.2399997711181640625f)) * 0.4032258689403533935546875f;
            _1018 = min(abs(input_worldPosition.x - lerp(-19.8099994659423828125f, -19.1900005340576171875f, _1259)) * 0.9701426029205322265625f, abs(input_worldPosition.x - lerp(15.3239994049072265625f, 15.076000213623046875f, _1259)) * 0.99503719806671142578125f);
            break;
        }
        if (input_worldPosition.z <= (-9.43000030517578125f))
        {
            float _1274 = (input_worldPosition.z - (-10.7600002288818359375f)) * 0.751879751682281494140625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-19.1900005340576171875f, -18.8099994659423828125f, _1274)) * 0.961523711681365966796875f, abs(input_worldPosition.x - lerp(15.076000213623046875f, 14.33500003814697265625f, _1274)) * 0.87356793880462646484375f);
            break;
        }
        if (input_worldPosition.z <= (-7.56999969482421875f))
        {
            float _1289 = (input_worldPosition.z - (-9.43000030517578125f)) * 0.53763425350189208984375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-18.8099994659423828125f, -18.1900005340576171875f, _1289)) * 0.9486835002899169921875f, abs(input_worldPosition.x - lerp(14.33500003814697265625f, 12.16499996185302734375f, _1289)) * 0.65079152584075927734375f);
            break;
        }
        if (input_worldPosition.z <= (-6.2399997711181640625f))
        {
            float _1304 = (input_worldPosition.z - (-7.56999969482421875f)) * 0.751879751682281494140625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-18.1900005340576171875f, -17.8099994659423828125f, _1304)) * 0.961523711681365966796875f, abs(input_worldPosition.x - lerp(12.16499996185302734375f, 11.00599956512451171875f, _1304)) * 0.753909409046173095703125f);
            break;
        }
        if (input_worldPosition.z <= (-3.7599999904632568359375f))
        {
            float _1319 = (input_worldPosition.z - (-6.2399997711181640625f)) * 0.403225839138031005859375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-17.8099994659423828125f, -17.1900005340576171875f, _1319)) * 0.9701426029205322265625f, abs(input_worldPosition.x - lerp(11.00599956512451171875f, 9.3939990997314453125f, _1319)) * 0.8384435176849365234375f);
            break;
        }
        if (input_worldPosition.z <= (-1.6700000762939453125f))
        {
            float _1334 = (input_worldPosition.z - (-3.7599999904632568359375f)) * 0.4784689247608184814453125f;
            _1018 = min(abs(input_worldPosition.x - lerp(-17.1900005340576171875f, -17.0f, _1334)) * 0.995893180370330810546875f, abs(input_worldPosition.x - lerp(9.3939990997314453125f, 8.8999996185302734375f, _1334)) * 0.973184645175933837890625f);
            break;
        }
        if (input_worldPosition.z <= 2.6700000762939453125f)
        {
            float _1349 = (input_worldPosition.z - (-1.6700000762939453125f)) * 0.23041473329067230224609375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-17.0f, -17.0f, _1349)), abs(input_worldPosition.x - lerp(8.8999996185302734375f, 8.8999996185302734375f, _1349)));
            break;
        }
        if (input_worldPosition.z <= 4.570000171661376953125f)
        {
            float _1362 = (input_worldPosition.z - 2.6700000762939453125f) * 0.526315748691558837890625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-17.0f, -16.6770000457763671875f, _1362)) * 0.9858558177947998046875f, abs(input_worldPosition.x - lerp(8.8999996185302734375f, 8.8239994049072265625f, _1362)) * 0.999200999736785888671875f);
            break;
        }
        if (input_worldPosition.z <= 6.43000030517578125f)
        {
            float _1377 = (input_worldPosition.z - 4.570000171661376953125f) * 0.537634372711181640625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-16.6770000457763671875f, -15.62300014495849609375f, _1377)) * 0.870022237300872802734375f, abs(input_worldPosition.x - lerp(8.8239994049072265625f, 8.576000213623046875f, _1377)) * 0.991227924823760986328125f);
            break;
        }
        if (input_worldPosition.z <= 7.38000011444091796875f)
        {
            float _1392 = (input_worldPosition.z - 6.43000030517578125f) * 1.05263173580169677734375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-15.62300014495849609375f, -14.25500011444091796875f, _1392)) * 0.5703957080841064453125f, abs(input_worldPosition.x - lerp(8.576000213623046875f, 8.13899993896484375f, _1392)) * 0.90849030017852783203125f);
            break;
        }
        if (input_worldPosition.z <= 8.61999988555908203125f)
        {
            float _1407 = (input_worldPosition.z - 7.38000011444091796875f) * 0.806451737880706787109375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-14.25500011444091796875f, -10.84500026702880859375f, _1407)) * 0.3417430222034454345703125f, abs(input_worldPosition.x - lerp(8.13899993896484375f, 6.960999965667724609375f, _1407)) * 0.724999368190765380859375f);
            break;
        }
        if (input_worldPosition.z <= 9.18999958038330078125f)
        {
            float _1422 = (input_worldPosition.z - 8.61999988555908203125f) * 1.75438690185546875f;
            _1018 = min(abs(input_worldPosition.x - lerp(-10.84500026702880859375f, -8.54600048065185546875f, _1422)) * 0.2406476438045501708984375f, abs(input_worldPosition.x - lerp(6.960999965667724609375f, 5.42199993133544921875f, _1422)) * 0.347314178943634033203125f);
            break;
        }
        if (input_worldPosition.z <= 9.81000041961669921875f)
        {
            float _1437 = (input_worldPosition.z - 9.18999958038330078125f) * 1.61290109157562255859375f;
            _1018 = min(abs(input_worldPosition.x - lerp(-8.54600048065185546875f, -4.453999996185302734375f, _1437)) * 0.14980556070804595947265625f, abs(input_worldPosition.x - lerp(5.42199993133544921875f, 1.57800006866455078125f, _1437)) * 0.15923266112804412841796875f);
            break;
        }
        if (input_worldPosition.z <= 10.0f)
        {
            float _1452 = (input_worldPosition.z - 9.81000041961669921875f) * 5.26316928863525390625f;
            _1018 = min(abs(input_worldPosition.x - lerp(-4.453999996185302734375f, -3.2000000476837158203125f, _1452)) * 0.1498050689697265625f, abs(input_worldPosition.x - lerp(1.57800006866455078125f, 0.4000000059604644775390625f, _1452)) * 0.15923209488391876220703125f);
            break;
        }
        _1018 = length(input_worldPosition.xz - float2(clamp(input_worldPosition.x, -3.2000000476837158203125f, 0.4000000059604644775390625f), 10.0f));
        break;
    } while(false);
    float3 _982 = parameters_night.xxx;
    float4 _894 = float4((lerp(lerp(float3(0.037000000476837158203125f, 0.1739999949932098388671875f, 0.20999999344348907470703125f), float3(0.008000000379979610443115234375f, 0.0280000008642673492431640625f, 0.0719999969005584716796875f), _982), lerp(float3(0.189999997615814208984375f, 0.310000002384185791015625f, 0.4099999964237213134765625f), float3(0.037000000476837158203125f, 0.076999999582767486572265625f, 0.17000000178813934326171875f), _982), (0.180000007152557373046875f + (0.660000026226043701171875f * pow(1.0f - max(dot(_944, _951), 0.0f), 3.0f))).xxx) + ((float3(0.75f, 0.519999980926513671875f, 0.310000002384185791015625f) * (pow(max(0.0f, dot(_944, normalize(_951 + normalize(float3(-0.550000011920928955078125f, 0.4600000083446502685546875f, 0.64999997615814208984375f))))), 39.0f) * (0.4799999892711639404296875f + (0.519999980926513671875f * smoothstep(-0.449999988079071044921875f, 0.800000011920928955078125f, _922 + (0.23999999463558197021484375f * _936)))))) * (0.60000002384185791015625f - (0.519999980926513671875f * parameters_night)))) + ((float3(0.1599999964237213134765625f, 0.2800000011920928955078125f, 0.2599999904632568359375f) * ((0.2800000011920928955078125f * _973) + (0.4199999868869781494140625f * (exp(_1018 * (-2.7000000476837158203125f)) * smoothstep(0.180000007152557373046875f, 0.85000002384185791015625f, _922 + (0.300000011920928955078125f * _932)))))) + (((float3(0.63999998569488525390625f, 0.2899999916553497314453125f, 0.05200000107288360595703125f) * (exp(abs(input_worldPosition.z - 1.7000000476837158203125f) * (-2.0f)) * exp(abs(input_worldPosition.x - 9.19999980926513671875f) * (-0.36000001430511474609375f)))) * parameters_night) * (0.2800000011920928955078125f + (0.699999988079071044921875f * _973)))), 1.0f);
    entryPointParam_quayWaterFragment = _894;
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    input_worldPosition = stage_input.input_worldPosition;
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output.entryPointParam_quayWaterFragment = entryPointParam_quayWaterFragment;
    return stage_output;
}
