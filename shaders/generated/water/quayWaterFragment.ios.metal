#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct QuayWaterParameters_std140
{
    float time;
    float night;
    float yaw;
    float pitch;
};

struct quayWaterFragment_out
{
    float4 entryPointParam_quayWaterFragment [[color(0)]];
};

struct quayWaterFragment_in
{
    float3 input_worldPosition [[user(locn0)]];
};

fragment quayWaterFragment_out quayWaterFragment(quayWaterFragment_in in [[stage_in]], constant QuayWaterParameters_std140& parameters [[buffer(9)]])
{
    quayWaterFragment_out out = {};
    float _922 = sin((dot(in.input_worldPosition.xz, float2(3.900000095367431640625, 5.69999980926513671875)) + (1.35000002384185791015625 * parameters.time)) + sin((1.25 * in.input_worldPosition.x) - (0.699999988079071044921875 * parameters.time)));
    float _932 = sin((dot(in.input_worldPosition.xz, float2(-1.7999999523162841796875, 11.0)) - (1.60000002384185791015625 * parameters.time)) + (1.17999994754791259765625 * sin(dot(in.input_worldPosition.xz, float2(1.309999942779541015625, 0.88999998569488525390625)) + (0.2700000107288360595703125 * parameters.time))));
    float _936 = sin(dot(in.input_worldPosition.xz, float2(9.6000003814697265625, -4.19999980926513671875)) + (1.10000002384185791015625 * parameters.time));
    float3 _944 = fast::normalize(float3((0.119999997317790985107421875 * _922) + (0.039999999105930328369140625 * _936), 1.0, (0.20000000298023223876953125 * _932) + (0.0599999986588954925537109375 * _936)));
    float _946 = cos(parameters.pitch);
    float3 _951 = float3(sin(parameters.yaw) * _946, sin(parameters.pitch), cos(parameters.yaw) * _946);
    float _973 = smoothstep(0.7599999904632568359375, 0.9900000095367431640625, ((_922 * 0.62000000476837158203125) + (_932 * 0.2700000107288360595703125)) + (_936 * 0.1500000059604644775390625));
    float _1018;
    do
    {
        if (in.input_worldPosition.z < (-37.0))
        {
            _1018 = length(in.input_worldPosition.xz - float2(fast::clamp(in.input_worldPosition.x, -22.0, -16.0), -37.0));
            break;
        }
        if (in.input_worldPosition.z <= (-36.810001373291015625))
        {
            float _1034 = (in.input_worldPosition.z - (-37.0)) * 5.26319599151611328125;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-22.0, -22.7600002288818359375, _1034)) * 0.2425338923931121826171875, abs(in.input_worldPosition.x - mix(-16.0, -15.2399997711181640625, _1034)) * 0.2425338923931121826171875);
            break;
        }
        if (in.input_worldPosition.z <= (-36.189998626708984375))
        {
            float _1049 = (in.input_worldPosition.z - (-36.810001373291015625)) * 1.61289608478546142578125;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-22.7600002288818359375, -25.2399997711181640625, _1049)) * 0.24253667891025543212890625, abs(in.input_worldPosition.x - mix(-15.2399997711181640625, -12.7600002288818359375, _1049)) * 0.24253667891025543212890625);
            break;
        }
        if (in.input_worldPosition.z <= (-35.240001678466796875))
        {
            float _1064 = (in.input_worldPosition.z - (-36.189998626708984375)) * 1.0526349544525146484375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-25.2399997711181640625, -26.56999969482421875, _1064)) * 0.58123695850372314453125, abs(in.input_worldPosition.x - mix(-12.7600002288818359375, -10.85999965667724609375, _1064)) * 0.44721233844757080078125);
            break;
        }
        if (in.input_worldPosition.z <= (-32.759998321533203125))
        {
            float _1079 = (in.input_worldPosition.z - (-35.240001678466796875)) * 0.4032252728939056396484375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-26.56999969482421875, -28.43000030517578125, _1079)) * 0.800000250339508056640625, abs(in.input_worldPosition.x - mix(-10.85999965667724609375, -7.139999866485595703125, _1079)) * 0.55470073223114013671875);
            break;
        }
        if (in.input_worldPosition.z <= (-31.2399997711181640625))
        {
            float _1094 = (in.input_worldPosition.z - (-32.759998321533203125)) * 0.657895386219024658203125;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-28.43000030517578125, -28.8099994659423828125, _1094)) * 0.970142543315887451171875, abs(in.input_worldPosition.x - mix(-7.139999866485595703125, -5.61999988555908203125, _1094)) * 0.707106411457061767578125);
            break;
        }
        if (in.input_worldPosition.z <= (-28.7600002288818359375))
        {
            float _1109 = (in.input_worldPosition.z - (-31.2399997711181640625)) * 0.4032258689403533935546875;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-28.8099994659423828125, -28.1900005340576171875, _1109)) * 0.9701426029205322265625, abs(in.input_worldPosition.x - mix(-5.61999988555908203125, -4.38000011444091796875, _1109)) * 0.894427120685577392578125);
            break;
        }
        if (in.input_worldPosition.z <= (-27.43000030517578125))
        {
            float _1124 = (in.input_worldPosition.z - (-28.7600002288818359375)) * 0.751879751682281494140625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-28.1900005340576171875, -27.6200008392333984375, _1124)) * 0.919145107269287109375, abs(in.input_worldPosition.x - mix(-4.38000011444091796875, -3.4300000667572021484375, _1124)) * 0.81373345851898193359375);
            break;
        }
        if (in.input_worldPosition.z <= (-25.56999969482421875))
        {
            float _1139 = (in.input_worldPosition.z - (-27.43000030517578125)) * 0.53763425350189208984375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-27.6200008392333984375, -26.3799991607666015625, _1139)) * 0.83204996585845947265625, abs(in.input_worldPosition.x - mix(-3.4300000667572021484375, -1.5699999332427978515625, _1139)) * 0.7071068286895751953125);
            break;
        }
        if (in.input_worldPosition.z <= (-24.2399997711181640625))
        {
            float _1154 = (in.input_worldPosition.z - (-25.56999969482421875)) * 0.751879751682281494140625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-26.3799991607666015625, -25.43000030517578125, _1154)) * 0.813733756542205810546875, abs(in.input_worldPosition.x - mix(-1.5699999332427978515625, 1.31799983978271484375, _1154)) * 0.418300151824951171875);
            break;
        }
        if (in.input_worldPosition.z <= (-21.7600002288818359375))
        {
            float _1169 = (in.input_worldPosition.z - (-24.2399997711181640625)) * 0.4032258689403533935546875;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-25.43000030517578125, -23.56999969482421875, _1169)) * 0.79999983310699462890625, abs(in.input_worldPosition.x - mix(1.31799983978271484375, 8.881999969482421875, _1169)) * 0.311550617218017578125);
            break;
        }
        if (in.input_worldPosition.z <= (-20.5249996185302734375))
        {
            float _1184 = (in.input_worldPosition.z - (-21.7600002288818359375)) * 0.80971622467041015625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-23.56999969482421875, -22.8099994659423828125, _1184)) * 0.851658344268798828125, abs(in.input_worldPosition.x - mix(8.881999969482421875, 11.7889995574951171875, _1184)) * 0.3910134732723236083984375);
            break;
        }
        if (in.input_worldPosition.z <= (-18.9750003814697265625))
        {
            float _1199 = (in.input_worldPosition.z - (-20.5249996185302734375)) * 0.64516162872314453125;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-22.8099994659423828125, -22.1900005340576171875, _1199)) * 0.928476870059967041015625, abs(in.input_worldPosition.x - mix(11.7889995574951171875, 13.7110004425048828125, _1199)) * 0.6277520656585693359375);
            break;
        }
        if (in.input_worldPosition.z <= (-17.645000457763671875))
        {
            float _1214 = (in.input_worldPosition.z - (-18.9750003814697265625)) * 0.751879751682281494140625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-22.1900005340576171875, -21.6200008392333984375, _1214)) * 0.919145107269287109375, abs(in.input_worldPosition.x - mix(13.7110004425048828125, 14.50899982452392578125, _1214)) * 0.857493102550506591796875);
            break;
        }
        if (in.input_worldPosition.z <= (-14.854999542236328125))
        {
            float _1229 = (in.input_worldPosition.z - (-17.645000457763671875)) * 0.358422815799713134765625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-21.6200008392333984375, -20.3799991607666015625, _1229)) * 0.913811385631561279296875, abs(in.input_worldPosition.x - mix(14.50899982452392578125, 15.1909999847412109375, _1229)) * 0.971399009227752685546875);
            break;
        }
        if (in.input_worldPosition.z <= (-13.2399997711181640625))
        {
            float _1244 = (in.input_worldPosition.z - (-14.854999542236328125)) * 0.619195163249969482421875;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-20.3799991607666015625, -19.8099994659423828125, _1244)) * 0.94299042224884033203125, abs(in.input_worldPosition.x - mix(15.1909999847412109375, 15.3239994049072265625, _1244)) * 0.99662625789642333984375);
            break;
        }
        if (in.input_worldPosition.z <= (-10.7600002288818359375))
        {
            float _1259 = (in.input_worldPosition.z - (-13.2399997711181640625)) * 0.4032258689403533935546875;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-19.8099994659423828125, -19.1900005340576171875, _1259)) * 0.9701426029205322265625, abs(in.input_worldPosition.x - mix(15.3239994049072265625, 15.076000213623046875, _1259)) * 0.99503719806671142578125);
            break;
        }
        if (in.input_worldPosition.z <= (-9.43000030517578125))
        {
            float _1274 = (in.input_worldPosition.z - (-10.7600002288818359375)) * 0.751879751682281494140625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-19.1900005340576171875, -18.8099994659423828125, _1274)) * 0.961523711681365966796875, abs(in.input_worldPosition.x - mix(15.076000213623046875, 14.33500003814697265625, _1274)) * 0.87356793880462646484375);
            break;
        }
        if (in.input_worldPosition.z <= (-7.56999969482421875))
        {
            float _1289 = (in.input_worldPosition.z - (-9.43000030517578125)) * 0.53763425350189208984375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-18.8099994659423828125, -18.1900005340576171875, _1289)) * 0.9486835002899169921875, abs(in.input_worldPosition.x - mix(14.33500003814697265625, 12.16499996185302734375, _1289)) * 0.65079152584075927734375);
            break;
        }
        if (in.input_worldPosition.z <= (-6.2399997711181640625))
        {
            float _1304 = (in.input_worldPosition.z - (-7.56999969482421875)) * 0.751879751682281494140625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-18.1900005340576171875, -17.8099994659423828125, _1304)) * 0.961523711681365966796875, abs(in.input_worldPosition.x - mix(12.16499996185302734375, 11.00599956512451171875, _1304)) * 0.753909409046173095703125);
            break;
        }
        if (in.input_worldPosition.z <= (-3.7599999904632568359375))
        {
            float _1319 = (in.input_worldPosition.z - (-6.2399997711181640625)) * 0.403225839138031005859375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-17.8099994659423828125, -17.1900005340576171875, _1319)) * 0.9701426029205322265625, abs(in.input_worldPosition.x - mix(11.00599956512451171875, 9.3939990997314453125, _1319)) * 0.8384435176849365234375);
            break;
        }
        if (in.input_worldPosition.z <= (-1.6700000762939453125))
        {
            float _1334 = (in.input_worldPosition.z - (-3.7599999904632568359375)) * 0.4784689247608184814453125;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-17.1900005340576171875, -17.0, _1334)) * 0.995893180370330810546875, abs(in.input_worldPosition.x - mix(9.3939990997314453125, 8.8999996185302734375, _1334)) * 0.973184645175933837890625);
            break;
        }
        if (in.input_worldPosition.z <= 2.6700000762939453125)
        {
            float _1349 = (in.input_worldPosition.z - (-1.6700000762939453125)) * 0.23041473329067230224609375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-17.0, -17.0, _1349)), abs(in.input_worldPosition.x - mix(8.8999996185302734375, 8.8999996185302734375, _1349)));
            break;
        }
        if (in.input_worldPosition.z <= 4.570000171661376953125)
        {
            float _1362 = (in.input_worldPosition.z - 2.6700000762939453125) * 0.526315748691558837890625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-17.0, -16.6770000457763671875, _1362)) * 0.9858558177947998046875, abs(in.input_worldPosition.x - mix(8.8999996185302734375, 8.8239994049072265625, _1362)) * 0.999200999736785888671875);
            break;
        }
        if (in.input_worldPosition.z <= 6.43000030517578125)
        {
            float _1377 = (in.input_worldPosition.z - 4.570000171661376953125) * 0.537634372711181640625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-16.6770000457763671875, -15.62300014495849609375, _1377)) * 0.870022237300872802734375, abs(in.input_worldPosition.x - mix(8.8239994049072265625, 8.576000213623046875, _1377)) * 0.991227924823760986328125);
            break;
        }
        if (in.input_worldPosition.z <= 7.38000011444091796875)
        {
            float _1392 = (in.input_worldPosition.z - 6.43000030517578125) * 1.05263173580169677734375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-15.62300014495849609375, -14.25500011444091796875, _1392)) * 0.5703957080841064453125, abs(in.input_worldPosition.x - mix(8.576000213623046875, 8.13899993896484375, _1392)) * 0.90849030017852783203125);
            break;
        }
        if (in.input_worldPosition.z <= 8.61999988555908203125)
        {
            float _1407 = (in.input_worldPosition.z - 7.38000011444091796875) * 0.806451737880706787109375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-14.25500011444091796875, -10.84500026702880859375, _1407)) * 0.3417430222034454345703125, abs(in.input_worldPosition.x - mix(8.13899993896484375, 6.960999965667724609375, _1407)) * 0.724999368190765380859375);
            break;
        }
        if (in.input_worldPosition.z <= 9.18999958038330078125)
        {
            float _1422 = (in.input_worldPosition.z - 8.61999988555908203125) * 1.75438690185546875;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-10.84500026702880859375, -8.54600048065185546875, _1422)) * 0.2406476438045501708984375, abs(in.input_worldPosition.x - mix(6.960999965667724609375, 5.42199993133544921875, _1422)) * 0.347314178943634033203125);
            break;
        }
        if (in.input_worldPosition.z <= 9.81000041961669921875)
        {
            float _1437 = (in.input_worldPosition.z - 9.18999958038330078125) * 1.61290109157562255859375;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-8.54600048065185546875, -4.453999996185302734375, _1437)) * 0.14980556070804595947265625, abs(in.input_worldPosition.x - mix(5.42199993133544921875, 1.57800006866455078125, _1437)) * 0.15923266112804412841796875);
            break;
        }
        if (in.input_worldPosition.z <= 10.0)
        {
            float _1452 = (in.input_worldPosition.z - 9.81000041961669921875) * 5.26316928863525390625;
            _1018 = precise::min(abs(in.input_worldPosition.x - mix(-4.453999996185302734375, -3.2000000476837158203125, _1452)) * 0.1498050689697265625, abs(in.input_worldPosition.x - mix(1.57800006866455078125, 0.4000000059604644775390625, _1452)) * 0.15923209488391876220703125);
            break;
        }
        _1018 = length(in.input_worldPosition.xz - float2(fast::clamp(in.input_worldPosition.x, -3.2000000476837158203125, 0.4000000059604644775390625), 10.0));
        break;
    } while(false);
    float3 _982 = float3(parameters.night);
    float4 _894 = float4((mix(mix(float3(0.037000000476837158203125, 0.1739999949932098388671875, 0.20999999344348907470703125), float3(0.008000000379979610443115234375, 0.0280000008642673492431640625, 0.0719999969005584716796875), _982), mix(float3(0.189999997615814208984375, 0.310000002384185791015625, 0.4099999964237213134765625), float3(0.037000000476837158203125, 0.076999999582767486572265625, 0.17000000178813934326171875), _982), float3(0.180000007152557373046875 + (0.660000026226043701171875 * powr(1.0 - precise::max(dot(_944, _951), 0.0), 3.0)))) + ((float3(0.75, 0.519999980926513671875, 0.310000002384185791015625) * (powr(precise::max(0.0, dot(_944, fast::normalize(_951 + fast::normalize(float3(-0.550000011920928955078125, 0.4600000083446502685546875, 0.64999997615814208984375))))), 39.0) * (0.4799999892711639404296875 + (0.519999980926513671875 * smoothstep(-0.449999988079071044921875, 0.800000011920928955078125, _922 + (0.23999999463558197021484375 * _936)))))) * (0.60000002384185791015625 - (0.519999980926513671875 * parameters.night)))) + ((float3(0.1599999964237213134765625, 0.2800000011920928955078125, 0.2599999904632568359375) * ((0.2800000011920928955078125 * _973) + (0.4199999868869781494140625 * (exp(_1018 * (-2.7000000476837158203125)) * smoothstep(0.180000007152557373046875, 0.85000002384185791015625, _922 + (0.300000011920928955078125 * _932)))))) + (((float3(0.63999998569488525390625, 0.2899999916553497314453125, 0.05200000107288360595703125) * (exp(abs(in.input_worldPosition.z - 1.7000000476837158203125) * (-2.0)) * exp(abs(in.input_worldPosition.x - 9.19999980926513671875) * (-0.36000001430511474609375)))) * parameters.night) * (0.2800000011920928955078125 + (0.699999988079071044921875 * _973)))), 1.0);
    out.entryPointParam_quayWaterFragment = _894;
    return out;
}

