{
  perSystem =
    { pkgs, ... }:
    {
      packages.gridcraft = pkgs.callPackage ./_craftapp.nix {
        pname = "gridcraft";
        version = "0.20.0";
        hash = "sha256-yZC7gRaNUDgqxRlLCcuT20zTeiHM1RfBkPVVf1cjMWU=";
        description = "Excel-style spreadsheet";
      };
    };
}
