{
  flake.modules.homeManager.gitbutler =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        # Workaround: upstream's test snapshots hardcode relative dates
        # ("26y ago" for fixture commits dated 2000-01-02), which rolled over
        # to "27y ago" near the end of 2026 and fail dozens of tests. Drop once
        # nixpkgs bumps `but` to a release with refreshed snapshots.
        (but.overrideAttrs { doCheck = false; })
      ];
    };
}
