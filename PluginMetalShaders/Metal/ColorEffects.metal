#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// MARK: - Color Effects

/// Converts the image to grayscale
[[stitchable]] half4 grayscale(float2 position, half4 color) {
    half gray = dot(color.rgb, half3(0.299, 0.587, 0.114));
    return half4(gray, gray, gray, color.a);
}

/// Inverts all colors
[[stitchable]] half4 invert(float2 position, half4 color) {
    return half4(1.0 - color.rgb, color.a);
}

/// Applies a sepia tone effect
[[stitchable]] half4 sepia(float2 position, half4 color) {
    half3 sepiaColor;
    sepiaColor.r = dot(color.rgb, half3(0.393, 0.769, 0.189));
    sepiaColor.g = dot(color.rgb, half3(0.349, 0.686, 0.168));
    sepiaColor.b = dot(color.rgb, half3(0.272, 0.534, 0.131));
    return half4(sepiaColor, color.a);
}

/// Increases color saturation
[[stitchable]] half4 saturate(float2 position, half4 color) {
    half gray = dot(color.rgb, half3(0.299, 0.587, 0.114));
    half3 saturated = mix(half3(gray), color.rgb, half(1.5));
    return half4(saturated, color.a);
}

/// Desaturates the image
[[stitchable]] half4 desaturate(float2 position, half4 color) {
    half gray = dot(color.rgb, half3(0.299, 0.587, 0.114));
    half3 desaturated = mix(half3(gray), color.rgb, half(0.3));
    return half4(desaturated, color.a);
}

/// Applies a vignette effect
/// strength: vignette radius in pixels (e.g. 120.0 for a typical cell)
[[stitchable]] half4 vignette(float2 position, half4 color, float2 center, float strength) {
    float dist = length(position - center);
    float vignette = 1.0 - smoothstep(strength * 0.5, strength, dist);
    return half4(color.rgb * half(vignette), color.a);
}

/// Posterizes the image (reduces color levels)
[[stitchable]] half4 posterize(float2 position, half4 color) {
    half levels = 4.0;
    half3 posterized = floor(color.rgb * levels) / levels;
    return half4(posterized, color.a);
}

/// Shifts colors to create a cyberpunk/neon look
[[stitchable]] half4 neon(float2 position, half4 color) {
    half3 neonColor;
    neonColor.r = color.r * 1.2;
    neonColor.g = color.g * 0.8;
    neonColor.b = color.b * 1.5;
    return half4(clamp(neonColor, half3(0.0), half3(1.0)), color.a);
}

/// Applies a thermal/heat map effect
[[stitchable]] half4 thermal(float2 position, half4 color) {
    half intensity = dot(color.rgb, half3(0.299, 0.587, 0.114));
    half3 thermalColor;
    thermalColor.r = intensity * 2.0;
    thermalColor.g = intensity * 0.5;
    thermalColor.b = 1.0 - intensity;
    return half4(clamp(thermalColor, half3(0.0), half3(1.0)), color.a);
}
