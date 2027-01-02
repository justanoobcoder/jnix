{ inputs, ... }:
{
  perSystem =
    { system, ... }:
    let
      pollen = inputs.pollen.packages.${system};
    in
    {
      # The Pollen desktop (https://github.com/noctalia-dev/pollen), from upstream's own flake. It has
      # no releases and no binary cache; scripts/update moves the input to the newest commit.
      packages = rec {
        inherit (pollen)
          luciole
          pollen-calc
          pollen-settings
          umbriel
          xdg-desktop-portal-umbriel
          ;

        # Shows wide pictures that apps send by path large in the pop-up, as for Pollen's own screenshots.
        pollen-desktop = pollen.pollen-desktop.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./notification-preview.patch ];
        });

        pollen-session = pollen.pollen-session.override { inherit pollen-desktop; };

        # Upstream gives the desktop 3 seconds to show its first frame; a switch to 144 Hz takes longer.
        pollen-greeter = pollen.pollen-greeter.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./login-first-frame.patch ];
        });
      };
    };
}
