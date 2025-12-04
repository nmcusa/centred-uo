# Docker Development Environment

CentrED# includes a complete Docker environment for building, testing, and running on Linux.

## Quick Start

```bash
# Build and test (one command)
./scripts/docker-quick.sh

# Or use docker-compose for more control
./scripts/docker-build.sh build
./scripts/docker-build.sh test
```

## Available Docker Targets

| Target | Image Tag | Purpose |
|--------|-----------|---------|
| `build` | `centred-uo:build` | Full build environment with compiled binaries |
| `test` | `centred-uo:test` | Runs unit tests |
| `server-runtime` | `centred-uo:server` | Minimal image for running Cedserver |
| `dev` | `centred-uo:dev` | Interactive development shell |

## Building Images

### Quick Build Test
```bash
./scripts/docker-quick.sh
```

### Build Specific Target
```bash
# Build stage only
docker build -t centred-uo:build --target build .

# Build and run tests
docker build -t centred-uo:test --target test .

# Build server runtime (minimal)
docker build -t centred-uo:server --target server-runtime .

# Build development environment
docker build -t centred-uo:dev --target dev .
```

## Using docker-compose

### Build Project
```bash
docker compose run --rm build
```

### Run Tests
```bash
docker compose run --rm test
```

### Interactive Development Shell
```bash
docker compose run --rm dev
```

### Run CentrED Server
```bash
# Start server (background)
docker compose up -d server

# View logs
docker compose logs -f server

# Stop server
docker compose down
```

## Script Commands

The `scripts/docker-build.sh` script provides convenient shortcuts:

```bash
./scripts/docker-build.sh build     # Build project
./scripts/docker-build.sh test      # Run tests
./scripts/docker-build.sh dev       # Interactive shell
./scripts/docker-build.sh server    # Start server (background)
./scripts/docker-build.sh gui-test  # Headless GUI test
./scripts/docker-build.sh clean     # Remove containers/volumes
```

## Running the Server

### Using Docker Compose
```bash
# Start server on port 12321
docker compose up -d server

# Check status
docker compose ps

# View logs
docker compose logs -f server

# Stop
docker compose down
```

### Using Docker Directly
```bash
# Run server
docker run -d \
  --name centred-server \
  -p 12321:12321 \
  -v centred-data:/app/data \
  centred-uo:server

# View logs
docker logs -f centred-server

# Stop
docker stop centred-server
```

## Interactive Development

Enter an interactive shell with the full build environment:

```bash
docker run -it --rm centred-uo:build bash

# Inside container:
dotnet --info
dotnet test Shared.Tests
dotnet run --project Server
```

## Environment Details

The Docker environment is based on Ubuntu 24.04 and includes:

- .NET 9.0 SDK
- Graphics libraries (OpenGL, Vulkan, Mesa)
- Audio libraries (ALSA, PulseAudio)
- Xvfb for headless GUI testing
- zenity for file dialogs
- Build tools (gcc, make)

## Volumes

| Volume | Purpose |
|--------|---------|
| `build-cache` | Cached obj/ directories |
| `nuget-cache` | NuGet package cache |
| `server-data` | Server data persistence |

## Troubleshooting

### Build Fails on Submodules
Ensure submodules are initialized before building:
```bash
git submodule update --init --recursive
```

### Permission Issues
If you get permission errors:
```bash
docker compose down -v
docker system prune
```

### Network Issues
If NuGet restore fails:
```bash
# Check DNS
docker run --rm alpine nslookup api.nuget.org
```

## Image Sizes

Approximate image sizes:
- `centred-uo:build` - ~2.5 GB (full SDK + dependencies)
- `centred-uo:server` - ~1.5 GB (runtime only)

To reduce size, consider multi-stage builds with `--self-contained false` for framework-dependent deployment.
