# PluginMetalShaders

A MagicUI plugin that applies Metal shader effects to images via XML attributes.  
Three modifiers are available: `colorEffect`, `layerEffect`, and `distortionEffect`.

---

## Usage in XML

Apply a shader to any view using the matching attribute:

```xml
<!-- Color effect (no geometry, operates on pixel color) -->
<image colorEffect="shaderFunc:grayscale">Image</image>

<!-- Layer effect (can sample neighbouring pixels) -->
<image layerEffect="shaderFunc:emboss;shaderArgs:[float:1.5]">Image</image>

<!-- Distortion effect (remaps pixel positions, animated) -->
<image distortionEffect="shaderFunc:wave;shaderArgs:[boundingRect;float2:2,2;fps:60]">Image</image>
```

### `shaderFunc` string format

```
shaderFunc:<functionName>;shaderArgs:[<arg1>;<arg2>;...]
```

Arguments are separated by `;` inside `[...]`.

---

## Argument tokens

| Token | Metal type | Notes |
|---|---|---|
| `float:v` | `float` | Single value, e.g. `float:1.5` |
| `float2:x,y` | `float2` | Two values, e.g. `float2:2,2` |
| `float3:x,y,z` | `float3` | |
| `float4:x,y,z,w` | `float4` | |
| `color:r,g,b,a` | `Color` | Values 0–1 |
| `boundingRect` | `float4` | View bounds injected by SwiftUI as `(x, y, width, height)` |
| `fps:N` | *(meta)* | Animates shader at N frames/sec; appends `float time` as final Metal arg |

---

## Available effects

### `colorEffect` — pixel color only
Auto-injected by SwiftUI: `float2 position`, `half4 color`

| Function | Args | Example |
|---|---|---|
| `grayscale` | — | `shaderFunc:grayscale` |
| `invert` | — | `shaderFunc:invert` |
| `sepia` | — | `shaderFunc:sepia` |
| `posterize` | — | `shaderFunc:posterize` |
| `neon` | — | `shaderFunc:neon` |
| `thermal` | — | `shaderFunc:thermal` |
| `saturate` | — | `shaderFunc:saturate` |
| `desaturate` | — | `shaderFunc:desaturate` |
| `vignette` | `float2 center, float strength` | `shaderFunc:vignette;shaderArgs:[float2:90,90;float:100]` |

---

### `layerEffect` — can sample neighbouring pixels
Auto-injected by SwiftUI: `float2 position`, `SwiftUI::Layer layer`

| Function | Args | Example |
|---|---|---|
| `softBlur` | `float radius` | `shaderArgs:[float:2.5]` |
| `boxBlur` | `float radius` | `shaderArgs:[float:7.5]` |
| `gaussianBlur` | `float radius` | `shaderArgs:[float:7.5]` |
| `sharpen` | `float amount` | `shaderArgs:[float:2.0]` |
| `edgeDetect` | `float amount` | `shaderArgs:[float:2.5]` |
| `emboss` | `float strength` | `shaderArgs:[float:1.5]` |
| `frostedGlass` | `float amount` | `shaderArgs:[float:3.0]` |
| `chromaticAberration` | `float amount` | `shaderArgs:[float:4.0]` |
| `glow` | `float radius, float intensity` | `shaderArgs:[float:8.0;float:1.5]` |
| `motionBlurX` | `float radius` | `shaderArgs:[float:7.5]` |
| `smear` | `float amount` | `shaderArgs:[float:5.0]` |
| `scanline` | `float strength` | `shaderArgs:[float:7.5]` |

---

### `distortionEffect` — remaps pixel positions
Auto-injected by SwiftUI: `float2 position`  
All distortion shaders **require** `float4 bounds` as Metal parameter index 1 — pass `boundingRect` token.  
When `fps:N` is set, `float time` is automatically appended as the final Metal argument.

| Function | Args | Example |
|---|---|---|
| `wave` | `float4 bounds, float2 amplitude, float time` | `shaderArgs:[boundingRect;float2:2,2;fps:60]` |
| `ripple` | `float4 bounds, float time` | `shaderArgs:[boundingRect;fps:60]` |
| `swirl` | `float4 bounds, float time` | `shaderArgs:[boundingRect;fps:60]` |
| `zoomPulse` | `float4 bounds, float zoomFrom, float zoomTo, float time` | `shaderArgs:[boundingRect;float:1.0;float:2.0;fps:60]` |
| `fisheye` | `float4 bounds, float time` | `shaderArgs:[boundingRect]` |
| `barrel` | `float4 bounds, float time` | `shaderArgs:[boundingRect]` |
| `pixelate` | `float4 bounds, float pixelSize, float time` | `shaderArgs:[boundingRect;float:5]` |
| `shake` | `float time` | `shaderArgs:[fps:60]` |

#### Deriving view center from bounds in Metal
```metal
float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
```

---

## Adding a new shader

1. Add `[[stitchable]]` function to the appropriate `.metal` file
2. Match the signature rules:
   - `distortionEffect` → `(float2 position, float4 bounds, ...user args..., float time)`
   - `colorEffect` → `(float2 position, half4 color, ...user args...)`
   - `layerEffect` → `(float2 position, SwiftUI::Layer layer, ...user args...)`
3. Add a `<customview>` entry to the appropriate XML screen

---

## SwiftUI Metal Shader — Auto-injected Parameters

When writing `[[stitchable]]` Metal functions for SwiftUI shader effects, only **some parameters are automatically injected** by SwiftUI. Everything else must be passed explicitly as `Shader.Argument`.

### Auto-injected parameters by effect type

| Effect | Auto-injected (do NOT pass) |
|---|---|
| `distortionEffect` | `float2 position` |
| `colorEffect` | `float2 position`, `half4 color` |
| `layerEffect` | `float2 position`, `SwiftUI::Layer layer` |

### Parameters that must be passed explicitly

| Shader.Argument | XML shaderArgs token | Metal type |
|---|---|---|
| `.boundingRect` | `boundingRect` | `float4` (x, y, width, height) |
| `.float(v)` | `float:v` | `float` |
| `.float2(x, y)` | `float2:x,y` | `float2` |
| `.float3(x,y,z)` | `float3:x,y,z` | `float3` |
| `.float4(x,y,z,w)` | `float4:x,y,z,w` | `float4` |
| `.color(c)` | `color:r,g,b,a` | — |

### Meta-parameters (consumed by Swift, not forwarded to Metal)

| Token | Purpose |
|---|---|
| `fps:60` | Drives `TimelineView` animation at given FPS; `time` (Float) is appended as final argument |

### Example: distortionEffect shader signature

```metal
// Metal function — position is auto-injected, everything else is explicit
[[stitchable]] float2 wave(float2 position, float4 bounds, float2 amplitude, float time) { ... }
```

```
XML:  shaderArgs:[boundingRect;float2:2,2;fps:60]
Args: [.boundingRect, .float2(2,2), .float(time)]  ← time appended automatically when fps > 0
```

```metal
// Deriving view center from bounds
float2 center = float2(bounds.x + bounds.z * 0.5, bounds.y + bounds.w * 0.5);
```

---
