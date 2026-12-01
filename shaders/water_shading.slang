// Shared water shading for the harbour (`water.slang`) and the Tideglass
// Cave pool (`pool.slang`).
module water_shading;

import shore;

// Harbour water at world xz *p*: three interfering wave trains, a sun glint
// and Fresnel sky reflection seen from the orbit camera (*yaw*, *pitch*),
// shore foam from `quayShore`, and lantern streaks that fade in with *dusk*.
public float3 quayWater(float2 p, float t, float dusk, float yaw, float pitch) {
    float a = sin(dot(p, float2(3.9, 5.7)) + 1.35 * t + sin(1.25 * p.x - 0.7 * t));
    float b = sin(dot(p, float2(-1.8, 11.0)) - 1.6 * t + 1.18 * sin(dot(p, float2(1.31, 0.89)) + 0.27 * t));
    float c = sin(dot(p, float2(9.6, -4.2)) + 1.1 * t);
    float3 normal = normalize(float3(0.12 * a + 0.04 * c, 1.0, 0.2 * b + 0.06 * c));
    float3 eye = float3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch));
    float3 sun = normalize(float3(-0.55, 0.46, 0.65));
    float shine = pow(max(0.0, dot(normal, normalize(eye + sun))), 39.0) * (0.48 + 0.52 * smoothstep(-0.45, 0.8, a + 0.24 * c));
    float fresnel = pow(1.0 - max(dot(normal, eye), 0.0), 3.0);
    float ripples = smoothstep(0.76, 0.99, a * 0.62 + b * 0.27 + c * 0.15);
    float edge = quayShore(p);
    float shore = exp(-edge * 2.7);
    float foam = shore * smoothstep(0.18, 0.85, a + 0.3 * b);
    float3 deep = lerp(float3(0.037, 0.174, 0.21), float3(0.008, 0.028, 0.072), dusk);
    float3 sky = lerp(float3(0.19, 0.31, 0.41), float3(0.037, 0.077, 0.17), dusk);
    float lanternStreak = exp(-abs(p.y - 1.7) * 2.0) * exp(-abs(p.x - 9.2) * 0.36);
    float3 lantern = float3(0.64, 0.29, 0.052) * lanternStreak * dusk * (0.28 + 0.7 * ripples);
    float3 water = lerp(deep, sky, 0.18 + 0.66 * fresnel);
    water += float3(0.75, 0.52, 0.31) * shine * (0.60 - 0.52 * dusk);
    water += float3(0.16, 0.28, 0.26) * (0.28 * ripples + 0.42 * foam) + lantern;
    return water;
}

// Cave pool at world xz *p*: a shimmering caustic lattice with a gleam
// under the crystal.
public float3 quayPool(float2 p, float t) {
    float a = sin(dot(p, float2(5.7, 4.0)) + 1.05 * t + 0.85 * sin(p.y * 3.8 - 0.9 * t));
    float b = sin(dot(p, float2(-4.2, 7.4)) - 0.82 * t);
    float lattice = pow(1.0 - abs(a * b), 6.0);
    float gleam = exp(-1.22 * length(p - float2(4.0, -2.9)));
    return float3(0.013, 0.085, 0.108) + float3(0.058, 0.32, 0.44) * (lattice * 0.17 + 0.66 * gleam);
}
