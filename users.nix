{
  config,
  pkgs,
  ...
}: {
  users = {
    mutableUsers = false;

    groups.plugdev = {};

    users.km = {
      isNormalUser = true;
      extraGroups = ["wheel" "dialout" "networkmanager" "video" "scanner" "lp" "plugdev"];
      packages = with pkgs; [
        google-chrome
        simple-scan
      ];
      hashedPasswordFile = config.sops.secrets."passwords.km".path;
    };
  };
}
