{
  flake.modules.nixos.hyphanet =
    { lib, ... }:
    {
      # nixpkgs puts every Gradle build dependency on the runtime classpath, including
      # guava 15.0. Plugins see it first, which breaks Sone (its Guice needs guava >= 31).
      # The node itself doesn't use guava, so drop it from the launcher.
      # Sone's template engine also reflects into java.util, which Java 17+ blocks
      # unless the JVM opens it (the launcher only opens what WebOfTrust needs).
      nixpkgs.overlays = [
        (final: prev: {
          hyphanet = prev.hyphanet.overrideAttrs (old: {
            postInstall = (old.postInstall or "") + ''
              sed -i 's|[^:]*/guava-[0-9.]*\.jar:||g' $out/bin/freenet
              sed -i 's|--add-opens java.base/java.lang=ALL-UNNAMED|& --add-opens java.base/java.util=ALL-UNNAMED|' $out/bin/freenet
              grep -q 'java.base/java.util=ALL-UNNAMED' $out/bin/freenet
            '';
          });
        })
      ];

      services.hyphanet = {
        enable = true;
      };

      # Don't start at boot (start manually with `sudo systemctl start hyphanet`).
      # systemd.services.hyphanet.wantedBy = lib.mkForce [ ];

      users.users.hyphanet.isSystemUser = true;
    };
}
