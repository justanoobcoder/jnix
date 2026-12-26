{
  perSystem =
    { pkgs, ... }:
    {
      packages.deckcraft = pkgs.callPackage ../_craftapp {
        pname = "deckcraft";
        version = "0.21.0";
        hash = "sha256-0qFoeJLWFKoi5ye5uQ1FnOVj/CcJx6P0dGLPcOFkpl4=";
        description = "PowerPoint-style presentations and slide shows";
      };
    };
}
