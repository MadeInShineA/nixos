{
  flake.modules.homeManager.gitbutler =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gitbutler
        # Workaround: nixpkgs' cargo setup hook now forces system libraries,
        # which breaks `but`: git2's `unstable-sha256` feature needs a SHA-256
        # (experimental) libgit2 that nixpkgs doesn't build, and aws-lc-sys and
        # onig_sys find no system AWS-LC / oniguruma. Drop once nixpkgs fixes it.
        (but.overrideAttrs { dontCargoUseSystemLibs = true; })
      ];
    };
}
