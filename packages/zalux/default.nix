{
  perSystem =
    { pkgs, lib, ... }:
    {
      # Zalux, the unofficial native Zalo client, built from source: the AppImage bundles no
      # libraries, so it would save nothing but the compile.
      # GPUI needs Rust 1.100, newer than nixpkgs' default; go back to pkgs.rustPlatform once that
      # catches up.
      packages.zalux = pkgs.rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
        pname = "zalux";
        version = "1.6.0";

        src = pkgs.fetchFromGitHub {
          owner = "todo-laterx";
          repo = "zalux-r";
          tag = "v${finalAttrs.version}";
          hash = "sha256-uENYId/NQ7dk+fuCwgNkUjL09q4Nwv3lJy/yZVeMU+Y=";
        };

        cargoHash = "sha256-62YOLj+knuUAEXDrod40l/Ht/ICJ2j0Uul60TceCmUA=";

        # The app writes its own path into the autostart entry. Here that would be the unwrapped
        # binary in the store, which breaks on the next garbage collection.
        postPatch = ''
          substituteInPlace src/system/window_state.rs \
            --replace-fail 'linux_autostart_content(&exe)' 'linux_autostart_content("zalux-r")'

          # GPUI's Wayland backend neither reports the text around the cursor nor deletes it when
          # asked to, so input methods can't edit committed text.
          patch -p1 -d "$cargoDepsCopy"/source-registry-0/gpui-pre-linux-* \
            < ${./zalux-surrounding-text.patch}
        '';

        nativeBuildInputs = with pkgs; [
          cmake # for opusic-sys, which builds its own libopus
          pkg-config
          makeWrapper
        ];
        dontUseCmakeConfigure = true;

        # Some tests create the app's data directory in the home.
        nativeCheckInputs = [ pkgs.writableTmpDirAsHomeHook ];

        buildInputs = with pkgs; [
          alsa-lib
          dbus
          fontconfig
          libxcb
          libxkbcommon
          openssl
          wayland
          zstd
        ];

        # Keep the bundled SQLCipher, which has the full-text search (FTS5) the app needs; nixpkgs'
        # Rust hook asks for the system one.
        preBuild = ''
          export LIBSQLITE3_SYS_USE_PKG_CONFIG=0
        '';

        postInstall = ''
          install -Dm644 packaging/linux/zalux-r.desktop -t $out/share/applications
          install -Dm644 packaging/linux/io.zalux.ZaluxR.metainfo.xml -t $out/share/metainfo
          install -Dm644 assets/zalux.png $out/share/icons/hicolor/256x256/apps/zalux-r.png
        '';

        # The libraries are dlopened: the first three by GPUI, FFmpeg's by the video decoder. They go
        # in the RUNPATH, not LD_LIBRARY_PATH, so that they don't leak into the tools the app runs.
        # Those tools play sounds, handle calls and the clipboard, and capture the screen, the last
        # through a GStreamer pipeline (pipewiresrc, h264parse, x264enc).
        # The app would also install its own desktop entry in the home, with the unwrapped path.
        postFixup = ''
          patchelf --add-rpath ${
            lib.makeLibraryPath (
              with pkgs;
              [
                vulkan-loader
                wayland
                libGL
                ffmpeg
              ]
            )
          } $out/bin/zalux-r
          wrapProgram $out/bin/zalux-r \
            --set-default ZALUX_NO_DESKTOP_INSTALL 1 \
            --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${
              lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" (
                with pkgs;
                [
                  gst_all_1.gstreamer
                  gst_all_1.gst-plugins-base
                  gst_all_1.gst-plugins-good
                  gst_all_1.gst-plugins-bad
                  gst_all_1.gst-plugins-ugly
                  pipewire
                ]
              )
            } \
            --suffix PATH : ${
              lib.makeBinPath (
                with pkgs;
                [
                  dbus
                  ffmpeg
                  gst_all_1.gstreamer
                  gst_all_1.gst-plugins-base
                  pipewire
                  pulseaudio
                  wl-clipboard
                  xclip
                  xdg-utils
                ]
              )
            }
        '';

        meta = {
          description = "Unofficial native desktop client for Zalo";
          homepage = "https://github.com/todo-laterx/zalux-r";
          changelog = "https://github.com/todo-laterx/zalux-r/releases/tag/v${finalAttrs.version}";
          license = lib.licenses.gpl3Only;
          mainProgram = "zalux-r";
          platforms = [ "x86_64-linux" ];
        };
      });
    };
}
