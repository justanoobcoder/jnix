{
  perSystem =
    { pkgs, ... }:
    {
      packages.photocraft = pkgs.callPackage ./_craftapp.nix {
        pname = "photocraft";
        version = "0.24.3";
        hash = "sha256-uDRL18e5j9s841iulzs5q9Mdp+lECJRqYi5ynDsqblc=";
        description = "Photoshop-style image editor";
      };
    };
}
