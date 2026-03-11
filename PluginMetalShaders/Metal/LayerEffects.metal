#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// MARK: - Layer Effects

[[stitchable]] half4 softBlur(float2 position, SwiftUI::Layer layer, float radius) {
    half4 center = layer.sample(position);
    half4 left   = layer.sample(position + float2(-radius, 0.0));
    half4 right  = layer.sample(position + float2( radius, 0.0));
    half4 up     = layer.sample(position + float2(0.0, -radius));
    half4 down   = layer.sample(position + float2(0.0,  radius));

    return (center + left + right + up + down) / 5.0h;
}

/// 1) Box blur
[[stitchable]] half4 boxBlur(float2 position, SwiftUI::Layer layer, float radius) {
    half4 sum = half4(0.0h);
    sum += layer.sample(position + float2(-radius, -radius));
    sum += layer.sample(position + float2( 0.0,    -radius));
    sum += layer.sample(position + float2( radius, -radius));
    sum += layer.sample(position + float2(-radius,  0.0));
    sum += layer.sample(position);
    sum += layer.sample(position + float2( radius,  0.0));
    sum += layer.sample(position + float2(-radius,  radius));
    sum += layer.sample(position + float2( 0.0,     radius));
    sum += layer.sample(position + float2( radius,  radius));
    return sum / 9.0h;
}

/// 2) Gaussian-ish blur
[[stitchable]] half4 gaussianBlur(float2 position, SwiftUI::Layer layer, float radius) {
    half4 sum = half4(0.0h);
    sum += layer.sample(position + float2(-radius, -radius)) * 1.0h;
    sum += layer.sample(position + float2( 0.0,    -radius)) * 2.0h;
    sum += layer.sample(position + float2( radius, -radius)) * 1.0h;
    sum += layer.sample(position + float2(-radius,  0.0))    * 2.0h;
    sum += layer.sample(position)                            * 4.0h;
    sum += layer.sample(position + float2( radius,  0.0))    * 2.0h;
    sum += layer.sample(position + float2(-radius,  radius)) * 1.0h;
    sum += layer.sample(position + float2( 0.0,     radius)) * 2.0h;
    sum += layer.sample(position + float2( radius,  radius)) * 1.0h;
    return sum / 16.0h;
}

/// 4) Sharpen
[[stitchable]] half4 sharpen(float2 position, SwiftUI::Layer layer, float amount) {
    half4 c = layer.sample(position);
    half4 l = layer.sample(position + float2(-1.0, 0.0));
    half4 r = layer.sample(position + float2( 1.0, 0.0));
    half4 u = layer.sample(position + float2(0.0, -1.0));
    half4 d = layer.sample(position + float2(0.0,  1.0));

    half4 blurred = (l + r + u + d) * 0.25h;
    half3 result = c.rgb + (c.rgb - blurred.rgb) * half(amount);
    return half4(saturate(result), c.a);
}

/// 5) Edge detect
[[stitchable]] half4 edgeDetect(float2 position, SwiftUI::Layer layer, float amount) {
    half4 c = layer.sample(position);
    half4 l = layer.sample(position + float2(-1.0, 0.0));
    half4 r = layer.sample(position + float2( 1.0, 0.0));
    half4 u = layer.sample(position + float2(0.0, -1.0));
    half4 d = layer.sample(position + float2(0.0,  1.0));

    half3 diff = abs(l.rgb - r.rgb) + abs(u.rgb - d.rgb);
    return half4(saturate(diff * half(amount)), c.a);
}

/// 6) Emboss
[[stitchable]] half4 emboss(float2 position, SwiftUI::Layer layer, float strength) {
    half4 tl = layer.sample(position + float2(-1.0, -1.0));
    half4 br = layer.sample(position + float2( 1.0,  1.0));

    half3 result = (br.rgb - tl.rgb) * half(strength) + 0.5h;
    return half4(saturate(result), 1.0h);
}

/// 7) Frosted glass
[[stitchable]] half4 frostedGlass(float2 position, SwiftUI::Layer layer, float amount) {
    float2 offset = float2(
        sin(position.y * 0.15) * amount,
        cos(position.x * 0.15) * amount
    );
    return layer.sample(position + offset);
}

/// 8) Chromatic aberration
[[stitchable]] half4 chromaticAberration(float2 position, SwiftUI::Layer layer, float amount) {
    half r = layer.sample(position + float2( amount, 0.0)).r;
    half g = layer.sample(position).g;
    half b = layer.sample(position + float2(-amount, 0.0)).b;
    half a = layer.sample(position).a;
    return half4(r, g, b, a);
}

/// 9) Simple glow
[[stitchable]] half4 glow(float2 position, SwiftUI::Layer layer, float radius, float intensity) {
    half4 c  = layer.sample(position);
    half4 l  = layer.sample(position + float2(-radius, 0.0));
    half4 r  = layer.sample(position + float2( radius, 0.0));
    half4 u  = layer.sample(position + float2(0.0, -radius));
    half4 d  = layer.sample(position + float2(0.0,  radius));

    half4 blur = (c + l + r + u + d) / 5.0h;
    half3 result = c.rgb + blur.rgb * half(intensity);
    return half4(saturate(result), c.a);
}

/// 10) Motion blur (horizontal)
[[stitchable]] half4 motionBlurX(float2 position, SwiftUI::Layer layer, float radius) {
    half4 sum = half4(0.0h);
    sum += layer.sample(position + float2(-2.0 * radius, 0.0));
    sum += layer.sample(position + float2(-1.0 * radius, 0.0));
    sum += layer.sample(position);
    sum += layer.sample(position + float2( 1.0 * radius, 0.0));
    sum += layer.sample(position + float2( 2.0 * radius, 0.0));
    return sum / 5.0h;
}

/// 11) RGB scanline blur
[[stitchable]] half4 scanline(float2 position, SwiftUI::Layer layer, float strength) {
    half4 c = layer.sample(position);
    half line = 0.9h + 0.1h * sin(half(position.y) * 3.14159h);
    half3 result = c.rgb * mix(1.0h, line, half(strength));
    return half4(result, c.a);
}

/// 12) Oil smear style
[[stitchable]] half4 smear(float2 position, SwiftUI::Layer layer, float amount) {
    float2 offset = float2(amount, amount * 0.5);
    half4 c1 = layer.sample(position - offset);
    half4 c2 = layer.sample(position);
    half4 c3 = layer.sample(position + offset);
    return (c1 + c2 + c3) / 3.0h;
}
