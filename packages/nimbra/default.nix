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
        version = "0.1.62";

        src = pkgs.fetchurl {
          url = "https://github.com/nimbra-mail/desktop/releases/download/v${finalAttrs.version}/nimbra-${finalAttrs.version}-linux-x86_64.tar.gz";
          hash = "sha256-HXRhjZRJeN3PGXbqMFfL9wMB76Z4i1xPPAtmNpzchBw=";
        };

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          wrapGAppsHook3
        ];

        buildInputs = with pkgs; [
          cairo
          glib
          glib-networking
          gtk3
          libgcc
          libsoup_3
          libxcb
          libxkbcommon
          openssl
          webkitgtk_4_1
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
          cp -r bin share $out/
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
