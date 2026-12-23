{
  perSystem =
    { pkgs, ... }:
    {
      packages.wordcraft = pkgs.callPackage ../_craftapp {
        pname = "wordcraft";
        version = "0.22.0";
        hash = "sha256-ROYZwQk5rzjclLEKUJLz1CeJmx2vrWEZpbgq6oANYpM=";
        description = "Word-style word processor";
      };
    };
}
