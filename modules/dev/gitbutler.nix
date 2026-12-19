{
  flake.modules.homeManager.gitbutler =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gitbutler
        but
      ];
    };
}
