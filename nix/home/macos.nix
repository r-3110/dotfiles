{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    # macOS only
    macskk
    wezterm
    tinycast

    mise
    colima
    docker
    docker-compose
    docker-buildx
    gcc
    herdr
  ];
}
