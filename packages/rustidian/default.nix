{
  perSystem =
    { pkgs, lib, ... }:
    {
      # Rustidian, the Markdown notebook for Obsidian-style vaults, built from source: nixpkgs has none.
      packages.rustidian = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
        pname = "rustidian";
        version = "0.1.15-macos.1";

        src = pkgs.fetchFromGitHub {
          owner = "MasihMoafi";
          repo = "rustidian";
          tag = "v${finalAttrs.version}";
          hash = "sha256-9zAid6HuLY668Tpk2xCp0/Hl8NUazJ5xV1xCMOOULuo=";
        };

        cargoHash = "sha256-Q/slvgiQpp8hF3jw12yeQS1yQKmrT040PkYW13LsXKY=";

        nativeBuildInputs = [ pkgs.makeWrapper ];

        # The test suite drives the real window; upstream runs it on its own CI.
        doCheck = false;

        # On first launch with no vault, the app copies this demo into its data folder.
        postInstall = ''
          mkdir -p $out/share/rustidian
          cp -r demo-vault $out/share/rustidian/demo-vault
          install -Dm644 packaging/flatpak/io.github.masihmoafi.rustidian.desktop \
            $out/share/applications/rustidian.desktop
          install -Dm644 docs/brand/store-icon.png \
            $out/share/icons/hicolor/512x512/apps/io.github.masihmoafi.rustidian.png
        '';

        # eframe dlopens GL, Wayland and X11 at runtime. The tools are what the app shells out to:
        # fc-list/fc-match for fonts, dbus-send for the portal file picker, zenity as its fallback,
        # gsettings for the system theme and xdg-open for links.
        postFixup = ''
          wrapProgram $out/bin/rustidian \
            --prefix LD_LIBRARY_PATH : ${
              lib.makeLibraryPath (
                with pkgs;
                [
                  libGL
                  libxkbcommon
                  wayland
                  libx11
                  libxcursor
                  libxi
                  libxrandr
                ]
              )
            } \
            --suffix PATH : ${
              lib.makeBinPath (
                with pkgs;
                [
                  fontconfig
                  dbus
                  zenity
                  glib
                  xdg-utils
                ]
              )
            }
        '';

        meta = {
          description = "Native Markdown notebook for local vaults";
          homepage = "https://github.com/MasihMoafi/rustidian";
          license = lib.licenses.mit;
          mainProgram = "rustidian";
          platforms = lib.platforms.linux;
        };
      });
    };
}
