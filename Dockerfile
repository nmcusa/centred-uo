# CentrED# Build and Test Environment
# Ubuntu 24.04 LTS with .NET 9.0

FROM ubuntu:24.04 AS base

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install base dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    ca-certificates \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Install .NET 9.0 SDK using official install script
ENV DOTNET_ROOT=/usr/share/dotnet
ENV PATH="${PATH}:${DOTNET_ROOT}:${DOTNET_ROOT}/tools"
RUN curl -sSL https://dot.net/v1/dotnet-install.sh | bash /dev/stdin \
    --channel 9.0 \
    --install-dir /usr/share/dotnet \
    && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet

# Install graphics and audio dependencies for FNA/SDL3
RUN apt-get update && apt-get install -y \
    # Graphics
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    libegl1-mesa-dev \
    libvulkan1 \
    mesa-vulkan-drivers \
    # Audio
    libasound2-dev \
    libpulse-dev \
    # X11 (for headless testing with Xvfb)
    xvfb \
    x11-utils \
    # File dialogs
    zenity \
    # Build tools
    build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# -----------------------------------------------------------
# Build stage
# -----------------------------------------------------------
FROM base AS build

# Copy everything (submodules must be initialized before building)
COPY . .

# Restore and build
RUN dotnet restore && dotnet build -c Release

# -----------------------------------------------------------
# Test stage
# -----------------------------------------------------------
FROM build AS test

# Run unit tests
RUN dotnet test Shared.Tests -c Release --no-build --verbosity normal || \
    dotnet test Shared.Tests -c Release --verbosity normal

# -----------------------------------------------------------
# Runtime stage (for running the server)
# -----------------------------------------------------------
FROM base AS server-runtime

WORKDIR /app

# Copy built server
COPY --from=build /app/Server/bin/Release/net9.0/ ./
COPY --from=build /app/lib/lib64/ ./

# Expose default CentrED server port
EXPOSE 12321

ENTRYPOINT ["dotnet", "Cedserver.dll"]

# -----------------------------------------------------------
# Development stage (full environment for interactive use)
# -----------------------------------------------------------
FROM build AS dev

# Keep the full build environment for development/testing
WORKDIR /app

# Default command shows build info
CMD ["dotnet", "--info"]
