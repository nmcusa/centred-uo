#!/bin/bash
# Quick single-container build test (no compose)
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "=========================================="
echo "CentrED# Quick Docker Build Test"
echo "=========================================="

# Build to the build stage
echo "Building Docker image..."
docker build -t centred-uo:build --target build .

echo ""
echo "Build succeeded!"
echo ""
echo "To run interactively:"
echo "  docker run -it --rm centred-uo:build bash"
echo ""
echo "To run tests:"
echo "  docker run --rm centred-uo:build dotnet test Shared.Tests"
echo ""
echo "To build server image:"
echo "  docker build -t centred-uo:server --target server-runtime ."
