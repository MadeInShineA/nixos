{
  flake.modules.homeManager.jujutsu =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        jujutsu
      ];
    };
}
