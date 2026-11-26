# kdrive

kDrive (client de synchronisation d'Infomaniak) pour NixOS, empaqueté depuis
l'AppImage officielle publiée par Infomaniak. Dépôt non officiel, sans lien
avec Infomaniak.

- `package.nix` : le paquet (AppImage emballée avec `appimageTools`, entrée
  desktop et icônes).
- `sources.json` : version, adresse et empreinte de l'AppImage.
- `scripts/update.sh` : met `sources.json` à la dernière version publiée, en
  interrogeant l'API de mise à jour d'Infomaniak (celle qu'utilise l'appli).
- `.github/workflows/update.yml` : lance ce script toutes les heures et
  committe une nouvelle version après l'avoir construite.

Utilisation :

```nix
inputs.kdrive = {
  url = "github:Etienne-TR/kdrive";
  inputs.nixpkgs.follows = "nixpkgs";
};
# Home Manager
home.packages = [ inputs.kdrive.packages.x86_64-linux.default ];
```

L'appli affiche « Version x disponible » quand elle a du retard sur la
dernière version ; elle n'a pas d'option pour couper ce contrôle. Avec ce
dépôt à jour, la notification disparaît au rebuild suivant.
