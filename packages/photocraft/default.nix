{
  perSystem =
    { pkgs, ... }:
    {
      packages.photocraft = pkgs.callPackage ../_craftapp {
        pname = "photocraft";
        version = "0.25.0";
        hash = "sha256-P6L9K9YbntdwOyp/q/f+N009vyMYOI/PMGBdB2OSA4w=";
        description = "Photoshop-style image editor";
      };
    };
}
