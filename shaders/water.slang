// Unlit harbour water around the island (see `water_shading.slang`).
import garnet.mesh3d;
import water_shading;

struct QuayWaterParameters {
    // Animation time in seconds.
    [Label("Time")] float time;
    // 0 by day, 1 at night: darkens the water and lights the lantern streaks.
    [Range(0, 1)] [Label("Night")] float night;
    // Orbit camera yaw and pitch in radians, for the glint and Fresnel term.
    [Range(-3.1416, 3.1416)] [Label("Camera yaw")] float yaw;
    [Range(-1.5708, 1.5708)] [Label("Camera pitch")] float pitch;
};

[[vk::binding(9, 0)]] ConstantBuffer<QuayWaterParameters> parameters;

[shader("fragment")]
float4 quayWaterFragment(Varyings input) : SV_Target {
    return float4(quayWater(input.worldPosition.xz, parameters.time, parameters.night, parameters.yaw, parameters.pitch), 1.0);
}
