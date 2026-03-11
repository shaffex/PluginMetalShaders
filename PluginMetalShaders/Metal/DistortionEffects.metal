#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// MARK: - Distortion Effects (Layer Effects)

/// Pixelate distortion effect - snaps sampling to pixel grid
[[stitchable]] float2 pixelate(float2 position, float pixelSize) {
    float2 pixelated = floor(position / pixelSize) * pixelSize + pixelSize * 0.5;
    return pixelated;
}

/// Wave distortion effect
[[stitchable]] float2 wave(float2 position, float2 size, float time) {
    // Normalize time to prevent large values causing issues
    float t = fmod(time, 100.0);
    
    // Create wave distortion
    float amplitude = 15.0;
    float frequency = 0.03;
    float speed = 3.0;
    
    float waveX = sin(position.y * frequency + t * speed) * amplitude;
    float waveY = sin(position.x * frequency + t * speed * 0.7) * amplitude * 0.5;
    
    return position + float2(waveX, waveY);
}

/// Ripple distortion from center
[[stitchable]] float2 ripple(float2 position, float4 bounds, float time) {
    float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
    float2 delta = position - center;
    float dist = length(delta);
    
    float rippleAmount = sin(dist * 0.1 - time * 5.0) * 10.0;
    float2 direction = normalize(delta);
    
    return position + direction * rippleAmount * smoothstep(200.0, 0.0, dist);
}

/// Swirl distortion effect
/// boundingRect: injected by SwiftUI as float4(x, y, width, height); center is derived from it
[[stitchable]] float2 swirl(float2 position, float4 bounds, float time) {
    float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
    float2 delta = position - center;
    float dist = length(delta);
    
    float angle = dist * 0.02 * sin(time);
    float cosA = cos(angle);
    float sinA = sin(angle);
    
    float2 rotated;
    rotated.x = delta.x * cosA - delta.y * sinA;
    rotated.y = delta.x * sinA + delta.y * cosA;
    
    return center + rotated;
}

/// Fisheye lens distortion
[[stitchable]] float2 fisheye(float2 position, float4 bounds) {
    float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
    float minSize = min(bounds.z, bounds.w);
    float2 uv = (position - center) / minSize;
    
    float dist = length(uv);
    float power = 2.0;
    float bind = sqrt(0.5);
    
    if (dist < bind) {
        float factor = pow(dist / bind, power);
        uv = uv * factor / dist;
    }
    
    return center + uv * minSize;
}

/// Barrel distortion
[[stitchable]] float2 barrel(float2 position, float4 bounds) {
    float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
    float2 halfSize = float2(bounds.z * 0.5, bounds.w * 0.5);
    float2 uv = (position - center) / halfSize;
    
    float dist = length(uv);
    float distortion = 1.0 + dist * dist * 0.3;
    
    return center + uv * halfSize / distortion;
}

/// Jitter/shake effect
[[stitchable]] float2 shake(float2 position, float time) {
    float shakeX = sin(time * 50.0) * 5.0;
    float shakeY = cos(time * 50.0) * 5.0;
    return position + float2(shakeX, shakeY);
}

/// Zoom pulse distortion
/// zoomFrom/zoomTo: min and max zoom scale (e.g. 1.0 and 2.0)
[[stitchable]] float2 zoomPulse(float2 position, float4 bounds, float zoomFrom, float zoomTo, float time) {
    float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
    float2 delta = position - center;
    
    float t = (sin(time * 3.0) + 1.0) * 0.5;  // oscillates 0..1
    float zoom = mix(zoomFrom, zoomTo, t);
    
    return center + delta / zoom;
}
