# CentrED# Architecture Overview

CentrED# is a complete C# rewrite of the original CentrED map editor for Ultima Online. It provides a client-server architecture for real-time collaborative map editing.

## Solution Structure

```
CentrEDSharp.sln
├── CentrED/           # Main GUI application (executable)
├── Client/            # Client library for server communication
├── Server/            # Standalone map server (Cedserver)
├── Shared/            # Common types, protocols, utilities
├── Shared.Tests/      # Unit tests for Shared library
├── examples/          # Example automation scripts
│   ├── Example.AddLeaves/
│   ├── Example.DeduplicateTiles/
│   └── Example.ReplaceLand/
├── external/          # Git submodules
│   ├── FNA/           # XNA reimplementation framework
│   ├── FontStashSharp/ # Font rendering library
│   └── fna-libs/      # Native libraries (SDL3, FNA3D, FAudio)
└── lib/               # Vendored libraries
    ├── dotnet/        # ClassicUO assemblies
    ├── x64/           # Windows native libs
    ├── lib64/         # Linux native libs
    └── osx/           # macOS native libs
```

## Project Dependencies

```
CentrED (Exe) ─────────────────────────────────────────┐
├── Client (Library)                                   │
│   └── Shared (Library) ← CommunityToolkit.HighPerf   │
├── Server (Exe)                                       │
│   └── Shared (Library)                               │
├── Shared (Library)                                   │
├── FNA.Core (Submodule)                               │
├── FontStashSharp.FNA.Core (Submodule)                │
├── Hexa.NET.ImGui (NuGet)                             │
├── Hexa.NET.ImGui.Backends.SDL3 (NuGet)               │
├── SixLabors.ImageSharp (NuGet)                       │
└── ClassicUO.* (Vendored DLLs)                        │
                                                       │
Examples ──────────────────────────────────────────────┤
├── Example.AddLeaves → Client → Shared                │
├── Example.DeduplicateTiles → Client → Shared         │
└── Example.ReplaceLand → Client → Shared              │
```

## Component Roles

### CentrED (Main Application)
- **Type**: GUI executable
- **Purpose**: Map editing interface with real-time preview
- **Key Features**:
  - Terrain and static object editing
  - Blueprint system for reusable designs
  - Land brush system for natural terrain
  - Large-scale operations (heightmap import/export)
  - Multi-viewport rendering
  - Undo/redo support

### Client Library
- **Type**: Class library
- **Purpose**: Handles server communication and map caching
- **Key Classes**:
  - `CentrEDClient`: Main client class, manages connection lifecycle
  - `ClientLandscape`: Client-side terrain/object layer with event-to-packet conversion

### Server (Cedserver)
- **Type**: Standalone executable
- **Purpose**: Manages map data, handles multiple client connections
- **Key Features**:
  - Up to 1024 concurrent clients
  - Auto-save (1 minute interval)
  - Rolling backup system
  - Region-based access control
  - Block subscription broadcasting

### Shared Library
- **Type**: Class library (centredlib.dll)
- **Purpose**: Common code between client and server
- **Contents**:
  - Network protocol (packets, NetState, Pipe)
  - Data structures (Block, LandTile, StaticTile)
  - Map file I/O (BaseLandscape)
  - Utility classes

## Client-Server Communication

### Network Stack
- **Transport**: Raw TCP sockets
- **Buffering**: Custom ring buffer with OS-specific memory mirroring
- **Compression**: Automatic zlib compression for large transfers

### Connection Flow
```
Client                              Server
  │                                    │
  ├──── TCP Connect ──────────────────►│
  │                                    │
  │◄──── ProtocolVersionPacket ────────┤
  │                                    │
  ├──── LoginRequestPacket ───────────►│
  │                                    │
  │◄──── LoginResponsePacket ──────────┤ (access level, regions)
  │                                    │
  │◄──── ClientListPacket ─────────────┤ (online users)
  │                                    │
  │◄──── SetClientPosPacket ───────────┤ (last position)
  │                                    │
  │         RUNNING STATE              │
```

### Block Subscription Pattern
Clients only receive updates for blocks they're actively viewing:

```
Client A            Server            Client B
  │                   │                   │
  ├─ RequestBlocks ──►│                   │
  │                   │                   │
  │◄─ BlockPacket ────┤                   │
  │                   │                   │
  ├─ DrawMapPacket ──►│                   │
  │                   ├─ DrawMapPacket ──►│ (subscribed)
  │                   │                   │
  │◄─ DrawMapPacket ──┤ (echo back)       │
```

## Data Flow for Map Editing

### Adding a Static Object

**Client Side**:
1. User action → `ClientLandscape.Add(StaticTile)`
2. `StaticTileAdded` event fires
3. `CentrEDClient.SendWithUndo(InsertStaticPacket)`
4. Undo packet (DeleteStaticPacket) pushed to stack

**Server Side**:
1. `OnInsertStaticPacket()` validates access
2. `InternalAddStatic()` modifies block
3. Broadcast to all block subscribers
4. Queue for disk flush

**Other Clients**:
1. Receive `InsertStaticPacket`
2. Update local cache
3. Fire UI refresh event

## Key Design Patterns

| Pattern | Usage |
|---------|-------|
| Observer | BaseLandscape events → packet dispatch |
| Subscription | Block-level change notifications |
| LRU Cache | BlockCache for memory management |
| Undo Stack | Reversible packet operations |
| Lazy Load | Blocks loaded on-demand as viewed |

## Access Control

```csharp
enum AccessLevel {
    None = 0,           // Locked account
    View = 1,           // Read-only
    Normal = 2,         // Can edit
    Developer = 3,      // Edit + advanced tools
    Administrator = 255 // Full access + user management
}
```

Users can be restricted to specific rectangular regions of the map.
