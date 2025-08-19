# 🚀 Guide de Survie Linux - Commandes Essentielles pour Administrateurs Système

## 📋 Table des Matières
- [Surveillance Système](#surveillance-système)
- [Gestion des Processus](#gestion-des-processus)
- [Gestion du Stockage](#gestion-du-stockage)
- [Réseau et Connectivité](#réseau-et-connectivité)
- [Gestion des Utilisateurs](#gestion-des-utilisateurs)
- [Logs et Debugging](#logs-et-debugging)
- [Services et Démons](#services-et-démons)
- [Sauvegardes et Archives](#sauvegardes-et-archives)
- [Sécurité](#sécurité)
- [Performance et Optimisation](#performance-et-optimisation)
- [Commandes d'Urgence](#commandes-durgence)

---

## 🔍 Surveillance Système

### Surveillance des Ressources
```bash
# Vue d'ensemble du système en temps réel
htop
# Alternative : top

# Utilisation des ressources système
iostat -x 1        # I/O statistics
vmstat 1          # Virtual memory statistics
sar -u 1 5        # CPU utilization

# Espace disque critique
df -h             # Espace disque par partition
du -sh /*         # Taille des répertoires racine
du -sh ./* | sort -hr  # Trier par taille décroissante

# Mémoire détaillée
free -h           # Utilisation mémoire
cat /proc/meminfo # Détails mémoire système
```

### Surveillance des Performances
```bash
# Load average et uptime
uptime
w                 # Utilisateurs connectés et load

# Processus gourmands
ps aux --sort=-%cpu | head -10  # Top CPU
ps aux --sort=-%mem | head -10  # Top Mémoire

# Surveillance réseau
iftop             # Trafic réseau par connexion
nethogs           # Utilisation réseau par processus
```

---

## ⚡ Gestion des Processus

### Contrôle des Processus
```bash
# Lister les processus
ps aux            # Tous les processus
ps -ef            # Format étendu
pgrep -l nginx    # Trouver processus par nom

# Tuer des processus
kill PID          # Arrêt normal
kill -9 PID       # Arrêt forcé
killall nginx     # Tuer tous les processus nginx
pkill -f "python script.py"  # Tuer par pattern

# Processus en arrière-plan
nohup commande &  # Exécuter en arrière-plan
jobs              # Lister les jobs
bg %1             # Mettre job 1 en arrière-plan
fg %1             # Ramener job 1 au premier plan
```

### Gestion Avancée
```bash
# Processus zombies
ps aux | grep -i zombie

# Processus par utilisateur
ps -u username

# Arbre des processus
pstree
pstree -p         # Avec PIDs
```

---

## 💾 Gestion du Stockage

### Analyse de l'Espace Disque
```bash
# Espace disque critique - à vérifier régulièrement !
df -h             # Vue d'ensemble
df -i             # Inodes (important !)

# Trouver les gros fichiers
find / -type f -size +100M 2>/dev/null
find /var/log -name "*.log" -size +50M

# Nettoyer l'espace disque
# Logs rotatifs
journalctl --vacuum-size=100M
journalctl --vacuum-time=7d

# Fichiers temporaires
du -sh /tmp /var/tmp
rm -rf /tmp/*
```

### Montage et Partitions
```bash
# Lister les montages
mount | column -t
lsblk             # Vue arborescente des disques

# Monter/démonter
mount /dev/sdb1 /mnt/backup
umount /mnt/backup
mount -a          # Monter selon /etc/fstab

# Vérifier les systèmes de fichiers
fsck /dev/sdb1    # Vérification système de fichiers
e2fsck -f /dev/sdb1  # Force check ext2/3/4
```

---

## 🌐 Réseau et Connectivité

### Diagnostic Réseau
```bash
# Connectivité de base
ping -c 4 google.com
ping6 -c 4 ipv6.google.com

# Tests de résolution DNS
nslookup google.com
dig google.com
host google.com

# Connectivité avancée
traceroute google.com
mtr google.com    # Traceroute continu

# Ports et connexions
netstat -tulpn    # Ports en écoute
ss -tulpn         # Alternative moderne à netstat
lsof -i :80       # Processus utilisant le port 80
```

### Configuration Réseau
```bash
# Informations interfaces
ip addr show      # Toutes les interfaces
ip route show     # Table de routage
ip link show      # État des interfaces

# Configuration temporaire
ip addr add 192.168.1.100/24 dev eth0
ip route add default via 192.168.1.1

# Statistiques réseau
cat /proc/net/dev
iftop -i eth0     # Trafic par interface
```

---

## 👥 Gestion des Utilisateurs

### Gestion des Comptes
```bash
# Informations utilisateurs
who               # Utilisateurs connectés
w                 # Utilisateurs et activité
last              # Historique des connexions
lastlog           # Dernière connexion par utilisateur

# Gestion des comptes
useradd -m -s /bin/bash username
usermod -aG sudo username  # Ajouter aux sudoers
passwd username   # Changer mot de passe
chage -l username # Politique de mot de passe

# Verrouillage/déverrouillage
usermod -L username  # Verrouiller
usermod -U username  # Déverrouiller
```

### Permissions et Propriétés
```bash
# Gestion des permissions - CRITIQUE !
chmod 755 fichier
chmod u+x,g-w,o-r fichier
chown user:group fichier
chown -R user:group repertoire/

# Permissions spéciales
chmod +t /tmp     # Sticky bit
chmod g+s repertoire  # SGID
find / -perm /4000 2>/dev/null  # Fichiers SUID
```

---

## 📝 Logs et Debugging

### Consultation des Logs
```bash
# Logs système essentiels
tail -f /var/log/syslog       # Logs système en temps réel
tail -f /var/log/auth.log     # Authentification
tail -f /var/log/apache2/error.log  # Erreurs web

# Journald (systemd)
journalctl -f              # Temps réel
journalctl -u nginx        # Service spécifique
journalctl --since "1 hour ago"
journalctl -p err          # Erreurs seulement
```

### Analyse et Recherche
```bash
# Recherche dans les logs
grep -r "error" /var/log/
grep -i "failed" /var/log/auth.log
zgrep "pattern" /var/log/*.gz  # Logs compressés

# Statistiques d'erreurs
awk '/error/ {print $1, $2, $3}' /var/log/syslog | sort | uniq -c
```

---

## 🔧 Services et Démons

### Gestion Systemd
```bash
# État des services
systemctl status nginx
systemctl is-active nginx
systemctl is-enabled nginx

# Contrôle des services
systemctl start nginx
systemctl stop nginx
systemctl restart nginx
systemctl reload nginx

# Activation/désactivation
systemctl enable nginx    # Démarrage automatique
systemctl disable nginx

# Services défaillants
systemctl --failed
systemctl list-units --state=failed
```

### Gestion Avancée
```bash
# Dépendances de services
systemctl list-dependencies nginx

# Journaux de service
journalctl -u nginx -f
journalctl -u nginx --since today

# Services par état
systemctl list-units --type=service --state=running
```

---

## 📦 Sauvegardes et Archives

### Archives Tar
```bash
# Création d'archives
tar -czf backup.tar.gz /home/user/  # Compressé gzip
tar -cjf backup.tar.bz2 /home/user/ # Compressé bzip2

# Extraction
tar -xzf backup.tar.gz
tar -tf backup.tar.gz   # Lister le contenu

# Sauvegarde incrémentale
tar -czf backup-$(date +%Y%m%d).tar.gz --newer-mtime="7 days ago" /home/
```

### Synchronisation avec rsync
```bash
# Sauvegarde locale
rsync -av --delete /source/ /destination/

# Sauvegarde distante
rsync -av -e ssh /local/path/ user@server:/remote/path/

# Avec exclusions
rsync -av --exclude="*.tmp" --exclude="cache/" /source/ /dest/

# Dry run (simulation)
rsync -av --dry-run /source/ /dest/
```

---

## 🔒 Sécurité

### Surveillance Sécurité
```bash
# Connexions suspectes
netstat -tulpn | grep ESTABLISHED
ss -tulpn | grep ESTABLISHED

# Tentatives de connexion échouées
grep "Failed password" /var/log/auth.log | tail -10
grep "Invalid user" /var/log/auth.log

# Processus suspects
ps aux | grep -v "\["  # Processus non-kernel
lsof -i               # Connexions réseau actives
```

### Durcissement
```bash
# Permissions critiques
find / -perm /4000 -exec ls -la {} \; 2>/dev/null  # SUID
find / -type f -perm 0777 2>/dev/null             # World writable

# Vérification intégrité
debsums -c           # Debian/Ubuntu
rpm -Va              # Red Hat/CentOS

# Firewall
ufw status verbose   # Ubuntu firewall
iptables -L -n       # Règles iptables
```

---

## 🚀 Performance et Optimisation

### Analyse Performance
```bash
# I/O disque
iotop               # I/O par processus
iostat -x 1         # Statistiques I/O

# CPU et charge
mpstat 1            # Statistiques CPU
pidstat 1           # Processus et CPU

# Mémoire
slabtop             # Utilisation kernel slab
pmap PID            # Mapping mémoire d'un processus
```

### Optimisation
```bash
# Cache système
echo 3 > /proc/sys/vm/drop_caches  # Vider les caches
sync                               # Synchroniser les écritures

# Priorités processus
nice -n 10 commande    # Lancer avec priorité basse
renice 10 PID          # Changer priorité existante
```

---

## 🆘 Commandes d'Urgence

### Récupération Système
```bash
# Mode de secours - Single user mode
# Au boot : ajouter 'single' ou '1' aux paramètres kernel

# Réparation système de fichiers
fsck -y /dev/sda1      # Auto-repair
e2fsck -f -y /dev/sda1 # Force check et repair

# Récupération espace disque critique
# Supprimer logs anciens
find /var/log -name "*.log" -mtime +30 -delete
journalctl --vacuum-size=50M

# Processus bloqués
echo 1 > /proc/sys/kernel/sysrq
echo f > /proc/sysrq-trigger  # OOM killer
```

### Diagnostic Rapide
```bash
# Check rapide système
df -h && free -h && uptime && who

# Services critiques
systemctl is-active sshd nginx apache2 mysql

# Réseau de base
ping -c 1 8.8.8.8 && echo "Internet OK" || echo "Problème réseau"

# Load critique
uptime | awk '{print "Load:", $(NF-2), $(NF-1), $NF}'
```

### Script de Diagnostic Express
```bash
#!/bin/bash
# diagnostic-express.sh
echo "=== DIAGNOSTIC SYSTÈME RAPIDE ==="
echo "Date: $(date)"
echo "Uptime: $(uptime)"
echo "Load: $(cat /proc/loadavg)"
echo "Mémoire libre: $(free -h | grep Mem | awk '{print $7}')"
echo "Espace disque critique:"
df -h | awk '$5 > 90 {print $0}'
echo "Services down:"
systemctl --failed --no-legend
echo "Dernières erreurs système:"
journalctl -p err --since "1 hour ago" --no-pager -n 5
```

---

## 🔧 Outils Indispensables

### Installation d'outils essentiels
```bash
# Ubuntu/Debian
apt update && apt install -y htop iotop nethogs ncdu tree lsof strace tcpdump

# CentOS/RHEL
yum install -y epel-release
yum install -y htop iotop nethogs ncdu tree lsof strace tcpdump

# Outils de monitoring avancés
# - htop : Gestionnaire de tâches amélioré
# - iotop : Monitoring I/O
# - nethogs : Monitoring réseau par processus
# - ncdu : Analyseur d'espace disque interactif
# - tree : Affichage arborescent
```

---

## 💡 Conseils de Pro

### Alias Utiles
```bash
# Ajoutez à ~/.bashrc
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias psg='ps aux | grep'
alias h='history'
alias c='clear'
```

### Raccourcis Clavier Essentiels
- `Ctrl+C` : Interrompre commande
- `Ctrl+Z` : Suspendre processus
- `Ctrl+L` : Effacer écran
- `Ctrl+R` : Recherche historique
- `Ctrl+A` : Début de ligne
- `Ctrl+E` : Fin de ligne
- `Ctrl+U` : Effacer ligne

---

## ⚠️ Règles d'Or de l'Admin

1. **TOUJOURS** faire une sauvegarde avant toute modification critique
2. **TESTER** les commandes destructives avec `--dry-run` quand disponible
3. **SURVEILLER** l'espace disque régulièrement (automatiser avec cron)
4. **DOCUMENTER** les changements importants
5. **GARDER** un terminal de secours ouvert lors de modifications réseau/SSH
6. **VÉRIFIER** les logs après chaque intervention
7. **MAINTENIR** les mises à jour système régulièrement

---

## 🎯 Checklist de Maintenance Hebdomadaire

- [ ] Vérifier l'espace disque : `df -h`
- [ ] Contrôler la charge système : `uptime`
- [ ] Examiner les logs d'erreur : `journalctl -p err --since "1 week ago"`
- [ ] Vérifier les services critiques : `systemctl --failed`
- [ ] Contrôler les connexions réseau suspectes
- [ ] Nettoyer les logs anciens
- [ ] Vérifier les sauvegardes
- [ ] Mettre à jour les paquets : `apt update && apt upgrade`

---

**💼 Ce guide est votre couteau suisse Linux ! Gardez-le à portée de main et n'hésitez pas à l'enrichir avec vos propres découvertes.**