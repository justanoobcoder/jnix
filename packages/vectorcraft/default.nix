{
  perSystem =
    { pkgs, ... }:
    {
      packages.vectorcraft = pkgs.callPackage ../_craftapp {
        pname = "vectorcraft";
        version = "0.26.0";
        hash = "sha256-Rq8QVCnb95nhFQEj7RnkDFRuz+Knept5Cim3Q4zkhpE=";
        description = "Illustrator-style vector illustration";
      };
    };
}
