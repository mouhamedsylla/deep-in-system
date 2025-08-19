Voici une feuille de route détaillée pour réaliser le projet "deep-in-system", basée sur les informations fournies dans les sources :

Ce projet a pour but de vous apprendre à administrer un serveur Linux. Vous configurerez la sécurité et le réseau pour un serveur Ubuntu et installerez des services populaires.

Les objectifs sont les suivants :
*   Mettre en pratique des compétences acquises lors du "scripting pool" dans un projet réel.
*   Acquérir une première expérience de configuration de serveur Ubuntu.
*   Découvrir des implémentations réseau et de sécurité sous Linux.
*   Découvrir des services populaires sous Linux.

Voici quelques conseils importants avant de commencer :
*   **Lisez l'intégralité du projet avant de commencer l'implémentation !**
*   **Essayez de comprendre toutes les commandes que vous utiliserez.**
*   **Sauvegardez toutes les commandes que vous avez entrées** ; cela sera utile pour réinstaller ou déboguer le serveur.
*   **Créez un fichier de sauvegarde pour chaque fichier de configuration que vous modifierez** ; cela sera utile si vous cassez la configuration.
*   Notez que des mots de passe et des clés privées sont exposés dans ce projet *pour des raisons d'apprentissage*. **Il n'est pas recommandé de faire cela en production !** N'utilisez pas ces mots de passe et clés privées en dehors de ce projet.
*   **Il est interdit d'utiliser des scripts externes !**
*   **Toute utilisation de commandes sans comprendre leur fonction est considérée comme de la triche !**

Voici les étapes détaillées, section par section :

**1. La partie Machine Virtuelle**
*   **Installez la dernière version LTS de Ubuntu Server** en tant que machine virtuelle.
*   La taille du **disque VM doit être de 30 Go**.
*   Vous devez diviser le disque VM en ces partitions :
    *   swap : 4 Go
    *   / : 15 Go
    *   /home : 5 Go
    *   /backup : 6 Go
*   Votre **nom d'utilisateur doit être votre login**.
*   Vous devez définir votre **hostname au format `{username}-host`** (par exemple, si votre login est `potato`, le hostname doit être `potato-host`).

**2. La partie Réseau**
*   **Configurez une adresse IP privée statique** (vous êtes libre de choisir le masque de sous-réseau).
*   Vous **devez être capable de vous connecter à Internet** (vous pouvez tester cela).
*   Vous **ne devriez pas avoir d'interface Internet avec attribution IP dynamique**.

**3. La partie Sécurité**
*   Vous n'avez **pas besoin d'utiliser l'utilisateur root** pendant la configuration, **utilisez `sudo`** qui fournit un contrôle d'accès précis. `sudo` permet d'accorder des permissions élevées à des programmes spécifiques, contrairement à un shell root où toutes les commandes s'exécutent avec des privilèges root.
*   Vous devez **désactiver la connexion root à distance via SSH**.
*   **Changez le port SSH pour : 2222**.
*   **Configurez le pare-feu** et fermez tous les ports entrants ; seuls les ports utilisés doivent être ouverts.

**4. La partie Gestion des Utilisateurs**
*   Vous devez **créer 2 utilisateurs** sur votre serveur comme suit :
    *   **luffy** :
        *   Méthode d'authentification SSH : **basée sur clé publique**.
        *   Répertoire personnel : /home/luffy.
        *   **Sudoer : oui**.
        *   Clé ssh : Votre clé ssh générée. **Gardez votre clé ssh prête pour la session d'audit !**
    *   **zoro** :
        *   Méthode d'authentification SSH : **basée sur mot de passe**.
        *   Répertoire personnel : /home/zoro.
        *   Mot de passe : **Utilisez votre mot de passe personnalisé**.
        *   **Sudoer : non**.
*   **Vous utiliserez votre mot de passe personnalisé pour la session d'audit !**

**5. La partie Services**
*   **Installez un serveur FTP** et créez un utilisateur **nami**.
    *   L'utilisateur nami peut accéder **uniquement au répertoire `/backup` via FTP**.
    *   L'accès doit être en **lecture seule**.
    *   Mot de passe de l'utilisateur nami : **Utilisez votre mot de passe personnalisé**.
    *   **Ne pas activer l'accès anonyme !** Cela serait risqué.
*   **Installez MySQL Server**.
    *   **Désactivez la connexion à distance pour l'utilisateur root**.
    *   **N'autorisez pas les connexions à MySQL depuis l'extérieur du serveur !** Améliorez la sécurité en gardant MySQL accessible uniquement par les applications sur le serveur, si cela n'affecte pas votre solution.
    *   **Créez un utilisateur MySQL** qui a **uniquement l'accès requis à la base de données WordPress**.
*   **Installez WordPress**.
    *   WordPress doit se trouver dans le **répertoire racine de votre serveur web** : `http://{host}/`.
    *   Votre **WordPress doit fonctionner normalement** (essayez de publier quelque chose, de créer un autre utilisateur, etc.).
    *   Le fichier de configuration (`wp-config.php`) ne doit **pas être accessible publiquement** via `http://{host}/wp-config.php`.

**6. La partie Sauvegarde**
*   Les sauvegardes protègent contre les erreurs humaines, les pannes matérielles, les attaques virales, les pannes de courant et les catastrophes naturelles. Elles peuvent faire gagner du temps et de l'argent.
*   Mettez en place une **méthode de sauvegarde simple en utilisant des tâches cron**.
*   **Configurez une tâche cron qui démarre chaque jour à 00:00** et qui **crée un fichier tar de la base de données WordPress**.
*   Les **fichiers de sauvegarde doivent être créés dans le dossier `/backup`**.
*   Le **nom du fichier de sauvegarde doit contenir la date de création**.
*   Vous devez ajouter une ligne à un fichier journal (`/var/log/backup.log`) qui contient un message indiquant que la sauvegarde a réussi et l'heure de la sauvegarde.
*   Vos **fichiers de sauvegarde doivent être téléchargeables par l'utilisateur FTP nami**.

**7. La partie Bonus (Facultatif)**
Si vous avez terminé la partie obligatoire parfaitement, vous pouvez passer à cette partie. Vous pouvez ajouter tout ce qui, selon vous, mérite d'être un bonus. Quelques idées suggérées incluent :
*   Installer un serveur Minecraft qui reste toujours en cours d'exécution, même après un redémarrage.
*   Automatiser toutes les instructions avec Ansible.
*   Mettre en place le SSL sur le serveur web et le serveur FTP (vous pouvez utiliser des certificats auto-signés).
*   **Mettez-vous au défi !**

**8. Documentation**
*   **Créez un fichier `README.md`** qui clarifie toutes les connaissances acquises et les étapes suivies pour configurer le serveur.
*   Incluez des descriptions détaillées des étapes et des explications des commandes utilisées.
*   Présentez les informations de manière claire et concise.
*   Assurez-vous qu'il contient toutes les informations nécessaires sur les services installés et configurés.
*   Ce fichier doit être soumis dans le cadre de la solution du projet.

**9. Soumission et Audit**
*   **Exportez votre VM** dans un endroit sûr ; vous en aurez besoin pour l'audit. Vous utiliserez votre VM exportée pour exécuter une nouvelle VM pour chaque audit.
*   **Poussez le shasum de votre VM exportée**. Le fichier doit s'appeler `deep-in-system.sha1` et se trouver dans votre répertoire.
*   Votre dépôt doit contenir les fichiers suivants :
    *   `deep-in-system.sha1`
    *   `README.md`
*   **Vous utiliserez votre clé SSH pour l'audit de l'utilisateur `luffy` et votre mot de passe personnalisé pour l'audit des autres parties (utilisateur `zoro`, FTP `nami`) !**

Cette feuille de route couvre les principales étapes et exigences du projet selon les sources fournies. Bonne chance !