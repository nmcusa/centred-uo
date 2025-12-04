# Linux Support for CentrED#

## Platform Compatibility Status: EXCELLENT

The codebase has been designed with cross-platform support. Linux is fully supported alongside Windows and macOS.

## Build Requirements (Ubuntu)

### .NET 9.0 SDK
```bash
# Add Microsoft package repository
wget https://packages.microsoft.com/config/ubuntu/$(lsb_release -rs)/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
rm packages-microsoft-prod.deb

# Install .NET 9.0 SDK
sudo apt update
sudo apt install dotnet-sdk-9.0
```

### Build Dependencies
```bash
# Graphics and windowing dependencies
sudo apt install \
    libsdl2-dev \
    libgl1-mesa-dev \
    libvulkan-dev \
    libasound2-dev

# For tinyfiledialogs (file dialogs)
sudo apt install zenity  # or kdialog for KDE
```

### Clone and Build
```bash
# Clone with submodules
git clone --recursive https://github.com/nmcusa/centred-uo.git
cd centred-uo

# Build
dotnet build

# Run
dotnet run --project CentrED
```

## Native Libraries

The following native libraries are included for Linux (`lib/lib64/` and `external/fna-libs/lib64/`):

| Library | File | Size | Purpose |
|---------|------|------|---------|
| SDL3 | libSDL3.so.0 | 3.26 MB | Windowing, input, GPU |
| FNA3D | libFNA3D.so.0 | 728 KB | Graphics abstraction |
| FAudio | libFAudio.so.0 | 298 KB | Audio engine |
| Theora | libtheorafile.so | 376 KB | Video playback |
| TinyFileDialogs | tinyfiledialogs.so | 135 KB | Native file dialogs |

## Platform-Specific Code Analysis

### Memory Management (Shared/Network/Pipe.cs)

The network pipe uses OS-specific memory mapping:

**Linux Implementation** (lines 322-384):
```csharp
// Linux uses memfd_create for anonymous shared memory
int fd = Posix.memfd_create("pipemirror", 0);
Posix.ftruncate(fd, (long)capacity);

// Memory mapped with mmap
void* addr = Posix.mmap(null, reserveSize,
    PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
```

### File Dialogs (CentrED/TinyFileDialogs.cs)

Cross-platform P/Invoke with UTF-8 (ANSI) functions for Linux:
```csharp
[DllImport(LIB_NAME, CallingConvention = CallingConvention.Cdecl)]
private static extern IntPtr tinyfd_openFileDialog(...);
```

tinyfiledialogs uses zenity (GTK) or kdialog (KDE) on Linux.

### Build Configuration (CentrED.csproj)

Platform detection in MSBuild:
```xml
<PropertyGroup>
  <_IsLinux Condition="'$([System.Runtime.InteropServices.RuntimeInformation]
    ::IsOSPlatform($([System.Runtime.InteropServices.OSPlatform]::Linux)))'
    == 'true'">true</_IsLinux>
</PropertyGroup>

<ItemGroup Condition="'$(_IsLinux)' == 'true'">
  <DataFiles Include="..\lib\lib64\*.*" />
  <DataFiles Include="$(ProjectDir)..\external\fna-libs\lib64\*.*"/>
</ItemGroup>
```

## Graphics Driver Selection

### Automatic Detection
1. Checks for existing OpenGL context
2. Falls back to SDL_GPU (Vulkan preferred)

### Manual Override
```bash
# Force OpenGL (compatibility)
export FNA3D_FORCE_DRIVER=OpenGL

# Force SDL_GPU (modern, uses Vulkan)
export FNA3D_FORCE_DRIVER=SDL_GPU
```

### Vulkan Setup (Recommended)
```bash
# AMD
sudo apt install mesa-vulkan-drivers

# NVIDIA (proprietary driver includes Vulkan)
sudo apt install nvidia-driver-XXX

# Intel
sudo apt install mesa-vulkan-drivers
```

## Known Considerations

### Display Server
- **X11**: Fully supported
- **Wayland**: Supported via SDL3 (XWayland fallback available)

### File Paths
- All file I/O uses `Path.Combine()` - no hardcoded Windows paths
- Config stored in user home directory

### Permissions
- No elevation required for normal operation
- Map files need read/write access

## Troubleshooting

### Missing Native Libraries
```bash
# Check library loading
ldd ./CentrED/bin/Debug/net9.0/libFNA3D.so.0

# Set library path if needed
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:./lib/lib64:./external/fna-libs/lib64
```

### Graphics Issues
```bash
# Test OpenGL
glxinfo | grep "OpenGL version"

# Test Vulkan
vulkaninfo | head -20

# Force software rendering (emergency fallback)
export LIBGL_ALWAYS_SOFTWARE=1
```

### File Dialog Issues
```bash
# Ensure zenity or kdialog installed
which zenity || which kdialog

# Test manually
zenity --file-selection
```

## Publishing for Linux

### Self-Contained Build
```bash
dotnet publish -c Release -r linux-x64 --self-contained true
```

### Framework-Dependent (smaller, requires .NET runtime)
```bash
dotnet publish -c Release -r linux-x64 --self-contained false
```

Output: `CentrED/bin/Release/net9.0/linux-x64/publish/`

## Server-Only Deployment

The server (Cedserver) runs headless - no graphics dependencies:
```bash
dotnet publish Server -c Release -r linux-x64 --self-contained true
./Server/bin/Release/net9.0/linux-x64/publish/Cedserver
```
