#!/bin/sh
# Launches Comet Phase 2 (vesper-console) inside LinuxRunner's ARM64 userspace.
set -eu
export VESPER_CONSOLE_SHARE=/usr/share/vesper-console
export WEBKIT_DISABLE_DMABUF_RENDERER=1
export WEBKIT_DISABLE_COMPOSITING_MODE=1
export VESPER_CONSOLE_SOFT=1
exec /usr/bin/python3 /usr/bin/vesper-console "$@"
