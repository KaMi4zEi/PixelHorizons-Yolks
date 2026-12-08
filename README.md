# PixelHorizons-Yolks

Images Docker et eggs Pterodactyl maintenus par PixelHorizons.

## Images
Node.js 22, 24 et 26 sur Debian Trixie slim, installateur Git séparé. Déploiement manuel ou Git, installation npm au démarrage, TypeScript local ou global (version corrigée à valider).

## Documentation
- [Guide utilisateur](docs/USER.md)
- [Administration, sécurité et retour arrière](docs/ADMIN.md)

## Statut
Branche development : premières images testées sous Wings ; corrections suivantes en attente de reconstruction et validation. Les tags -dev sont réservés aux tests. Aucune migration de production autorisée à ce stade.

Les builds et analyses de sécurité sont exécutés sur GitHub Actions, jamais au démarrage des serveurs utilisateurs. Les données restent dans le volume du serveur. Aucun redémarrage forcé lors de la publication d'une image.
