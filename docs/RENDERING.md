# CentrED# Rendering & UI Stack

## Technology Overview

| Layer | Technology | Version |
|-------|------------|---------|
| Graphics Framework | FNA (XNA reimplementation) | Latest (submodule) |
| UI Framework | Dear ImGui via Hexa.NET.ImGui | 2.2.9 |
| UI Backend | SDL3 via Hexa.NET.ImGui.Backends.SDL3 | 1.0.18 |
| Windowing | SDL3 | 3.0+ |
| Font Rendering | FontStashSharp | Latest (submodule) |
| Shader Language | HLSL (Shader Model 2.0) | fx_2_0 |

## Graphics API Support

FNA3D provides abstraction over multiple graphics APIs:

| API | Platform | Notes |
|-----|----------|-------|
| SDL_GPU | All | Modern default, supports Vulkan/Metal/DX12 |
| DirectX 11 | Windows | Primary Windows backend |
| OpenGL | All | Legacy fallback |
| Vulkan | Linux/Windows | Via SDL_GPU abstraction |
| Metal | macOS | Via SDL_GPU abstraction |

### Driver Selection

Automatic selection based on context detection:
1. Check `SDL_GL_GetCurrentContext()` - if exists, use OpenGL
2. Otherwise, use SDL_GPU (selects best available)

Override via environment variable:
```bash
export FNA3D_FORCE_DRIVER=OpenGL  # or SDL_GPU, D3D11
```

Or via settings.json `GraphicsDriver`: "Auto", "SDL_GPU", "D3D11", "OpenGL"

## Rendering Pipeline

```
CentrEDGame (FNA Game Loop)
    │
    ├── MapRenderer
    │   ├── DrawBatcher (8 queues for tile batching)
    │   ├── MapEffect (HLSL shader)
    │   │   ├── Terrain technique
    │   │   ├── TerrainGrid technique
    │   │   ├── Statics technique
    │   │   ├── Selection technique
    │   │   └── VirtualLayer technique
    │   └── GraphicsDevice (FNA)
    │
    └── UIRenderer
        ├── UIManager (window management)
        ├── ImGui context
        └── BasicEffect (texture rendering)
            │
            ▼
        FNA3D (Graphics Abstraction)
            │
            ├── D3D11Driver (Windows)
            ├── OpenGLDriver (Cross-platform)
            └── SDL_GPU (Modern APIs)
                │
                ▼
            SDL3 (Windowing & GPU Context)
                │
                ▼
            Native Graphics Driver
```

## Shader System

### Shader Files
- **Source**: `CentrED/Renderer/Shaders/MapEffect.fx` (5.5 KB)
- **Compiled**: `CentrED/Renderer/Shaders/MapEffect.fxc` (6.6 KB)
- **Target**: Shader Model 2.0 (vs_2_0, ps_2_0)

### Shader Techniques

| Technique | Purpose |
|-----------|---------|
| Terrain | Land tile rendering with lighting |
| TerrainGrid | Wireframe grid overlay |
| Statics | Object rendering with hue/color support |
| Selection | UI selection highlighting |
| VirtualLayer | Procedural grid for virtual layers |

### Shader Features
- Multiple texture samplers (Texture, Hue, Light)
- Dynamic hue rotation and color application
- Per-vertex lighting with normal calculation
- Alpha testing and blending modes
- RGB, Hued, Partial, and Light color modes

### Compiling Shaders (Windows only)
```cmd
fxc.exe /T fx_2_0 /Fo MapEffect.fxc MapEffect.fx
```
Requires Windows SDK with d3dcompiler_47.dll.

Note: Compiled .fxc is cross-platform via MojoShader runtime translation.

## UI System (ImGui)

### Configuration
```csharp
ImGuiConfigFlags.DockingEnable    // Window docking support
ImGuiConfigFlags.ViewportsEnable  // Multi-viewport (optional)
```

### Windows
- ConnectWindow - Server connection
- TilesWindow - Tile browser
- BlueprintsWindow - Blueprint management
- HuesWindow - Color palette
- ToolboxWindow - Tool selection
- MinimapWindow - Radar map
- InfoWindow - Tile information
- FilterWindow - Display filters
- LandBrushManagerWindow - Terrain brushes
- OptionsWindow - Settings
- HistoryWindow - Undo/redo history
- ChatWindow - In-game chat
- ServerWindow - Server info
- DebugWindow - Debug information

## Native Library Requirements

### Linux
Required libraries in `lib/lib64/` and `external/fna-libs/lib64/`:
- libSDL3.so.0 (3.26 MB)
- libFNA3D.so.0 (728 KB)
- libFAudio.so.0 (298 KB)
- libtheorafile.so (376 KB)
- tinyfiledialogs.so (135 KB)

### System Requirements
- GPU supporting Shader Model 2.0 minimum
- OpenGL 3.0+ or Vulkan 1.0+ drivers
- X11 or Wayland display server (SDL3 handles both)

## Graphics State Management

| State | Purpose |
|-------|---------|
| RasterizerState | Scissor test, cull mode, fill mode |
| BlendState | Non-premultiplied for UI |
| DepthStencilState | Depth testing config |
| SamplerState | PointClamp for pixel-perfect rendering |

## Image Processing

SixLabors.ImageSharp (3.1.11) handles:
- Screenshot capture
- Heightmap import/export
- Texture loading
- Image format conversion
