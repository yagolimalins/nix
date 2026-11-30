# Binary caches shared by modules/nixos/nix and install.sh.
{ lib, ... }:

{
  binaryCaches = {
    substituters = [
      "https://noctalia.cachix.org"
      "https://umbriel.cachix.org"
    ];
    trustedPublicKeys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };
}
