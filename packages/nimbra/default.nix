{
  perSystem =
    { pkgs, lib, ... }:
    {
      # Nimbra, a native email client (https://github.com/nimbra-mail/desktop), from its
      # prebuilt Linux tarball. A source build would lack the Google and Microsoft sign-in
      # clients, which upstream embeds only in its CI builds. Nimbra does not update itself
      # from /nix (src/update_linux.rs).
      packages.nimbra = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "nimbra";
        version = "0.1.72";

        src = pkgs.fetchurl {
          url = "https://github.com/nimbra-mail/desktop/releases/download/v${finalAttrs.version}/nimbra-${finalAttrs.version}-linux-x86_64.tar.gz";
          hash = "sha256-YpuTwuPtuabRffpDd9w0EZXATbNRjQ0Agf5ueFhNcrE=";
        };

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          wrapGAppsHook3
        ];

        # Nimbra's own needs, then those of the WPE WebKit it bundles in lib/nimbra (built by
        # upstream to be relocatable), less the libraries the bundle carries itself.
        buildInputs = with pkgs; [
          glib
          glib-networking
          libgcc
          libxcb
          libxkbcommon
          openssl

          at-spi2-core
          expat
          fontconfig
          freetype
          harfbuzz
          lcms2
          libdrm
          libepoxy
          libgbm
          libgcrypt
          libpng
          libseccomp
          libsoup_3
          libtasn1
          libwebp
          sqlite
          stdenv.cc.cc.lib
          xz
          zlib
        ];

        # Opened with dlopen by GPUI, so autoPatchelfHook does not see them.
        runtimeDependencies = with pkgs; [
          libGL
          libX11
          libXfixes
          vulkan-loader
          wayland
        ];

        installPhase = ''
          runHook preInstall
          mkdir -p $out
          cp -r bin lib share $out/
          runHook postInstall
        '';

        meta = {
          description = "Native email client written in Rust";
          homepage = "https://github.com/nimbra-mail/desktop";
          license = lib.licenses.mit;
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          platforms = [ "x86_64-linux" ];
          mainProgram = "nimbra";
        };
      });
    };
}
