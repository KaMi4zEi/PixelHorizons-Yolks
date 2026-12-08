# PixelHorizons-Yolks

Images Docker et eggs Pterodactyl maintenus par PixelHorizons.

## Images
Node.js 22, 24 et 26 sur Debian Trixie slim, installateur Git séparé. Déploiement manuel ou Git, installation npm au démarrage, TypeScript local ou global.

## Documentation
- [Guide utilisateur](docs/USER.md)
- [Administration, sécurité et retour arrière](docs/ADMIN.md)

## Statut
Branche development : images DEV du build n°6 validées par GitHub Actions et tests fonctionnels sous Wings (Node.js 22, 24 et 26). Les tags -dev sont réservés aux tests. Publication et migration PROD encore soumises à approbation. Voir les réserves de sécurité dans le guide d'administration.

Les builds et analyses de sécurité sont exécutés sur GitHub Actions, jamais au démarrage des serveurs utilisateurs. Les données restent dans le volume du serveur. Aucun redémarrage forcé lors de la publication d'une image.
