{ pkgs }:

let
  pname = "amethyst-mod-manager";
  version = "2.6.6";

  src = pkgs.fetchurl {
    url = "https://github.com/ChrisDKN/Amethyst-Mod-Manager/releases/download/v${version}/AmethystModManager-${version}-x86_64.AppImage";
    hash = "sha256-Z/f6IJELULL50SBGKmTkSpMRo/khxSZqGN7lU7PIoDk=";
  };

  # The SquashFS in this AppImage is a stub; the application is in DwarFS.
  appimageContents =
    pkgs.runCommand "${pname}-${version}-extracted"
      {
        nativeBuildInputs = [ pkgs.dwarfs ];
      }
      ''
        mkdir -p "$out"
        dwarfsextract -i ${src} -o "$out"
      '';
in
pkgs.appimageTools.wrapAppImage {
  inherit pname version;
  src = appimageContents;

  extraInstallCommands = ''
    install -Dm644 ${appimageContents}/mod-manager.desktop \
      "$out/share/applications/${pname}.desktop"
    install -Dm644 ${appimageContents}/mod-manager.png \
      "$out/share/icons/hicolor/256x256/apps/${pname}.png"

    substituteInPlace "$out/share/applications/${pname}.desktop" \
      --replace-fail 'Exec=mod-manager %u' 'Exec=${pname} %u' \
      --replace-fail 'Icon=mod-manager' 'Icon=${pname}'
  '';

  meta = with pkgs.lib; {
    description = "Game mod manager for Linux";
    homepage = "https://github.com/ChrisDKN/Amethyst-Mod-Manager";
    license = licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
