{
  perSystem =
    { pkgs, ... }:
    {
      # Not from source: the release build carries the Google and Microsoft OAuth client IDs.
      packages.mailcraft = pkgs.callPackage ../_craftapp {
        owner = "UCSLabs";
        pname = "mailcraft";
        version = "0.18.0";
        hash = "sha256-0jMPULQcaobdLE+tf0IrO8LdIzqJEiIT6HNbJ8M+CnA=";
        description = "Mail, calendar, contacts and tasks client for Microsoft 365, Outlook.com and IMAP";
      };
    };
}
