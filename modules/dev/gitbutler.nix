{
  flake.modules.homeManager.gitbutler =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gitbutler
        # Workaround: nixpkgs' cargo setup hook now forces system libraries
        # (AWS_LC_SYS_USE_SYSTEM, LIBGIT2_NO_VENDOR, ...), which breaks `but`
        # (no system AWS-LC, GitButler's own libgit2 fork, oniguruma, link error).
        # Drop this once the nixpkgs package handles it.
        (but.overrideAttrs { dontCargoUseSystemLibs = true; })
      ];
    };
}
