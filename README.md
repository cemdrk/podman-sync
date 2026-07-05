# podman-sync

# Node.js Express App with Podman Pod Syncing

A containerized Node.js Express application that demonstrates real-time host-to-pod code synchronization using Podman's volume mounting capabilities.

## Prerequisites

- Podman
- Make

## Project Structure

```
.
├── Dockerfile          # Container build configuration
├── Makefile            # Build and run commands
├── mypod.yaml          # Podman pod definition with volume mounts
├── README.md           # This file
├── src/
│   ├── entrypoint.sh   # Container startup script
│   ├── index.js        # Express application
│   └── package.json    # Node.js dependencies
└── .dockerignore       # Files to exclude from build context
```

## Quick Start

```bash
# Build the container image
make build

# Start the pod (builds first, then runs)
make start

# Stop and clean up
make stop
```

The application will be available at `http://localhost:8000`.

## Host-to-Pod Syncing

This project demonstrates real-time code synchronization between your host filesystem and the running Podman pod.

### How It Works

The `mypod.yaml` file defines two volume mounts:

```yaml
volumes:
  - name: src-sync
    hostPath:
      path: ./src
      type: Directory
  - name: node-modules
    emptyDir: {}

volumeMounts:
  - name: src-sync
    mountPath: /app
  - name: node-modules
    mountPath: /app/node_modules
```

**Real-time code sync:**
- The `src-sync` volume binds your host's `./src` directory to `/app` in the container
- Any changes you make to files in `./src` on your host are **immediately visible** inside the pod
- No rebuild or restart required - Node.js `--watch` mode detects changes and reloads automatically

**The `emptyDir` trick:**
- The `node-modules` volume creates an **empty directory** at `/app/node_modules` inside the container
- This **shadows** the host's `node_modules` directory, preventing it from being synced
- The container runs `npm install` via `entrypoint.sh`, which populates this isolated `node_modules`
- Result: Your code syncs in real-time, but dependencies are managed separately in the container

### Why This Matters

Without the `emptyDir` trick:
- Your host's `node_modules` would be synced to the container
- Platform-specific binaries (like `node-gyp` compiled modules) might not work
- Large `node_modules` directories slow down file operations
- You'd need to manually manage dependency synchronization

With this setup:
- Edit code on your host using your favorite editor
- Changes appear in the pod instantly
- Dependencies are installed fresh in the container
- No conflicts between host and container environments

### Development Workflow

1. **Start the pod:** `make start`
2. **Edit files** in your `./src` directory on the host
3. **Watch the pod** automatically reload your changes
4. **Test in browser** at `http://localhost:8000`

No rebuild, no restart, no manual sync - just code and see changes instantly.

## Why Podman Works but Docker Doesn't

This setup works seamlessly with Podman but would fail with Docker due to how each handles user namespace remapping.

**Podman (rootless mode):**
- Automatically remaps UIDs between host and container
- Your host UID (e.g., `1000`) maps to the container's `appuser` (UID `2001`)
- Bind mounts preserve correct permissions automatically
- `npm install` succeeds because the container user has write access

**Docker (default behavior):**
- Does not remap UIDs for bind mounts
- Files appear with the host's raw UID (`1000`)
- The container's `appuser` (UID `2001`) sees files owned by a different user
- `npm install` fails with permission denied

This is a fundamental architectural difference: Podman was designed for rootless-first operation with automatic user namespace isolation, while Docker requires explicit configuration to handle UID mismatches.

## Architecture

**Base Image:** `debian:trixie-slim`

**Node.js Version:** 24 (installed via NodeSource)

**Security:**
- Runs as non-root user `appuser`
- UID: 2001
- GID: 2001
- Minimal attack surface with slim Debian base

**Runtime:**
- Express.js 5.x web framework
- Node.js `--watch` mode for automatic reload on code changes
- Listens on port 3000 (mapped to host port 8000)

## Ports

- **Container:** 3000
- **Host:** 8000

Access the application at `http://localhost:8000`.

## Commands

| Command | Description |
|---------|-------------|
| `make build` | Build the container image as `myapp` |
| `make start` | Build and start the pod |
| `make stop` | Stop the pod, remove containers, and delete the image |

## Troubleshooting

**Permission denied errors:**
- Ensure you're using Podman, not Docker
- Check that `appuser` (UID 2001) exists in the container
- Verify the `emptyDir` volume is mounted at `/app/node_modules`

**Changes not reflecting:**
- Ensure you're editing files in `./src` on the host
- Check that the pod is running: `podman pod ps`
- View logs: `podman logs -f my-web-pod webserver`

**Port already in use:**
- Change the `hostPort` in `mypod.yaml` to a different port
- Or stop the conflicting service
