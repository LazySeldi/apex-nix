pkgs:
# Every shared library the shipped Apex binaries load, directly or at
# runtime. The direct entries (DT_NEEDED of the launcher and worker) are:
# libdbus-1.so.3, libgio-2.0.so.0, libglib-2.0.so.0, libgobject-2.0.so.0,
# libGLESv2.so.2, libEGL.so.1, libstdc++.so.6, libgcc_s.so.1, libc.so.6,
# libm.so.6, ld-linux-x86-64.so.2, libwayland-client.so.0,
# libwayland-egl.so.1, libX11.so.6, libfontconfig.so.1, libharfbuzz.so.0,
# libfreetype.so.6, libpng16.so.16, libz.so.1, libbrotlidec.so.1 and
# libelf.so.1. The rest are opened by name at runtime (dlopen): the X11
# and Wayland client libraries, libxkbcommon, the GL and Vulkan loaders,
# PipeWire, PulseAudio and ALSA for audio and capture, libwebp for
# images, libsecret for the desktop password store, the appindicator
# library for the tray icon, libplacebo, and WebKitGTK with GTK 3 and
# libsoup for the sign-in browser. glib-networking carries the TLS
# module the browser loads through GIO for https pages.
#
# Dependencies of these libraries themselves do not need separate
# entries: the store copies carry absolute library search paths to
# their own dependencies, and the dynamic loader follows those.
map pkgs.lib.getLib (
  with pkgs;
  [
    stdenv.cc.cc.lib
    dbus
    glib
    glib-networking
    libglvnd
    vulkan-loader
    wayland
    libxkbcommon
    libx11
    libxcb
    fontconfig
    freetype
    harfbuzz
    libpng
    zlib
    brotli
    elfutils
    libxcursor
    libxext
    libxi
    libxfixes
    libxrandr
    libxscrnsaver
    libdecor
    libayatana-appindicator
    libplacebo
    libsecret
    libwebp
    pipewire
    libpulseaudio
    alsa-lib
    webkitgtk_4_1
    gtk3
    libsoup_3
  ]
)
