#!/usr/bin/env bash

set -Eeuo pipefail

PORT=3000
BINARY="./gitea.exe"
URL="http://localhost:3000"

info() {
    echo "[INFO] $1"
}

success() {
    echo "[SUCCESS] $1"
}

fail() {
    echo "[ERROR] $1"
    exit 1
}

trap 'fail "Command failed at line $LINENO: $BASH_COMMAND"' ERR

echo "========================================"
echo "     GITEA BUILD AND RUN AUTOMATION"
echo "========================================"

# 1. Check required tools
info "Checking required tools..."

for tool in git go node npm pnpm make; do
    command -v "$tool" >/dev/null 2>&1 || fail "$tool is not installed."
    success "$tool is available."
done

# 2. Display versions
info "Dependency versions:"
git --version
go version
node --version
npm --version
pnpm --version
make --version | head -n 1

# 3. Verify Gitea project directory
info "Checking Gitea project directory..."

[[ -f go.mod && -f Makefile && -f main.go ]] ||
    fail "Run this script from the Gitea project root."

success "Gitea project directory verified."

# 4. Check port 3000
info "Checking port $PORT..."

if netstat -ano 2>/dev/null | grep -E "LISTENING" | grep -E "[.:]$PORT[[:space:]]" >/dev/null; then
    fail "Port $PORT is already in use."
fi

success "Port $PORT is available."

# 5. Build Gitea
info "Building Gitea from source..."

TAGS="bindata sqlite sqlite_unlock_notify" make build

success "Gitea build completed."

# 6. Verify binary
[[ -f "$BINARY" ]] || fail "Gitea binary was not created."

success "Gitea binary created: $BINARY"

"$BINARY" --version

# 7. Start Gitea
echo
success "Starting Gitea..."
echo "Local URL: $URL"
echo "Press Ctrl+C to stop Gitea."

"$BINARY" web

