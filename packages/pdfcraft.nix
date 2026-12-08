{
  perSystem =
    { pkgs, ... }:
    {
      packages.pdfcraft = pkgs.callPackage ./_craftapp.nix {
        pname = "pdfcraft";
        version = "0.23.2";
        hash = "sha256-gihdRb2cpFCsRTEyjUW7JfGmBjzpqO8+gMp2V46khX4=";
        description = "Acrobat-style PDF reader, organizer and editor";
      };
    };
}
