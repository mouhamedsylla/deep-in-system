# Configuration SSH Multi-Utilisateur

## 1. Configuration Serveur SSH

### Fichier principal : `/etc/ssh/sshd_config`

```bash
# Sécurité de base
Port 22
Protocol 2
PermitRootLogin no
MaxAuthTries 3
MaxSessions 10

# Méthodes d'authentification
PubkeyAuthentication yes
PasswordAuthentication yes
PermitEmptyPasswords no
ChallengeResponseAuthentication no

# Configuration par utilisateur
Match User admin,dev1,dev2
    PasswordAuthentication no
    PubkeyAuthentication yes

Match User client1,client2
    PasswordAuthentication yes
    PubkeyAuthentication no
    ForceCommand /bin/bash -l

Match User backup
    PasswordAuthentication no
    PubkeyAuthentication yes
    ForceCommand /usr/local/bin/backup-only
```

## 2. Méthodes de Connexion

### A. Authentification par Clé SSH

**Génération de clés :**
```bash
# RSA 4096
ssh-keygen -t rsa -b 4096 -f ~/.ssh/user_key -C "user@server"

# ED25519 (recommandé)
ssh-keygen -t ed25519 -f ~/.ssh/user_key -C "user@server"
```

**Déploiement sur serveur :**
```bash
# Méthode automatique
ssh-copy-id -i ~/.ssh/user_key.pub user@server

# Méthode manuelle
cat ~/.ssh/user_key.pub | ssh user@server "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

### B. Authentification par Mot de Passe

```bash
# Connexion simple
ssh user@server

# Avec port spécifique
ssh -p 2222 user@server
```

### C. Authentification Multi-Facteur

```bash
# Dans sshd_config
AuthenticationMethods publickey,password publickey,keyboard-interactive
```

## 3. Configuration Client

### Fichier `~/.ssh/config`

```bash
# Configuration globale
Host *
    ServerAliveInterval 60
    ServerAliveCountMax 3
    HashKnownHosts yes

# Serveur production
Host prod
    HostName prod.example.com
    User admin
    Port 22
    IdentityFile ~/.ssh/prod_key
    IdentitiesOnly yes

# Serveur développement
Host dev
    HostName dev.example.com
    User developer
    Port 2222
    IdentityFile ~/.ssh/dev_key
    LocalForward 8080 localhost:80

# Serveur client (mot de passe)
Host client-server
    HostName client.example.com
    User client1
    PreferredAuthentications password
    PubkeyAuthentication no
```

## 4. Gestion Multi-Utilisateur

### Création des utilisateurs

```bash
# Créer utilisateur avec home
sudo useradd -m -s /bin/bash username
sudo passwd username

# Créer utilisateur système (sans home)
sudo useradd -r -s /bin/false service-user
```

### Configuration des permissions

```bash
# Permissions SSH standard
sudo mkdir -p /home/username/.ssh
sudo chmod 700 /home/username/.ssh
sudo chown username:username /home/username/.ssh

# Fichier authorized_keys
sudo chmod 600 /home/username/.ssh/authorized_keys
sudo chown username:username /home/username/.ssh/authorized_keys
```

### Groupes et accès

```bash
# Créer groupe SSH
sudo groupadd ssh-users

# Ajouter utilisateurs au groupe
sudo usermod -a -G ssh-users username

# Limiter l'accès SSH dans sshd_config
AllowGroups ssh-users
```

## 5. Tunnels et Redirections

### Port Forwarding

```bash
# Local (client vers serveur)
ssh -L 8080:localhost:80 user@server

# Remote (serveur vers client)
ssh -R 8080:localhost:80 user@server

# Dynamic (SOCKS proxy)
ssh -D 1080 user@server
```

### Configuration persistante

```bash
# Dans ~/.ssh/config
Host tunnel-server
    HostName server.example.com
    User admin
    LocalForward 8080 localhost:80
    RemoteForward 9090 localhost:3000
    DynamicForward 1080
```

## 6. Sécurité Avancée

### Fail2Ban

```bash
# Installation
sudo apt install fail2ban

# Configuration /etc/fail2ban/jail.local
[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 600
```

### Clés par environnement

```bash
# Structure des clés
~/.ssh/
├── personal_key      # Clé personnelle
├── work_key         # Clé professionnelle  
├── server1_key      # Clé serveur 1
├── server2_key      # Clé serveur 2
└── config           # Configuration
```

## 7. Scripts d'Automatisation

### Déploiement de clés

```bash
#!/bin/bash
# deploy-keys.sh
USERS=("user1" "user2" "user3")
SERVER="your.server.com"

for user in "${USERS[@]}"; do
    echo "Déploiement pour $user"
    ssh-copy-id -i ~/.ssh/${user}_key.pub $user@$SERVER
done
```

### Connexion rapide

```bash
# Alias dans ~/.bashrc
alias ssh-prod='ssh -F ~/.ssh/config-prod'
alias ssh-dev='ssh -F ~/.ssh/config-dev'
alias ssh-client='ssh -F ~/.ssh/config-client'
```

## 8. Monitoring et Logs

### Logs SSH

```bash
# Logs en temps réel
sudo tail -f /var/log/auth.log

# Connexions réussies
sudo grep "Accepted" /var/log/auth.log

# Tentatives échouées
sudo grep "Failed" /var/log/auth.log
```

### Statistiques

```bash
# Utilisateurs connectés
who
w

# Connexions SSH actives
ss -tunap | grep :22
```

## 9. Redémarrage et Test

```bash
# Tester la configuration
sudo sshd -t

# Redémarrer SSH
sudo systemctl restart sshd

# Tester les connexions
ssh -v user@server  # Mode verbose pour debug
```

## 10. Dépannage Courant

### Problèmes de permissions

```bash
# Fixer les permissions
sudo chmod 700 ~/.ssh
sudo chmod 600 ~/.ssh/authorized_keys
sudo chmod 600 ~/.ssh/private_key
sudo chmod 644 ~/.ssh/public_key
```

### Debug connexion

```bash
# Client verbose
ssh -vvv user@server

# Logs serveur
sudo tail -f /var/log/auth.log
```

Cette configuration permet de gérer efficacement un système multi-utilisateur avec différentes méthodes d'authentification selon les besoins de sécurité de chaque utilisateur.