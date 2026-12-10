{
  perSystem =
    { pkgs, ... }:
    {
      packages.wordcraft = pkgs.callPackage ./_craftapp.nix {
        pname = "wordcraft";
        version = "0.21.0";
        hash = "sha256-wlKKkqGO7Te9GUOTI8+G+2fQUIi1ye+SWlEFwum13ec=";
        description = "Word-style word processor";
      };
    };
}
