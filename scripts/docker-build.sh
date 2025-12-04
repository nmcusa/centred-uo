#!/bin/bash
# Docker build script for CentrED#
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "=========================================="
echo "CentrED# Docker Build"
echo "=========================================="

# Parse arguments
TARGET="${1:-build}"
ACTION="${2:-build}"

case "$TARGET" in
    build)
        echo "Building project..."
        docker compose build build
        docker compose run --rm build
        ;;
    test)
        echo "Running tests..."
        docker compose build test
        docker compose run --rm test
        ;;
    dev)
        echo "Starting development shell..."
        docker compose build dev
        docker compose run --rm dev
        ;;
    server)
        echo "Starting CentrED server..."
        docker compose up -d server
        echo "Server running on port 12321"
        echo "Use 'docker compose logs -f server' to view logs"
        echo "Use 'docker compose down' to stop"
        ;;
    gui-test)
        echo "Running headless GUI test..."
        docker compose build gui-test
        docker compose run --rm gui-test
        ;;
    clean)
        echo "Cleaning up..."
        docker compose down -v --rmi local
        ;;
    *)
        echo "Usage: $0 [build|test|dev|server|gui-test|clean]"
        echo ""
        echo "Commands:"
        echo "  build     - Build the project in Docker"
        echo "  test      - Run unit tests"
        echo "  dev       - Start interactive development shell"
        echo "  server    - Start CentrED server (background)"
        echo "  gui-test  - Run headless GUI test with Xvfb"
        echo "  clean     - Remove containers and volumes"
        exit 1
        ;;
esac

echo "Done!"
