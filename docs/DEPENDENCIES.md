# CentrED# Dependencies

## NuGet Packages

### Production Dependencies

| Package | Version | Project | Purpose |
|---------|---------|---------|---------|
| CommunityToolkit.HighPerformance | 8.4.0 | Shared | High-performance utilities |
| Hexa.NET.ImGui | 2.2.9 | CentrED | Dear ImGui C# bindings |
| Hexa.NET.ImGui.Backends.SDL3 | 1.0.18 | CentrED | SDL3 backend for ImGui |
| SixLabors.ImageSharp | 3.1.11 | CentrED | Image processing |

### Test Dependencies

| Package | Version | Project |
|---------|---------|---------|
| Microsoft.NET.Test.Sdk | 17.12.0 | Shared.Tests |
| xunit | 2.9.2 | Shared.Tests |
| xunit.runner.visualstudio | 2.8.2 | Shared.Tests |
| coverlet.collector | 6.0.2 | Shared.Tests |

## Git Submodules

| Submodule | Repository | Path | Purpose |
|-----------|------------|------|---------|
| FNA | https://github.com/fna-xna/fna | external/FNA | XNA 4.0 reimplementation |
| FontStashSharp | https://github.com/FontStashSharp/FontStashSharp | external/FontStashSharp | Font rendering |

**Initialize submodules**:
```bash
git submodule update --init --recursive
```

## Native Libraries

### FNA Stack (external/fna-libs/)

| Library | Purpose | Windows | Linux | macOS |
|---------|---------|---------|-------|-------|
| SDL3 | Windowing, GPU abstraction | SDL3.dll | libSDL3.so.0 | libSDL3.0.dylib |
| FNA3D | Graphics abstraction | FNA3D.dll | libFNA3D.so.0 | libFNA3D.0.dylib |
| FAudio | Audio engine | FAudio.dll | libFAudio.so.0 | libFAudio.0.dylib |
| libtheorafile | Video playback | libtheorafile.dll | libtheorafile.so | libtheorafile.dylib |

### Application Libraries (lib/)

| Library | Purpose | Windows | Linux | macOS |
|---------|---------|---------|-------|-------|
| tinyfiledialogs | Native file dialogs | tinyfiledialogs.dll | tinyfiledialogs.so | tinyfiledialogs.dylib |

### Vendored .NET Assemblies (lib/dotnet/)

| Assembly | Purpose |
|----------|---------|
| ClassicUO.Assets.dll | UO asset loading |
| ClassicUO.IO.dll | File I/O utilities |
| ClassicUO.Renderer.dll | Asset rendering |
| ClassicUO.Utility.dll | General utilities |
| zlib.dll | Compression (native) |

## Platform Library Paths

The build system automatically selects the correct native libraries:

| Platform | Path | Detection |
|----------|------|-----------|
| Windows x64 | lib/x64/, external/fna-libs/x64/ | RuntimeInformation.IsOSPlatform(Windows) |
| Linux x64 | lib/lib64/, external/fna-libs/lib64/ | RuntimeInformation.IsOSPlatform(Linux) |
| macOS | lib/osx/, external/fna-libs/osx/ | RuntimeInformation.IsOSPlatform(OSX) |

## Dependency Tree

```
CentrED
├── Hexa.NET.ImGui (2.2.9)
│   └── (ImGui native bindings)
├── Hexa.NET.ImGui.Backends.SDL3 (1.0.18)
│   └── SDL3 native library
├── SixLabors.ImageSharp (3.1.11)
├── FNA.Core (submodule)
│   ├── SDL3 native
│   ├── FNA3D native
│   └── FAudio native
├── FontStashSharp.FNA.Core (submodule)
├── ClassicUO.* (vendored)
├── Client
│   └── Shared
│       └── CommunityToolkit.HighPerformance (8.4.0)
├── Server
│   └── Shared
└── Shared
    └── CommunityToolkit.HighPerformance (8.4.0)
```

## Version Requirements

- **.NET SDK**: 9.0 or later
- **C# Language**: 13.0
- **Target Framework**: net9.0
