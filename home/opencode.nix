{ config, pkgs, ... }:

{
  home.file.".config/opencode" = {
    source = ./opencode;
    recursive = true;
  };
}
