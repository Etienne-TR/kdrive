# kDrive (client de synchronisation Infomaniak) : AppImage officielle,
# téléchargée depuis download.storage.infomaniak.com (la même source que la
# mise à jour intégrée de l'appli) et emballée avec appimageTools.
# Version et empreinte : sources.json, mis à jour par scripts/update.sh.
{ appimageTools, fetchurl, lib }:

let
  source = lib.importJSON ./sources.json;
  pname = "kdrive";
  inherit (source) version;

  src = fetchurl {
    inherit (source) url hash;
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # kDrive ne se croit dans une AppImage que si APPIMAGE est défini : sans
  # lui, il cherche ses fichiers (sync-exclude.lst…) hors de usr/bin et
  # refuse de démarrer (« Unable to initialize ParmsDb »). Il s'en sert aussi
  # comme commande à lancer (redirection de connexion, démarrage auto) :
  # on lui donne le chemin de ce lanceur.
  extraPreBwrapCmds = ''
    export APPIMAGE="$0"
  '';

  extraInstallCommands = ''
    install -Dm444 ${contents}/kDrive_client.desktop $out/share/applications/kDrive_client.desktop
    substituteInPlace $out/share/applications/kDrive_client.desktop \
      --replace-fail 'Exec=kDrive' 'Exec=kdrive'
    cp -r ${contents}/usr/share/icons $out/share/
  '';

  meta = {
    description = "Client de synchronisation Infomaniak kDrive (AppImage officielle)";
    homepage = "https://github.com/Infomaniak/desktop-kDrive";
    license = lib.licenses.gpl3Plus;
    mainProgram = "kdrive";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
