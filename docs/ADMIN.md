# Administration et maintenance

## État
Build DEV n°6 (47960957039) : quatre images publiées et tests CI réussis. Sous Wings, démarrage JavaScript et TypeScript sur Node.js 22/24/26, Git privé, ajout/suppression npm, réinstallation, conservation d'un fichier témoin, propriétaires du volume et arrêt SIGINT validés. La sélection du binaire TypeScript est testée en CI ; les logs Wings ne prouvent pas tous les chemins de binaires. L'identité effective du processus d'installation reste à confirmer. Aucune image PROD publiée à ce stade.

## Images et eggs
Registre ghcr.io/kami4zei/pixelhorizons-yolks. Tags nodejs_22-dev, nodejs_24-dev, nodejs_26-dev, installer_git-dev ; les tags sans -dev sont réservés à la production. Importer eggs/nodejs/generic-dev.json dans un egg distinct, ne pas écraser l'ancien egg. Les scripts d'installation embarqués dans les JSON doivent rester identiques à scripts/install.sh.

## Construction
Sur development, déclencher manuellement Build and publish Yolks après approbation. publish=false construit et teste sans publication ; publish=true publie les candidats validés avec suffixe -dev. Aucun déclenchement automatique sur push. Le workflow doit être disponible sur la branche par défaut pour le déclenchement manuel GitHub ; vérifier avant lancement. Ne pas fusionner main uniquement pour contourner ce prérequis sans autorisation.
Sur main, l'automatisation planifiée nécessite YOLKS_AUTOMATION_ENABLED=true. Vérification toutes les six heures (minute 17 UTC), reconstruction hebdomadaire dimanche 03:37 UTC. Les empreintes incluent image de base, métadonnées npm et commit. Les mises à jour Debian seules peuvent attendre le rebuild hebdomadaire. npm est sélectionné selon la compatibilité avec Node.js au build. Les outils TypeScript sont épinglés et nécessitent une revue lors des mises à jour. Aucun apt upgrade ni mise à jour globale npm au démarrage utilisateur.

## Sécurité et publication
Les tests smoke, intégration, compilation native et arrêt précèdent Trivy. Rapport HIGH/CRITICAL ; blocage des CRITICAL corrigeables. Les CRITICAL non corrigibles restent à examiner. Actions épinglées à des SHA, checkout sans conservation du token, job publication seul avec packages:write. Dependabot hebdomadaire préparé ; la configuration doit être disponible sur la branche par défaut. DISCORD_WEBHOOK facultatif, secret GitHub (notification en cas d'échec ou publication).
Les tags versionnés contiennent run ID et attempt ; ce sont des conventions d'historique, pas une garantie d'immuabilité du registre. La publication des tags est séquentielle et non transactionnelle : vérifier tous les digests après publication.

## Git et isolation
Le runtime contrôle origine et branche, utilise fast-forward, TLS vérifié, redirections HTTP désactivées et hooks neutralisés. Le token est retiré avant npm et l'application, mais reste dans la configuration initiale du conteneur. Utiliser des tokens de lecture limités. La réinstallation d'un dépôt existant par root bascule sur le propriétaire du volume via setpriv ; vérifier UID/GID et permissions réelles Wings. Ce mécanisme a été couvert en CI ; les propriétaires attendus ont été observés sous Wings, sans preuve directe de l'identité effective du processus. Le premier clone sur un volume vide peut encore être effectué en root dans le conteneur d'installation. Vérifier ce cas et les restrictions d'isolation Wings avant migration générale. Ce mécanisme ne remplace pas l'isolation des conteneurs. Les configurations Git locales sont contrôlables par l'utilisateur ; la revue statique ne garantit pas l'absence de toute exécution indirecte.

## Validation DEV
- Vérifier les quatre builds et les rapports Trivy.
- Tester les trois versions Node.js sous Wings, sans migration de production.
- Tester JS, TS global sans dépendances locales, TS local, installation native et arrêt SIGINT.
- Tester ajout/suppression npm, audit unique, statut Running (marqueur de lancement).
- Tester Git public/privé, nouvelle branche, pull, réinstallation sur volume vide puis existant, préservation des fichiers, refus origine/branche différente.
- Vérifier absence du token dans le processus applicatif, permissions après réinstallation et absence de régression de allowScripts.
- Contrôler configuration Wings : utilisateur non root, capacités, montages, réseau et limites. Aucun audit d'isolation n'a encore été réalisé.

## Préparation de la production
- Confirmer que YOLKS_AUTOMATION_ENABLED est absent ou false avant fusion ; cette valeur n'a pas été vérifiée via le connecteur. La fusion seule ne déclenche pas de build sur push.
- Après autorisation, fusionner development vers main, déclencher un build manuel avec publish=true ; vérifier les quatre jobs, rapports et digests GHCR. La reconstruction peut utiliser des dépendances plus récentes que le build DEV n°6 : ne pas considérer les digests DEV comme des digests PROD attendus.
- Importer generic.json comme nouvel egg distinct. Contrôler Script Container (installer_git sans suffixe), les trois images, la configuration startup et l'absence d'héritage d'un autre egg.
- Choisir un serveur pilote sauvegardé ; conserver la version majeure Node actuelle si prise en charge. Recenser au préalable les serveurs utilisant d'autres versions, des commandes personnalisées, des dépendances natives ou des variables Git incompatibles. Ne pas imposer de changement de version majeure.
- Modifier l'egg, l'image et la commande Startup du serveur pilote (la commande individuelle peut rester inchangée après import). Conserver les variables, allocations, limites et données. Un arrêt/démarrage suffit pour une migration d'image ; ne pas réinstaller systématiquement. Pour les anciennes configurations Git avec URL ou branche différente, ne pas forcer une réinstallation.
- Tester fonctionnement applicatif, logs, démarrage et arrêt ; étendre progressivement après accord. Activer ensuite la variable d'automatisation avec autorisation. Vérifier le comportement du workflow planifié sans candidat modifié (aucune archive à publier) avant activation.
- Trivy du build n°5 : 136 HIGH et 1 CRITICAL par image Node, 62 HIGH pour l'installateur, 0 CRITICAL corrigeable. CVE critique signalée dans linux-libc-dev (en-têtes, pas noyau exécuté) ; vérifier les noyaux Wings séparément. Les HIGH résiduelles et le composant tar interne de npm ne sont pas supprimés artificiellement. Consulter les nouveaux rapports au build PROD.

## Déploiement et retour arrière
Sauvegarder données, egg et configuration ; relever tags et digests précédents. Après approbation explicite, préparer publication PROD, vérifier tous les digests et tester sur un serveur pilote. Importer l'egg séparément ; migrer progressivement. En cas de problème, sélectionner le tag historique correspondant au build validé (ou digest si accepté par le panel), restaurer l'ancienne configuration d'egg si nécessaire et redémarrer les serveurs concernés. Ne pas supprimer les anciennes images avant fin de validation. Les données persistantes restent distinctes de l'image, mais une migration applicative peut nécessiter une restauration de sauvegarde.
