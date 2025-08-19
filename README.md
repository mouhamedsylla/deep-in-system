# Deep-in-System : Documentation Complète
## Administration d'un Serveur Ubuntu avec Services Multi-Utilisateurs

### Table des Matières
1. [Vue d'ensemble du Projet](#vue-densemble-du-projet)
2. [Installation et Configuration Initiale](#installation-et-configuration-initiale)
3. [Configuration Réseau](#configuration-réseau)
4. [Sécurité et SSH](#sécurité-et-ssh)
5. [Gestion des Utilisateurs](#gestion-des-utilisateurs)
6. [Serveur FTP](#serveur-ftp)
7. [Base de Données MySQL](#base-de-données-mysql)
8. [WordPress](#wordpress)
9. [Système de Sauvegarde](#système-de-sauvegarde)
10. [Tests et Vérifications](#tests-et-vérifications)
11. [Bonus et Extensions](#bonus-et-extensions)

---

## Vue d'ensemble du Projet

Ce projet consiste à administrer un serveur Linux Ubuntu en configurant la sécurité, le réseau et plusieurs services populaires. L'objectif est d'acquérir une première expérience dans la configuration d'un serveur Ubuntu en production.

### Architecture du Système Final
```
Serveur Ubuntu 24.04 LTS (mouhamsylla-host)
├── Interface enp0s3 (NAT) : 10.0.2.15/24 → Internet
├── Interface enp0s8 (Host-Only) : 192.168.56.100/24 → Accès local
├── SSH Service (Port 2222)
│   ├── ahmed (clé SSH) - utilisateur principal
│   ├── luffy (clé SSH) - sudoer
│   └── zoro (mot de passe) - utilisateur standard
├── FTP Service (Port 21)
│   └── nami (accès /backup en lecture seule)
├── MySQL Server (accès local uniquement)
├── WordPress (http://192.168.56.100/)
└── Système de sauvegarde automatique (cron)
```

### Partitionnement du Disque (30GB)
- **swap** : 4GB - Mémoire virtuelle
- **/** : 15GB - Système racine
- **/home** : 5GB - Répertoires utilisateurs
- **/backup** : 6GB - Sauvegardes

---

## Installation et Configuration Initiale

### 1. Installation Ubuntu Server 24.04 LTS

**Configuration VM :**
- Disque : 30GB
- RAM : Minimum 2GB recommandé
- CPU : 2 cœurs recommandé
- Réseau : 2 interfaces (NAT + Host-Only)

**Paramètres installés :**
- Hostname : `mouhamsylla-host`
- Utilisateur principal : `ahmed`
- SSH activé avec clé publique
- Partitionnement personnalisé selon les exigences

### 2. Vérification Post-Installation

```bash
# Vérifier le hostname
hostname
hostnamectl

# Vérifier les partitions
df -h
lsblk

# Vérifier les interfaces réseau
ip addr show
```

**Résultat attendu :**
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        15G  2.1G   12G  16% /
/dev/sda2       5.0G   40M  4.7G   1% /home
/dev/sda3       6.0G   24M  5.7G   1% /backup
[SWAP]          4.0G    0B  4.0G   0% [SWAP]
```

---

## Configuration Réseau

### 1. Configuration Netplan Actuelle

Le fichier `/etc/netplan/00-installer-config.yaml` :

```yaml
network:
  version: 2
  ethernets:
    enp0s3:  # Interface NAT pour Internet
      dhcp4: false
      dhcp6: false
      accept-ra: false
      link-local: []
      addresses:
        - 10.0.2.15/24
      routes:
        - to: default
          via: 10.0.2.2
      nameservers:
        addresses: [8.8.8.8, 1.1.1.1]

    enp0s8:  # Interface Host-Only pour accès local
      dhcp4: false
      addresses:
        - 192.168.56.100/24
```

### 2. Application de la Configuration

```bash
# Tester la configuration
sudo netplan try

# Appliquer la configuration
sudo netplan apply

# Vérifier la connectivité
ping -c 5 google.com
```

**Explication des paramètres :**
- `dhcp4: false` : Désactive l'attribution IP automatique
- `addresses` : Définit les adresses IP statiques
- `routes` : Configure la passerelle par défaut
- `nameservers` : Serveurs DNS (Google DNS + Cloudflare)

### 3. Vérification de la Configuration

```bash
# Vérifier les routes
ip route show

# Vérifier la résolution DNS
nslookup google.com

# Tester la connectivité
curl -I google.com
```

---

## Sécurité et SSH

### 1. Configuration SSH Sécurisée

#### Modification du Port SSH

```bash
# Sauvegarder la configuration originale
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup

# Éditer la configuration
sudo nano /etc/ssh/sshd_config
```

**Modifications dans `/etc/ssh/sshd_config` :**
```bash
# Changer le port par défaut
Port 2222

# Désactiver l'accès root distant
PermitRootLogin no

# Configuration de sécurité renforcée
PasswordAuthentication yes  # Activé pour zoro
PubkeyAuthentication yes    # Activé pour ahmed et luffy
PermitEmptyPasswords no
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2

# Utilisateurs autorisés (optionnel)
AllowUsers ahmed luffy zoro
```

#### Configuration Utilisateur-Spécifique

```bash
# Ajout en fin de fichier sshd_config
# Configuration différenciée par utilisateur
Match User ahmed,luffy
    PasswordAuthentication no
    PubkeyAuthentication yes

Match User zoro
    PasswordAuthentication yes
    PubkeyAuthentication no
```

#### Redémarrage du Service SSH

```bash
# Tester la configuration
sudo sshd -t

# Redémarrer le service
sudo systemctl restart sshd

# Vérifier le statut
sudo systemctl status sshd
```

### 2. Configuration du Firewall UFW

```bash
# Activer UFW
sudo ufw enable

# Règle par défaut : bloquer tout entrant
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Autoriser SSH sur le nouveau port
sudo ufw allow 2222/tcp

# Autoriser HTTP pour WordPress
sudo ufw allow 80/tcp

# Autoriser FTP
sudo ufw allow 21/tcp

# Vérifier les règles
sudo ufw status verbose
```

**Justification des ports ouverts :**
- **2222/tcp** : SSH (accès administratif sécurisé)
- **80/tcp** : HTTP (WordPress accessible via web)
- **21/tcp** : FTP (accès aux sauvegardes pour nami)

---

## Gestion des Utilisateurs

### 1. Utilisateur `luffy` (SSH + Sudo)

#### Création de l'Utilisateur

```bash
# Créer l'utilisateur avec répertoire home
sudo useradd -m -s /bin/bash luffy

# Ajouter aux groupes sudo et ssh
sudo usermod -aG sudo luffy

# Définir un mot de passe temporaire
sudo passwd luffy
```

#### Configuration SSH par Clé

```bash
# Passer en tant que luffy
sudo su - luffy

# Créer le répertoire SSH
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Générer la paire de clés (sur la machine cliente)
ssh-keygen -t ed25519 -f ~/.ssh/luffy_key -C "luffy@mouhamsylla-host"

# Copier la clé publique sur le serveur
ssh-copy-id -i ~/.ssh/luffy_key.pub -p 2222 luffy@192.168.56.100
```

#### Finalisation des Permissions

```bash
# Sur le serveur, sécuriser les permissions
sudo chmod 600 /home/luffy/.ssh/authorized_keys
sudo chown luffy:luffy /home/luffy/.ssh/authorized_keys
```

### 2. Utilisateur `zoro` (Mot de Passe Uniquement)

```bash
# Créer l'utilisateur
sudo useradd -m -s /bin/bash zoro

# Définir le mot de passe
sudo passwd zoro

# Vérifier que zoro n'a pas de privilèges sudo
groups zoro
```

### 3. Utilisateur FTP `nami`

```bash
# Créer l'utilisateur nami
sudo useradd -m -s /bin/bash nami

# Définir le mot de passe
sudo passwd nami

# Configurer l'accès limité au répertoire /backup
sudo usermod -d /backup nami
```

### 4. Tests des Accès Utilisateurs

```bash
# Test connexion luffy (clé SSH)
ssh -i ~/.ssh/luffy_key -p 2222 luffy@192.168.56.100

# Test privilèges sudo luffy
sudo whoami  # Doit retourner "root"

# Test connexion zoro (mot de passe)
ssh -p 2222 zoro@192.168.56.100

# Test limitation zoro
sudo whoami  # Doit échouer
```

---

## Serveur FTP

### 1. Installation et Configuration vsftpd

```bash
# Installation du serveur FTP
sudo apt update
sudo apt install vsftpd -y

# Sauvegarder la configuration originale
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.backup
```

### 2. Configuration Principale

**Contenu de `/etc/vsftpd.conf` :**
```bash
# Configuration de base
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=NO
local_umask=022

# Sécurité et logging
dirmessage_enable=YES
use_localtime=YES
xferlog_enable=YES
connect_from_port_20=YES
xferlog_std_format=YES

# Configuration chroot (isolation utilisateurs)
chroot_local_user=YES
secure_chroot_dir=/var/run/vsftpd/empty
allow_writeable_chroot=YES

# Répertoire racine FTP
local_root=/backup

# SSL (désactivé pour ce projet)
pam_service_name=vsftpd
rsa_cert_file=/etc/ssl/certs/ssl-cert-snakeoil.pem
rsa_private_key_file=/etc/ssl/private/ssl-cert-snakeoil.key
ssl_enable=NO

# Limitation d'utilisateurs
userlist_enable=YES
userlist_file=/etc/vsftpd.userlist
userlist_deny=NO
```

### 3. Configuration des Utilisateurs Autorisés

```bash
# Créer la liste des utilisateurs FTP autorisés
echo "nami" | sudo tee /etc/vsftpd.userlist

# Vérifier le contenu
cat /etc/vsftpd.userlist
```

### 4. Configuration des Permissions

```bash
# Configurer les permissions sur /backup
sudo chmod 755 /backup
sudo chown root:nami /backup

# Assurer que nami peut lire les fichiers de sauvegarde
sudo chmod -R 644 /backup/*
sudo find /backup -type d -exec chmod 755 {} \;
```

### 5. Démarrage du Service

```bash
# Redémarrer vsftpd
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd

# Vérifier le statut
sudo systemctl status vsftpd

# Autoriser FTP dans le firewall
sudo ufw allow 21/tcp
```

### 6. Test du Serveur FTP

```bash
# Test de connexion
ftp 192.168.56.100

# Dans la session FTP
Name: nami
Password: [mot_de_passe_nami]
ftp> ls                    # Lister les fichiers
ftp> pwd                   # Répertoire courant (/backup)
ftp> get fichier.txt       # Télécharger (doit fonctionner)
ftp> put test.txt          # Upload (doit ÉCHOUER - lecture seule)
ftp> quit
```

---

## Base de Données MySQL

### 1. Installation de MySQL Server

```bash
# Installation
sudo apt install mysql-server -y

# Vérifier le statut
sudo systemctl status mysql
```

### 2. Sécurisation de MySQL

```bash
# Lancer le script de sécurisation
sudo mysql_secure_installation
```

**Réponses recommandées :**
- Validate password component: `No` (pour ce projet d'apprentissage)
- Remove anonymous users: `Yes`
- Disallow root login remotely: `Yes`
- Remove test database: `Yes`
- Reload privilege tables: `Yes`

### 3. Configuration de Sécurité

**Éditer `/etc/mysql/mysql.conf.d/mysqld.cnf` :**
```bash
# Éditer le fichier de configuration
sudo nano /etc/mysql/mysql.conf.d/mysqld.cnf
```

**Modifications importantes :**
```ini
# Lier MySQL à localhost uniquement (sécurité)
bind-address = 127.0.0.1
mysqlx-bind-address = 127.0.0.1

# Désactiver le networking distant
skip-networking
```

### 4. Création de l'Utilisateur WordPress

```bash
# Se connecter à MySQL
sudo mysql -u root -p

# Dans MySQL - Créer la base avec charset UTF8MB4
CREATE DATABASE wordpress_db DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE USER 'wp_user'@'localhost' IDENTIFIED BY 'MotDePasseSecurise123!';
GRANT ALL PRIVILEGES ON wordpress_db.* TO 'wp_user'@'localhost';
FLUSH PRIVILEGES;

# Vérifier la création
SHOW DATABASES;
SELECT User, Host FROM mysql.user WHERE User='wp_user';
EXIT;
```

**Explication des modifications :**
- Nom utilisateur : `wp_user` (plus court et conventionnel)
- Mot de passe fort : `MotDePasseSecurise123!`
- Charset UTF8MB4 : Support complet Unicode (emojis, etc.)

### 5. Vérification de la Sécurité MySQL

```bash
# Vérifier que MySQL écoute uniquement sur localhost
ss -tlnp | grep mysql
# Résultat attendu : 127.0.0.1:3306

# Test de connexion avec le nouvel utilisateur
mysql -u wp_user -p wordpress_db
```

---

## WordPress

### 1. Installation du Serveur Web Nginx et PHP

```bash
# Installation de Nginx et PHP
sudo apt update
sudo apt install nginx php-fpm php-mysql php-curl php-gd php-mbstring php-xml php-xmlrpc php-soap php-intl php-zip -y

# Démarrer et activer les services
sudo systemctl start nginx
sudo systemctl enable nginx
sudo systemctl start php8.1-fpm
sudo systemctl enable php8.1-fpm
```

### 2. Téléchargement et Installation de WordPress

```bash
# Télécharger WordPress
cd /tmp
wget https://wordpress.org/latest.tar.gz
tar xzf latest.tar.gz

# Copier vers le répertoire web
sudo mv wordpress/* /var/www/html/

# Configurer les permissions
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 755 /var/www/html/
```

### 3. Configuration de WordPress

```bash
# Créer le fichier de configuration
cd /var/www/html/
sudo cp wp-config-sample.php wp-config.php

# Éditer la configuration
sudo nano wp-config.php
```

**Modifications dans `wp-config.php` :**
```php
// Configuration de la base de données
define('DB_NAME', 'wordpress_db');
define('DB_USER', 'wp_user');
define('DB_PASSWORD', 'MotDePasseSecurise123!');
define('DB_HOST', 'localhost');

// Clés de sécurité (générer sur https://api.wordpress.org/secret-key/1.1/salt/)
define('AUTH_KEY',         'your-unique-auth-key');
define('SECURE_AUTH_KEY',  'your-unique-secure-auth-key');
// ... (ajouter toutes les clés générées)

// Préfixe de table
$table_prefix = 'wp_';
```

### 4. Configuration Nginx pour WordPress

**Éditer `/etc/nginx/sites-available/default` :**
```bash
sudo nano /etc/nginx/sites-available/default
```

**Configuration Nginx :**
```nginx
server {
    listen 80;
    server_name _;
    root /var/www/html;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$args;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
    }

    # Sécurité wp-config.php
    location ~ /wp-config.php {
        deny all;
    }

    location ~ /\.ht {
        deny all;
    }
}
```

```bash
# Tester et redémarrer Nginx
sudo nginx -t
sudo systemctl restart nginx
```

### 5. Finalisation de l'Installation

```bash
# Accéder à WordPress via navigateur
# http://192.168.56.100/

# Suivre l'assistant d'installation WordPress
# - Titre du site
# - Nom d'utilisateur admin
# - Mot de passe admin
# - Email
```

---

## Système de Sauvegarde

### 1. Préparation du Répertoire de Sauvegarde

```bash
# Assurer que /backup appartient à nami pour l'accès FTP
sudo chown nami:nami /backup
sudo chmod 755 /backup

# Créer un lien symbolique dans le home de nami (optionnel)
sudo ln -s /backup /home/nami/backup
sudo chown -h nami:nami /home/nami/backup
```

### 2. Script de Sauvegarde Amélioré

**Créer `/usr/local/bin/wordpress_backup.sh` :**
```bash
sudo nano /usr/local/bin/wordpress_backup.sh
```

**Contenu du script (version améliorée) :**
```bash
#!/bin/bash

# Configuration
DB_NAME="wordpress_db"
DB_USER="wp_user"
DB_PASS="MotDePasseSecurise123!"
BACKUP_DIR="/backup"
LOG_FILE="/var/log/backup.log"

# Générer nom avec date formatée
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="wordpress_backup_${DATE}.tar.gz"
SQL_FILE="wordpress_db_${DATE}.sql"

# Fonction de logging améliorée
write_log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Début de la sauvegarde
write_log "Début sauvegarde WordPress"

# Dump de la base de données
if mysqldump -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" > "/tmp/$SQL_FILE" 2>/dev/null; then
    write_log "Dump de la base créé: $SQL_FILE"
else
    write_log "ERREUR: Échec du dump de la base de données"
    exit 1
fi

# Créer l'archive tar.gz
if tar -czf "$BACKUP_DIR/$BACKUP_FILE" -C /tmp "$SQL_FILE" 2>/dev/null; then
    write_log "Archive créée avec succès: $BACKUP_FILE"
    
    # Nettoyer le fichier SQL temporaire
    rm "/tmp/$SQL_FILE"
    
    # Définir les permissions pour l'accès FTP nami
    chown nami:nami "$BACKUP_DIR/$BACKUP_FILE"
    chmod 644 "$BACKUP_DIR/$BACKUP_FILE"
    
    # Afficher la taille du fichier
    BACKUP_SIZE=$(du -h "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
    write_log "Taille du fichier: $BACKUP_SIZE - SAUVEGARDE RÉUSSIE"
    
    # Nettoyage automatique (garder 7 jours)
    find "$BACKUP_DIR" -name "wordpress_backup_*.tar.gz" -mtime +7 -delete 2>/dev/null
    write_log "Nettoyage des anciennes sauvegardes terminé"
    
else
    write_log "ERREUR: Échec de la création de l'archive"
    rm "/tmp/$SQL_FILE" 2>/dev/null
    exit 1
fi
```

**Avantages de cette version :**
- Gestion d'erreurs plus robuste
- Noms de fichiers avec date lisible
- Permissions automatiques pour nami
- Nettoyage automatique des anciennes sauvegardes
- Logs détaillés avec taille des fichiers

### 2. Configuration du Script

```bash
# Rendre le script exécutable
sudo chmod +x /usr/local/bin/wordpress_backup.sh

# Créer le fichier de log
sudo touch /var/log/backup.log
sudo chmod 644 /var/log/backup.log

# Test manuel du script
sudo /usr/local/bin/wordpress_backup.sh
```

### 3. Configuration du Cron Job

```bash
# Éditer la crontab root
sudo crontab -e

# Ajouter la tâche quotidienne à minuit
0 0 * * * /usr/local/bin/wordpress_backup.sh
```

**Explication du cron :**
- `0 0 * * *` : Tous les jours à 00:00
- Le script sera exécuté automatiquement chaque jour

### 4. Vérification des Sauvegardes

```bash
# Vérifier les sauvegardes créées
ls -la /backup/

# Vérifier les logs
tail -f /var/log/backup.log

# Test d'accès FTP aux sauvegardes
ftp 192.168.56.100
# Se connecter avec nami et télécharger une sauvegarde
```

---

## Tests et Vérifications

### 1. Tests SSH Multi-Utilisateurs

```bash
# Test ahmed (clé SSH)
ssh -i ~/.ssh/id_rsa -p 2222 ahmed@192.168.56.100
sudo whoami  # Doit fonctionner

# Test luffy (clé SSH + sudo)
ssh -i ~/.ssh/luffy_key -p 2222 luffy@192.168.56.100
sudo whoami  # Doit fonctionner

# Test zoro (mot de passe seulement)
ssh -p 2222 zoro@192.168.56.100
sudo whoami  # Doit échouer

# Test restrictions
ssh -p 2222 luffy@192.168.56.100  # Sans clé, doit échouer
ssh -i ~/.ssh/luffy_key -p 2222 zoro@192.168.56.100  # Avec clé, doit échouer
```

### 2. Tests du Serveur FTP

```bash
# Test de connexion et fonctionnalités
ftp 192.168.56.100
Name: nami
Password: [mot_de_passe]

ftp> pwd                    # Doit afficher /backup
ftp> ls                     # Lister les sauvegardes
ftp> get wordpress_db_backup_[date].tar.gz  # Téléchargement OK
ftp> put test.txt           # Doit échouer (lecture seule)
ftp> mkdir testdir          # Doit échouer
ftp> delete backup.tar.gz   # Doit échouer
ftp> quit
```

### 3. Tests WordPress

```bash
# Test accès web
curl -I http://192.168.56.100/

# Test sécurité wp-config avec Nginx
curl -I http://192.168.56.100/wp-config.php  # Doit retourner 403 Forbidden

# Test fonctionnalité (via navigateur)
# - Accès à http://192.168.56.100/
# - Connexion admin
# - Création d'un article
# - Création d'un utilisateur
```

### 4. Tests MySQL

```bash
# Test accès local uniquement
mysql -u wp_user -p -h localhost wordpress_db  # Doit fonctionner

# Test restriction d'accès distant (depuis autre machine)
mysql -u wp_user -p -h 192.168.56.100 wordpress_db  # Doit échouer
```

### 5. Tests du Système de Sauvegarde

```bash
# Test manuel du script
sudo /usr/local/bin/wordpress_backup.sh

# Vérifier la création du fichier
ls -la /backup/wordpress_backup_*.tar.gz

# Vérifier les logs
tail /var/log/backup.log

# Test de récupération
cd /tmp
tar -xzf /backup/wordpress_backup_[date].tar.gz
mysql -u wp_user -p wordpress_db < wordpress_db_[date].sql
```

### 6. Test Accès FTP aux Sauvegardes

```bash
# Connexion FTP
ftp 192.168.56.100
Name: nami
Password: [mot_de_passe_nami]

# Dans la session FTP
ftp> ls                                        # Voir les sauvegardes
ftp> get wordpress_backup_[date].tar.gz        # Télécharger une sauvegarde
ftp> quit
```

### 7. Tests Réseau et Sécurité

```bash
# Test connectivité Internet
ping -c 5 google.com

# Vérifier les ports ouverts
sudo netstat -tlnp | grep -E "(2222|80|21|3306)"

# Vérifier le firewall
sudo ufw status verbose

# Test depuis l'extérieur (machine hôte)
nmap -p 2222,80,21 192.168.56.100

# Test sécurité MySQL (ne doit pas être accessible de l'extérieur)
ss -tlnp | grep mysql  # Doit montrer 127.0.0.1:3306 uniquement
```

---

## Configuration Finale et Maintenance

### Commandes de Diagnostic Système

```bash
# État des services
sudo systemctl status ssh
sudo systemctl status nginx
sudo systemctl status php8.1-fpm
sudo systemctl status mysql
sudo systemctl status vsftpd

# Utilisation des ressources
df -h
free -h
top

# Logs système
sudo journalctl -f
tail -f /var/log/auth.log
tail -f /var/log/nginx/error.log
tail -f /var/log/backup.log
```

### Sauvegarde de Configuration

```bash
# Script de sauvegarde des configurations importantes
#!/bin/bash
BACKUP_CONFIG_DIR="/backup/configs_$(date +%Y%m%d)"
mkdir -p $BACKUP_CONFIG_DIR

# Sauvegarder les configurations importantes
cp /etc/ssh/sshd_config $BACKUP_CONFIG_DIR/
cp /etc/vsftpd.conf $BACKUP_CONFIG_DIR/
cp /etc/nginx/sites-available/default $BACKUP_CONFIG_DIR/
cp /etc/mysql/mysql.conf.d/mysqld.cnf $BACKUP_CONFIG_DIR/
cp /var/www/html/wp-config.php $BACKUP_CONFIG_DIR/
cp /etc/netplan/*.yaml $BACKUP_CONFIG_DIR/
cp /usr/local/bin/wordpress_backup.sh $BACKUP_CONFIG_DIR/

# Créer l'archive
tar -czf /backup/system_config_$(date +%Y%m%d).tar.gz -C /backup configs_$(date +%Y%m%d)
rm -rf $BACKUP_CONFIG_DIR

echo "Configuration sauvegardée dans /backup/system_config_$(date +%Y%m%d).tar.gz"
```

---

## Résumé et Points Clés

### Architecture Finale Implémentée

| Service | Port | Utilisateurs | Sécurité | Statut |
|---------|------|--------------|----------|---------|
| SSH | 2222 | ahmed (clé), luffy (clé), zoro (mdp) | Clés + restrictions | ✅ |
| FTP | 21 | nami (lecture seule /backup) | Chroot + userlist | ✅ |
| Nginx | 80 | WordPress public | wp-config protégé | ✅ |
| MySQL | 3306 | wp_user (local) | Bind localhost | ✅ |

### Fonctionnalités Implémentées

- ✅ **VM Ubuntu 24.04 LTS** avec partitionnement requis (swap:4G, /:15G, /home:5G, /backup:6G)
- ✅ **Réseau statique** NAT (10.0.2.15/24) + Host-Only (192.168.56.100/24)
- ✅ **SSH sécurisé** port 2222, authentification différenciée par utilisateur
- ✅ **Firewall UFW** avec règles justifiées (2222, 80, 21)
- ✅ **3 utilisateurs SSH** : ahmed/luffy (clés) + zoro (mdp), luffy avec sudo
- ✅ **Serveur FTP vsftpd** : nami avec accès lecture seule /backup
- ✅ **MySQL sécurisé** : accès localhost, utilisateur dédié wp_user
- ✅ **WordPress + Nginx** : site fonctionnel, wp-config.php protégé
- ✅ **Sauvegarde automatique** : cron quotidien 00:00, logs détaillés

### Sécurité Implémentée

- **SSH** : Port non-standard, authentification par clé, restrictions utilisateur
- **Firewall** : UFW actif, règles restrictives, ports justifiés
- **MySQL** : Bind localhost, pas d'accès root distant, utilisateur dédié
- **FTP** : vsftpd sécurisé, chroot, lecture seule, userlist
- **WordPress** : wp-config.php protégé par Nginx, utilisateur MySQL dédié
- **Logs** : Audit SSH, logs de sauvegarde, surveillance système

### Format des Sauvegardes

- **Nom** : `wordpress_backup_YYYY-MM-DD_HH-MM-SS.tar.gz`
- **Contenu** : Dump SQL complet de wordpress_db
- **Localisation** : `/backup/` (accessible via FTP nami)
- **Rétention** : 7 jours (nettoyage automatique)
- **Logs** : `/var/log/backup.log` avec timestamps

### Structure des Fichiers

```
/
├── var/www/html/                    # WordPress (Nginx)
├── backup/                          # Sauvegardes (accessible nami FTP)
│   ├── wordpress_backup_*.tar.gz    # Archives de sauvegarde
│   └── configs_*/                   # Sauvegardes configuration
├── var/log/backup.log               # Logs des sauvegardes
├── usr/local/bin/wordpress_backup.sh # Script de sauvegarde
├── etc/nginx/sites-available/default # Configuration Nginx
├── etc/vsftpd.conf                  # Configuration FTP
├── etc/ssh/sshd_config              # Configuration SSH
└── etc/netplan/                     # Configuration réseau
```

Le système est maintenant prêt pour la production avec toutes les fonctionnalités requises, une sécurité renforcée et des sauvegardes automatiques quotidiennes.-config.php protégé
- Logs d'audit et de sauvegarde