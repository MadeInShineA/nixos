{ inputs, ... }:
{
  # Freenet (https://freenet.org), the new Rust peer-to-peer platform. Separate
  # from Hyphanet: own user and state (freenet, /var/lib/freenet), local
  # dashboard at http://127.0.0.1:7509.
  #
  # The node updates itself into /var/lib/freenet/bin, so the running version
  # can be newer than the flake input's tag. Bump the tag only for module fixes.
  flake.modules.nixos.freenet = {
    imports = [ inputs.freenet.nixosModules.default ];

    services.freenet-node.enable = true;
  };
}
