# CentrED# Documentation

CentrED# is a C# rewrite of the CentrED map editor for Ultima Online, designed for collaborative real-time map editing.

**Repository**: https://github.com/nmcusa/centred-uo
**Original**: https://github.com/kaczy93/centredsharp

## Documentation Index

| Document | Description |
|----------|-------------|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Solution structure, component roles, client-server communication |
| [DEPENDENCIES.md](DEPENDENCIES.md) | NuGet packages, submodules, native libraries |
| [RENDERING.md](RENDERING.md) | Graphics stack, UI framework, shader system |
| [LINUX.md](LINUX.md) | Linux build instructions, compatibility notes |
| [PROTOCOL.md](PROTOCOL.md) | Network protocol specification |
| [DOCKER.md](DOCKER.md) | Docker development environment and testing |

## Quick Start

### Prerequisites
- .NET 9.0 SDK (or Docker)
- Git with submodule support

### Build (Native)
```bash
git clone --recursive https://github.com/nmcusa/centred-uo.git
cd centred-uo
dotnet build
```

### Build (Docker)
```bash
git clone --recursive https://github.com/nmcusa/centred-uo.git
cd centred-uo
./scripts/docker-build.sh build
```

### Run Client
```bash
# Native
dotnet run --project CentrED

# Docker (with X11)
xhost +local:docker
docker run --rm -e DISPLAY=$DISPLAY -e XDG_RUNTIME_DIR=/tmp \
  -v /tmp/.X11-unix:/tmp/.X11-unix --net=host --ipc=host \
  -w /app/output centred-uo:build ./CentrED
```

### Run Server
```bash
# Native
dotnet run --project Server

# Docker
docker run -d -p 12321:12321 centred-uo:server
```

## Project Structure

```
centred-uo/
├── CentrED/        # GUI application
├── Client/         # Client library
├── Server/         # Map server (Cedserver)
├── Shared/         # Common code
├── external/       # Git submodules (FNA, FontStashSharp)
├── lib/            # Native libraries
├── examples/       # Automation examples
└── docs/           # Documentation (you are here)
```

## Platform Support

| Platform | Status | Notes |
|----------|--------|-------|
| Windows x64 | Supported | Primary development platform |
| Linux x64 | Supported | Ubuntu tested, see [LINUX.md](LINUX.md) |
| macOS | Supported | Intel and Apple Silicon via Rosetta |

## Key Features

- Real-time collaborative map editing
- Multi-client support (up to 1024 connections)
- Terrain and static object manipulation
- Blueprint system for reusable designs
- Land brush system for natural terrain painting
- Large-scale operations (heightmap import/export)
- Undo/redo support
- Region-based access control

## Technology Stack

| Component | Technology |
|-----------|------------|
| Framework | .NET 9.0, C# 13 |
| Graphics | FNA (XNA reimplementation) |
| UI | Dear ImGui via Hexa.NET.ImGui |
| Windowing | SDL3 |
| Networking | Raw TCP with custom protocol |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

See repository for license information.
