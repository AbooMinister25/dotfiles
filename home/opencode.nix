{ config, pkgs, ... }:

{
  home.file.".config/opencode" = {
    source = ./dotfiles/opencode;
    recursive = true;
  };
}
