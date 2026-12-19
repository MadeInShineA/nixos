# Password manager
{
  flake.modules.homeManager.passwords =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [ bitwarden-desktop ];
    };
}
