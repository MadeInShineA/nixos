{
  flake.modules.nixos.hyphanet =
    { ... }:
    {
      services.hyphanet = {
        enable = true;
      };
      users.users.freenet.isSystemUser = true;
    };
}
