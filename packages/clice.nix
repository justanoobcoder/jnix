{
  perSystem =
    { pkgs, lib, ... }:
    {
      # clice, the C/C++ language server, from its release binaries: nixpkgs has none.
      packages.clice = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "clice";
        version = "1.2.0";

        src = pkgs.fetchurl {
          url = "https://github.com/clice-io/clice/releases/download/v${finalAttrs.version}/clice-${finalAttrs.version}.x86_64-unknown-linux-gnu.tar.gz";
          hash = "sha256-qFBmshYcu7JUuy7hyvRXtZUyjY9smZgbKaFISERQPD0=";
        };

        nativeBuildInputs = [ pkgs.autoPatchelfHook ];

        # clice finds its clang resource headers at ../lib/clang beside its binary.
        installPhase = ''
          runHook preInstall
          mkdir -p $out
          cp -r bin lib $out/
          runHook postInstall
        '';

        meta = {
          description = "Language server for modern C++";
          homepage = "https://github.com/clice-io/clice";
          license = lib.licenses.asl20;
          platforms = [ "x86_64-linux" ];
          mainProgram = "clice";
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
        };
      });
    };
}
