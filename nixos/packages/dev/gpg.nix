# Import private key: gpg --import path/to/key
# Also see gpg-test
{ pkgs, ... }: {

  users.users.nobe4.packages = with pkgs; [
    pinentry-qt
  ];

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    pinentryPackage = pkgs.pinentry-qt;
    settings = {
      default-cache-ttl = 86400;
      max-cache-ttl = 86400;
    };
  };
}
