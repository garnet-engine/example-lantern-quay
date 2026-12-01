// Unlit Tideglass Cave pool (see `water_shading.slang`).
import garnet.mesh3d;
import water_shading;

struct QuayPoolParameters {
    // Animation time in seconds.
    [Label("Time")] float time;
};

[[vk::binding(9, 0)]] ConstantBuffer<QuayPoolParameters> parameters;

[shader("fragment")]
float4 quayPoolFragment(Varyings input) : SV_Target {
    return float4(quayPool(input.worldPosition.xz, parameters.time), 1.0);
}
