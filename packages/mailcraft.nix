{
  perSystem =
    { pkgs, ... }:
    {
      # Not from source: the release build carries the Google and Microsoft OAuth client IDs.
      packages.mailcraft = pkgs.callPackage ./_craftapp.nix {
        owner = "UCSLabs";
        pname = "mailcraft";
        version = "0.17.0";
        hash = "sha256-4L79NlejnvqmReAQR5oLuXzpXeVrjpRHArgmLFV4nWw=";
        description = "Mail, calendar, contacts and tasks client for Microsoft 365, Outlook.com and IMAP";
      };
    };
}
