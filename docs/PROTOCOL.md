# CentrED# Network Protocol

## Overview

CentrED# uses a custom binary protocol over TCP for client-server communication.

- **Transport**: Raw TCP sockets
- **Default Port**: 12321
- **Buffering**: 256KB send/receive buffers with ring buffer mirroring
- **Compression**: Automatic zlib for large transfers (>20 packets)

## Packet Structure

```
┌─────────────┬──────────────┬─────────────────┐
│ Packet ID   │ Length       │ Data            │
│ (1 byte)    │ (4 bytes)*   │ (variable)      │
└─────────────┴──────────────┴─────────────────┘
* Length omitted for fixed-size packets
```

## Packet Reference

### Connection Packets (0x02)

| SubID | Name | Direction | Description |
|-------|------|-----------|-------------|
| 0x01 | ProtocolVersionPacket | S→C | Server protocol version (4 bytes) |
| 0x03 | LoginRequestPacket | C→S | Username + password |
| 0x03 | LoginResponsePacket | S→C | Status, access level, map dimensions, regions |
| 0x04 | ServerStatePacket | S→C | Server state (Running/Frozen/Other) |
| 0x05 | QuitPacket | C→S | Client disconnect request |
| 0x05 | QuitAckPacket | S→C | Server acknowledges disconnect |

### Block Packets (0x04-0x05)

| ID | Name | Direction | Description |
|----|------|-----------|-------------|
| 0x04 | RequestBlocksPacket | C→S | Request blocks (4 bytes per block coord) |
| 0x04 | BlockPacket | S→C | Block data (compressed, up to 250 blocks) |
| 0x05 | FreeBlockPacket | C→S | Unsubscribe from block (5 bytes) |

### Map Edit Packets (0x06-0x0B)

| ID | Name | Size | Description |
|----|------|------|-------------|
| 0x06 | DrawMapPacket | 8 | Modify terrain tile (x, y, z, id) |
| 0x07 | InsertStaticPacket | 10 | Add static object |
| 0x08 | DeleteStaticPacket | 10 | Remove static object |
| 0x09 | ElevateStaticPacket | 11 | Change object Z elevation |
| 0x0A | MoveStaticPacket | 14 | Move object to new position |
| 0x0B | HueStaticPacket | 12 | Change object hue/color |

### Client Packets (0x0C)

| SubID | Name | Direction | Description |
|-------|------|-----------|-------------|
| 0x01 | ClientConnectedPacket | S→C | New user connected |
| 0x02 | ClientDisconnectedPacket | S→C | User disconnected |
| 0x03 | ClientListPacket | S→C | List of connected users |
| 0x04 | SetClientPosPacket | S→C | Initialize client position |
| 0x04 | UpdateClientPosPacket | C→S | Update client position |
| 0x05 | ChatMessagePacket | ↔ | Chat message |

### Admin Packets (0x0D+)

| ID | Name | Direction | Description |
|----|------|-----------|-------------|
| 0x0D | AccessChangedPacket | S→C | Access level changed |
| Various | Admin commands | C→S | User management, server control |

## Data Structures

### StaticInfo
```
┌────────┬────────┬────────┬────────┬────────┐
│ X      │ Y      │ Z      │ TileId │ Hue    │
│ 2 bytes│ 2 bytes│ 1 byte │ 2 bytes│ 2 bytes│
└────────┴────────┴────────┴────────┴────────┘
Total: 9 bytes
```

### Block Coordinates
```
┌────────┬────────┐
│ X      │ Y      │
│ 2 bytes│ 2 bytes│
└────────┴────────┘
Total: 4 bytes
```

### LandBlock
```
┌──────────────────────────────────┐
│ 64 LandTiles (8x8 grid)          │
│ Each tile: 3 bytes (id:2, z:1)   │
└──────────────────────────────────┘
Total: 196 bytes (8 * 8 * 3 + header)
```

### StaticBlock
```
┌────────┬─────────────────────────┐
│ Count  │ StaticTiles[Count]      │
│ 4 bytes│ 7 bytes each            │
└────────┴─────────────────────────┘
Variable size
```

## Connection Lifecycle

### Login Sequence
```
Client                              Server
   │                                   │
   ├──── TCP Connect ─────────────────►│
   │                                   │
   │◄──── ProtocolVersionPacket ───────┤
   │      (version: 4 bytes)           │
   │                                   │
   ├──── LoginRequestPacket ──────────►│
   │      (username, password)         │
   │                                   │
   │◄──── LoginResponsePacket ─────────┤
   │      (status, level, w, h, regions)
   │                                   │
   │◄──── ClientListPacket ────────────┤
   │      (online users)               │
   │                                   │
   │◄──── SetClientPosPacket ──────────┤
   │      (last known position)        │
   │                                   │
   │         [RUNNING]                 │
```

### Block Subscription
```
Client                              Server
   │                                   │
   ├──── RequestBlocksPacket ─────────►│
   │      (up to 1000 block coords)    │
   │                                   │
   │◄──── BlockPacket (compressed) ────┤
   │      (up to 250 blocks)           │
   │                                   │
   │  ... user scrolls away ...        │
   │                                   │
   ├──── FreeBlockPacket ─────────────►│
   │      (block coord to unsubscribe) │
```

### Edit Broadcast
```
Client A            Server            Client B
   │                   │                   │
   ├─ InsertStatic ───►│                   │
   │                   │                   │
   │                   ├─ InsertStatic ───►│ (subscribed)
   │                   │                   │
   │◄─ InsertStatic ───┤ (echo)            │
```

## Compression

Large transfers (>20 packets or large blocks) are wrapped:

```
┌─────────────┬──────────────┬─────────────────┐
│ 0x01        │ Compressed   │ Zlib Data       │
│ (wrapper)   │ Length       │                 │
└─────────────┴──────────────┴─────────────────┘
```

Decompression is transparent at the NetState level.

## Keep-Alive

- Timeout: 2 minutes of inactivity
- Server tracks last packet time per client
- Client sends periodic position updates

## Access Levels

```csharp
enum AccessLevel {
    None = 0,           // Account locked
    View = 1,           // Read-only access
    Normal = 2,         // Can edit map
    Developer = 3,      // Edit + advanced tools
    Administrator = 255 // Full access
}
```

## Region Restrictions

Non-admin users can be restricted to rectangular regions:

```
Region {
    Name: string
    X1, Y1: ushort (top-left)
    X2, Y2: ushort (bottom-right)
}
```

Edit packets outside allowed regions are rejected.
