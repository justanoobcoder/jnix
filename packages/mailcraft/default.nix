{
  perSystem =
    { pkgs, ... }:
    {
      # Not from source: the release build carries the Google and Microsoft OAuth client IDs.
      packages.mailcraft = pkgs.callPackage ../_craftapp {
        owner = "UCSLabs";
        pname = "mailcraft";
        version = "0.19.0";
        hash = "sha256-j2v6deBRKXV4I2xYYJbf1RnU9fJsWsNYKRkGNRGfzl4=";
        description = "Mail, calendar, contacts and tasks client for Microsoft 365, Outlook.com and IMAP";
      };
    };
}
