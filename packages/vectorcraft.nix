{
  perSystem =
    { pkgs, ... }:
    {
      packages.vectorcraft = pkgs.callPackage ./_craftapp.nix {
        pname = "vectorcraft";
        version = "0.25.3";
        hash = "sha256-58MxsmYnN5KEMUS7vaWJrZXNvLecIQ/zPV4Q/zU5lfE=";
        description = "Illustrator-style vector illustration";
      };
    };
}
