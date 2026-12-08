{
  perSystem =
    { pkgs, ... }:
    {
      packages.deckcraft = pkgs.callPackage ./_craftapp.nix {
        pname = "deckcraft";
        version = "0.20.0";
        hash = "sha256-O6J2y5lLWYqiDfw9MqqjmgJd7qxZrquixVwSCwfZIMg=";
        description = "PowerPoint-style presentations and slide shows";
      };
    };
}
