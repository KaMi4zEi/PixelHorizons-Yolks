# Guide utilisateur — Node.js

## Choisir une version
Sélectionnez Node.js 22, 24 ou 26 selon les exigences du projet (champ engines de package.json). Les images DEV sont réservées aux tests. Un changement de version majeure peut nécessiter la réinstallation des dépendances natives.

## Déploiement manuel
Laissez GIT_ADDRESS vide ou activez USER_UPLOAD. Transférez vos fichiers par SFTP ou le gestionnaire de fichiers. Renseignez MAIN_FILE (ex. index.js). Le premier démarrage installe les dépendances déclarées dans package.json ; les suivants exécutent également npm install. Ne transférez pas node_modules depuis un autre système.

## Déploiement Git
Renseignez GIT_ADDRESS (URL HTTPS directe, sans identifiants intégrés), BRANCH si nécessaire, USER_UPLOAD=0, MAIN_FILE. Pour un dépôt privé, utilisez USERNAME et ACCESS_TOKEN avec un jeton dédié, limité à la lecture du dépôt. Ne communiquez jamais ce jeton dans un ticket ou un log. AUTO_UPDATE=1 récupère les commits à chaque démarrage par fast-forward uniquement. Les changements locaux divergents, les branches ou origines incompatibles doivent être résolus manuellement ; aucune suppression automatique. Pour configurer Git après création, réinstallez sur un répertoire vide. Sauvegardez vos fichiers avant toute réinstallation. Un répertoire non vide sans dépôt est refusé.

## Variables Startup
| Variable | Rôle |
|---|---|
| GIT_ADDRESS | URL du dépôt, facultative |
| BRANCH | Branche à cloner ; vide = branche par défaut du dépôt |
| USER_UPLOAD | 1 = ne pas effectuer d'installation Git |
| AUTO_UPDATE | 1 = actualisation Git au démarrage |
| USERNAME | Identifiant Git |
| ACCESS_TOKEN | Jeton Git de lecture, retiré de l'environnement applicatif après Git ; pas un coffre-fort |
| NODE_PACKAGES | Packages supplémentaires séparés par des espaces |
| UNNODE_PACKAGES | Packages à désinstaller, séparés par des espaces |
| MAIN_FILE | Fichier principal, maximum 16 caractères |
| NODE_ARGS | Arguments de l'application, maximum 64 caractères ; séparation par espaces |

Déclarez de préférence les dépendances dans package.json. Ne placez pas de paramètres npm dans les champs de packages. NODE_ARGS est transmis après le fichier principal, pas comme options du moteur Node.js.

## JavaScript et TypeScript
Les extensions .js, .mjs et .cjs sont exécutées avec Node.js. Les extensions .ts, .mts et .cts utilisent ts-node (local en priorité, sinon global). Les images DEV du build n°6 intègrent TypeScript 5.9.3 et ts-node 10.9.2 globaux, testés sur les trois versions Node.js. Le choix local/global est également couvert par les tests CI. Une version locale récente du compilateur peut être incompatible avec ts-node ; déclarer des versions compatibles ou compiler vers JavaScript. Les fichiers .cts sont lancés sans --esm. Les autres extensions TypeScript utilisent --esm.

## Scripts d'installation npm
npm 12 peut bloquer les scripts de dépendances non autorisées. Après examen du package, autorisez seulement les scripts nécessaires dans package.json :
```json
{
  "allowScripts": {
    "better-sqlite3": true
  }
}
```
Ne désactivez pas globalement cette protection. Les audits signalent les vulnérabilités des dépendances ; examinez npm audit avant toute correction, notamment avant npm audit fix --force.

## Démarrage et arrêt
Le marqueur Starting Node.js application... indique le lancement du processus et non la disponibilité effective de l'application. L'arrêt normal transmet SIGINT. Les mises à jour de l'image ne déclenchent pas de redémarrage forcé ; elles sont récupérées par Wings au prochain démarrage si le tag a changé.
