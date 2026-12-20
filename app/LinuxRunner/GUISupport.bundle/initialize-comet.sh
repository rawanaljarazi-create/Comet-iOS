#!/bin/sh
# Comet Phase 2 (1.0.0-alpha9) ARM64 on LinuxRunner:
# Ubuntu 24.04.5 Base (Canonical's signed, SHA-256-pinned ARM64 image) plus
# the real Comet console shell (vesper-console), original OGG soundtrack & UI
# sound effects, and ARM64 RetroArch.
# Idempotent; any failure leaves the Ubuntu base usable and is reported.
set -eu
umask 022
cd "$(dirname "$0")"
mkdir -p /var/lib/linuxrunner
exec 8>/var/lib/linuxrunner/comet-initialize.lock
flock -x 8

refresh_only=0
if [ "${1:-}" = "--refresh" ] && [ -f /var/lib/linuxrunner/comet-initialized ]; then
    refresh_only=1
fi

if [ "$refresh_only" = 0 ] && [ ! -f /var/lib/linuxrunner/comet-initialized ]; then
    if [ ! -f /var/lib/linuxrunner/initialized ]; then
        /bin/sh ./initialize-ubuntu.sh || { echo 'COMET_INIT: FAIL Ubuntu base validation'; exit 1; }
    fi

    export DEBIAN_FRONTEND=noninteractive
    echo 'COMET_INIT: refreshing Ubuntu ARM64 package lists'
    apt-get update || { echo 'COMET_INIT: FAIL apt-get update'; exit 1; }

    echo 'COMET_INIT: installing Comet runtime (GTK4, WebKitGTK 6, GStreamer, Python GI)'
    apt-get install -y --no-install-recommends \
        python3 python3-gi gir1.2-gtk-4.0 gir1.2-webkit-6.0 \
        gir1.2-gstreamer-1.0 gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
        gstreamer1.0-alsa gstreamer1.0-pulseaudio fonts-dejavu-core \
        || { echo 'COMET_INIT: FAIL installing GTK4/WebKit/GStreamer runtime'; exit 1; }

    echo 'COMET_INIT: installing ARM64 RetroArch (best-effort)'
    apt-get install -y --no-install-recommends retroarch || echo 'COMET_INIT: WARN retroarch package unavailable; continuing'
    apt-get install -y --no-install-recommends libretro-mgba libretro-snes9x libretro-nestopia 2>/dev/null || true
fi

echo 'COMET_INIT: deploying bundled Comet Phase 2 frontend, soundtrack, SFX, and Game Mode launchers'
install -d -m 0755 /usr/share/vesper-console /usr/share/vesper-console/music /usr/share/vesper-console/sounds /usr/share/applications /usr/share/pixmaps /usr/share/icons/hicolor/128x128/apps /etc/skel/Desktop
install -m 0755 ./comet-vesper-console /usr/bin/vesper-console
install -m 0755 ./comet-launch.sh /usr/bin/comet-session
install -m 0644 ./comet-index.html /usr/share/vesper-console/index.html
install -m 0644 ./comet-app.js /usr/share/vesper-console/app.js
install -m 0644 ./comet-app.css /usr/share/vesper-console/app.css
install -m 0644 ./comet-retroarch.cfg /usr/share/vesper-console/retroarch-comet.cfg
if [ -f ./comet-icon.png ]; then
    install -m 0644 ./comet-icon.png /usr/share/pixmaps/comet-console.png
    install -m 0644 ./comet-icon.png /usr/share/icons/hicolor/128x128/apps/comet-console.png
fi
for track in lobby breeze bloom; do
    install -m 0644 "./comet-${track}.ogg" "/usr/share/vesper-console/music/${track}.ogg"
done
for sfx in move tab back select notify launch; do
    install -m 0644 "./comet-sfx-${sfx}.ogg" "/usr/share/vesper-console/sounds/${sfx}.ogg"
done

cat > /usr/share/applications/comet-console.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Comet Game Mode
GenericName=Comet Console Interface
Comment=Launch Comet Phase 2 Game Mode (vesper-console)
Exec=/usr/bin/comet-session
Icon=/usr/share/pixmaps/comet-console.png
Terminal=false
Categories=Game;System;
StartupNotify=true
EOF
chmod 0644 /usr/share/applications/comet-console.desktop

install -m 0755 /usr/share/applications/comet-console.desktop /etc/skel/Desktop/Comet-Game-Mode.desktop
for home_dir in /root /home/*; do
    [ -d "$home_dir" ] || continue
    owner=$(stat -c '%u:%g' "$home_dir" 2>/dev/null || printf '0:0')
    mkdir -p "$home_dir/Desktop"
    install -m 0755 /usr/share/applications/comet-console.desktop "$home_dir/Desktop/Comet-Game-Mode.desktop"
    chown "$owner" "$home_dir/Desktop" "$home_dir/Desktop/Comet-Game-Mode.desktop" 2>/dev/null || true
done

printf 'distribution=comet\nversion=1.0.0-alpha9\nbase=ubuntu-24.04\nbuild=917\n' > /var/lib/linuxrunner/comet-initialized
echo 'COMET_INIT: PASS'
