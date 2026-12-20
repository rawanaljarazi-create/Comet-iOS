#!/bin/sh
# Launches Comet Phase 2 (vesper-console) inside LinuxRunner's ARM64 userspace.
set -eu
export VESPER_CONSOLE_SHARE=/usr/share/vesper-console
export VESPER_CONSOLE_SOFT=1
export LIBGL_ALWAYS_SOFTWARE=1
export GSK_RENDERER=cairo
if [ -z "${WAYLAND_DISPLAY:-}" ]; then
    export GDK_BACKEND=x11
fi
# Guest Linux bubblewrap/userns sandbox and JSC W^X JIT are unavailable under
# LinuxRunner's iOS userspace translation (iOS app sandbox remains intact).
export WEBKIT_DISABLE_DMABUF_RENDERER=1
export WEBKIT_DISABLE_COMPOSITING_MODE=1
export WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1
export JSC_useJIT=0
exec /usr/bin/python3 /usr/bin/vesper-console "$@"
