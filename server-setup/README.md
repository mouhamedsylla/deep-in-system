# Projet : Mise en place d’un serveur Ubuntu automatisé avec Vagrant & Ansible

## 📌 Introduction

L’objectif de ce projet est de déployer automatiquement un serveur **Ubuntu Server** avec :

* Un environnement sécurisé (firewall, désactivation de l’accès root, port SSH personnalisé).
* Un serveur web **Nginx** configuré pour héberger **WordPress**.
* Une base de données **MySQL/MariaDB**.
* Le support de **PHP-FPM**.
* Un accès **FTP** pour la gestion des fichiers.

L’automatisation est réalisée avec **Vagrant** (gestion de la VM) et **Ansible** (provisionnement).

---

## ⚙️ Étapes du projet

### 1. Création de la VM avec Vagrant

* OS : Ubuntu Server LTS
* Disque : **30 Go**, partitionné comme suit :

  * `/` → 15 Go
  * `swap` → 4 Go
  * `/home` → 5 Go
  * `/backup` → 6 Go
* Hostname défini sous la forme : `{username}-host`.
* User principal = login de l’utilisateur.

Le fichier `Vagrantfile` configure la machine, notamment :

* RAM, CPU
* Réseau (NAT + Host-only)
* Provisionnement automatique avec Ansible

### 2. Provisionnement avec Ansible

Un playbook Ansible configure automatiquement les services :

#### Sécurité & SSH

* Installation et configuration de **sudo** (remplacement de root).
* Désactivation de la connexion **root** via SSH :

  ```ini
  PermitRootLogin no
  ```
* Changement du port SSH vers **2222** :

  ```ini
  Port 2222
  ```
* Redémarrage du service SSH après modification.

#### Pare-feu (UFW)

* Activation de **UFW**.
* Politique par défaut :

  * `deny incoming`
  * `allow outgoing`
* Autorisation des ports nécessaires uniquement :

  * **2222** (SSH)
  * **80** (HTTP - Nginx)
  * **21** (FTP)

👉 Chaque port ouvert est **justifié** dans l’audit.

#### Nginx + PHP

* Installation de **Nginx**.
* Installation de **PHP-FPM** et modules nécessaires (`php-mysql`, `php-curl`, etc.).
* Configuration du site par défaut dans `/etc/nginx/sites-available/default`.
* Test de configuration puis redémarrage de Nginx.

#### Base de données

* Installation de **MySQL/MariaDB**.
* Sécurisation de l’installation (`mysql_secure_installation`).
* Création d’une base et d’un utilisateur pour **WordPress**.

#### WordPress

* Téléchargement et déploiement de **WordPress** dans `/var/www/html`.
* Attribution des permissions correctes à l’utilisateur `www-data`.

#### FTP

* Installation d’un serveur FTP (ex. **vsftpd**).
* Configuration sécurisée pour autoriser uniquement l’utilisateur.
* Firewall ouvert sur le port **21**.

---

## 🔒 Justification des choix de sécurité

1. **Désactivation de root** : évite les attaques directes sur le compte root.
2. **Sudo** : permet un contrôle fin des permissions.
3. **Port SSH personnalisé (2222)** : réduit le bruit des scans automatiques.
4. **Pare-feu restrictif** : seuls les services nécessaires sont accessibles.
5. **Sécurisation MySQL** : suppression des accès anonymes et des bases de test.

---

## 📑 Audit final

* **Ports ouverts** : 2222 (SSH), 80 (HTTP), 21 (FTP).
* **Services actifs** : Nginx, PHP-FPM, MySQL, vsftpd.
* **WordPress** : déployé et fonctionnel.
* **Root SSH** : désactivé, sudo utilisé.

---

## 🚀 Conclusion

Ce projet a permis de :

* Comprendre la configuration manuelle d’un serveur Linux.
* Automatiser toutes les étapes avec **Vagrant** et **Ansible**.
* Appliquer les bonnes pratiques de **sécurité système**.
* Déployer un environnement web prêt à l’emploi pour WordPress.
