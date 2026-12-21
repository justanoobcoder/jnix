{
  perSystem =
    { pkgs, ... }:
    {
      packages.vectorcraft = pkgs.callPackage ../_craftapp {
        pname = "vectorcraft";
        version = "0.27.0";
        hash = "sha256-HRvqo2+3AcUDorSXO9nZpALzVXeba2iON1WoSDouGPc=";
        description = "Illustrator-style vector illustration";
      };
    };
}
