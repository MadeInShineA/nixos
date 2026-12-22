# Secret Service (gnome-keyring), unlocked by the TTY login password via PAM,
# so apps like GitButler can store tokens without a prompt
{
  flake.modules.nixos.keyring = {
    services.gnome.gnome-keyring.enable = true;
    security.pam.services.login.enableGnomeKeyring = true;
  };
}
