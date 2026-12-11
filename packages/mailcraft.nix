{
  perSystem =
    { pkgs, ... }:
    {
      # Not from source: the release build carries the Google and Microsoft OAuth client IDs.
      packages.mailcraft = pkgs.callPackage ./_craftapp.nix {
        owner = "UCSLabs";
        pname = "mailcraft";
        version = "0.17.1";
        hash = "sha256-VQ/gym6T7KjBs/mWzjKzj+4TZM26Zs1r3BkIG+FsgXQ=";
        description = "Mail, calendar, contacts and tasks client for Microsoft 365, Outlook.com and IMAP";
      };
    };
}
