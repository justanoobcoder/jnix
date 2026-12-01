{
  perSystem =
    { pkgs, lib, ... }:
    {
      # MailCraft, the IMAP/SMTP mail client, built from source: nixpkgs has none.
      packages.mailcraft = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
        pname = "mailcraft";
        version = "0.43.0";

        src = pkgs.fetchFromGitHub {
          owner = "ZIDAN44";
          repo = "mailcraft";
          tag = "v${finalAttrs.version}";
          hash = "sha256-PopDZs1H4OmgmY+FQwWHI2MFWq2vaFgpuyEdDaWJdlI=";
        };

        cargoHash = "sha256-hZhziNz6bRXu8v62sIoeUmPjOGi7rRdoREUJXPiajbQ=";

        cargoBuildFlags = [
          "-p"
          "mailcraft"
          "-p"
          "mailcraft-cli"
        ];

        # Upstream CI runs the workspace's tests; several need a display or Xvfb.
        doCheck = false;

        # The interface font is looked for only at fixed /usr/share/fonts paths (Noto Sans, then
        # DejaVu Sans), none of which exist on NixOS; egui's own fallback has no Vietnamese
        # (U+1Exx). Point the DejaVu ones at the store.
        postPatch = ''
          substituteInPlace apps/mailcraft/src/desktop/ui_font.rs apps/mailcraft/src/desktop.rs apps/mailcraft/src/main.rs \
            --replace-fail /usr/share/fonts/truetype/dejavu ${pkgs.dejavu_fonts}/share/fonts/truetype
        '';

        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.fontconfig ];

        # winit, wgpu and xkbcommon open these with dlopen at run time.
        runtimeLibs = with pkgs; [
          libGL
          libxkbcommon
          vulkan-loader
          wayland
          libx11
          libxcursor
          libxi
          libxrandr
        ];

        postInstall = ''
          id=io.github.zidan44.MailCraft
          install -Dm644 packaging/linux/$id.desktop -t $out/share/applications
          sed -e "s/@VERSION@/${finalAttrs.version}/g" -e "s/@DATE@//g" \
            packaging/linux/$id.metainfo.xml.in > $id.metainfo.xml
          install -Dm644 $id.metainfo.xml -t $out/share/metainfo
          mkdir -p $out/share/icons
          cp -R assets/app-icon/hicolor $out/share/icons/
        '';

        postFixup = ''
          patchelf --add-rpath ${lib.makeLibraryPath finalAttrs.runtimeLibs} $out/bin/mailcraft
        '';

        meta = {
          description = "Local-first email client over IMAP and SMTP";
          homepage = "https://github.com/ZIDAN44/mailcraft";
          license = with lib.licenses; [
            mit
            asl20
          ];
          platforms = lib.platforms.linux;
          mainProgram = "mailcraft";
        };
      });
    };
}
