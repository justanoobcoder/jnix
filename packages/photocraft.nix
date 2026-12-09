{
  perSystem =
    { pkgs, ... }:
    {
      packages.photocraft = pkgs.callPackage ./_craftapp.nix {
        pname = "photocraft";
        version = "0.24.4";
        hash = "sha256-/MrB2ksEp+hRsgWo2rPAt+X/htvqLZqU82H+7biMWXM=";
        description = "Photoshop-style image editor";
      };
    };
}
