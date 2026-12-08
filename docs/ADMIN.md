# Administration et maintenance

## État
Premières images DEV validées sous Wings. Corrections TypeScript, npm, marqueur et sécurité Git/CI commitées mais non reconstruites ni validées. Ne pas importer en production avant validation.

## Images et eggs
Registre ghcr.io/kami4zei/pixelhorizons-yolks. Tags nodejs_22-dev, nodejs_24-dev, nodejs_26-dev, installer_git-dev ; les tags sans -dev sont réservés à la production. Importer eggs/nodejs/generic-dev.json dans un egg distinct, ne pas écraser l'ancien egg. Les scripts d'installation embarqués dans les JSON doivent rester identiques à scripts/install.sh.

## Construction
Sur development, déclencher manuellement Build and publish Yolks après approbation. publish=false construit et teste sans publication ; publish=true publie les candidats validés avec suffixe -dev. Aucun déclenchement automatique sur push. Le workflow doit être disponible sur la branche par défaut pour le déclenchement manuel GitHub ; vérifier avant lancement. Ne pas fusionner main uniquement pour contourner ce prérequis sans autorisation.
Sur main, l'automatisation planifiée nécessite YOLKS_AUTOMATION_ENABLED=true. Vérification toutes les six heures (minute 17 UTC), reconstruction hebdomadaire dimanche 03:37 UTC. Les empreintes incluent image de base, métadonnées npm et commit. Les mises à jour Debian seules peuvent attendre le rebuild hebdomadaire. npm est sélectionné selon la compatibilité avec Node.js au build. Les outils TypeScript sont épinglés et nécessitent une revue lors des mises à jour. Aucun apt upgrade ni mise à jour globale npm au démarrage utilisateur.

## Sécurité et publication
Les tests smoke, intégration, compilation native et arrêt précèdent Trivy. Rapport HIGH/CRITICAL ; blocage des CRITICAL corrigeables. Les CRITICAL non corrigibles restent à examiner. Actions épinglées à des SHA, checkout sans conservation du token, job publication seul avec packages:write. Dependabot hebdomadaire préparé ; la configuration doit être disponible sur la branche par défaut. DISCORD_WEBHOOK facultatif, secret GitHub (notification en cas d'échec ou publication).
Les tags versionnés contiennent run ID et attempt ; ce sont des conventions d'historique, pas une garantie d'immuabilité du registre. La publication des tags est séquentielle et non transactionnelle : vérifier tous les digests après publication.

## Git et isolation
Le runtime contrôle origine et branche, utilise fast-forward, TLS vérifié, redirections HTTP désactivées et hooks neutralisés. Le token est retiré avant npm et l'application, mais reste dans la configuration initiale du conteneur. Utiliser des tokens de lecture limités. La réinstallation d'un dépôt existant par root bascule sur le propriétaire du volume via setpriv ; vérifier UID/GID et permissions réelles Wings. Ce mécanisme doit être testé et ne remplace pas l'isolation des conteneurs. Les configurations Git locales sont contrôlables par l'utilisateur ; la revue statique ne garantit pas l'absence de toute exécution indirecte.

## Validation DEV
- Vérifier les quatre builds et les rapports Trivy.
- Tester les trois versions Node.js sous Wings, sans migration de production.
- Tester JS, TS global sans dépendances locales, TS local, installation native et arrêt SIGINT.
- Tester ajout/suppression npm, audit unique, statut Running (marqueur de lancement).
- Tester Git public/privé, nouvelle branche, pull, réinstallation sur volume vide puis existant, préservation des fichiers, refus origine/branche différente.
- Vérifier absence du token dans le processus applicatif, permissions après réinstallation et absence de régression de allowScripts.
- Contrôler configuration Wings : utilisateur non root, capacités, montages, réseau et limites. Aucun audit d'isolation n'a encore été réalisé.

## Déploiement et retour arrière
Sauvegarder données, egg et configuration ; relever tags et digests précédents. Après approbation explicite, préparer publication PROD, vérifier tous les digests et tester sur un serveur pilote. Importer l'egg séparément ; migrer progressivement. En cas de problème, sélectionner le tag historique correspondant au build validé (ou digest si accepté par le panel), restaurer l'ancienne configuration d'egg si nécessaire et redémarrer les serveurs concernés. Ne pas supprimer les anciennes images avant fin de validation. Les données persistantes restent distinctes de l'image, mais une migration applicative peut nécessiter une restauration de sauvegarde.
