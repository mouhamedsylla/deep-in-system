# README : Guide Complet pour Débuter avec Ansible

## Introduction

### Qu’est-ce qu’Ansible ?
Ansible est un **outil d’automatisation open-source** qui permet de configurer, gérer et déployer des applications ou des serveurs de manière automatisée. Il est utilisé pour des tâches comme l’installation de logiciels, la configuration de fichiers, la gestion d’utilisateurs, ou la mise en place de services sur des serveurs (par exemple, Linux, Windows, ou même des appareils réseau). Ansible est particulièrement apprécié pour sa **simplicité**, son absence d’agent, et sa capacité à gérer plusieurs machines à la fois.

### Pourquoi utiliser Ansible ?
- **Automatisation** : Remplace les tâches manuelles répétitives par des scripts automatisés.
- **Idempotence** : Les tâches ne modifient le système que si nécessaire, évitant les erreurs lors de multiples exécutions.
- **Simplicité** : Utilise des fichiers YAML lisibles, même pour les débutants.
- **Flexibilité** : Fonctionne avec des serveurs Linux, Windows, des conteneurs, ou des services cloud.
- **Pas d’agent** : Se connecte via SSH (pour Linux) ou WinRM (pour Windows), sans besoin d’installer un logiciel sur les machines cibles.

### Cas d’usage
- Configurer des serveurs (par exemple, installer un serveur web ou une base de données).
- Gérer des utilisateurs et leurs permissions.
- Déployer des applications (comme WordPress).
- Planifier des tâches (comme des sauvegardes via cron).
- Configurer des réseaux ou des pare-feu.

---

## Concepts Clés d’Ansible

### 1. Inventaire (Inventory)
L’**inventaire** est un fichier qui liste les machines (ou hôtes) que tu veux gérer avec Ansible. Il peut être au format INI ou YAML.

**Exemple d’inventaire** (`inventory.yml`) :
```yaml
all:
  hosts:
    server1:
      ansible_host: 192.168.1.100
      ansible_user: admin
      ansible_ssh_private_key_file: ~/.ssh/id_rsa
    server2:
      ansible_host: 192.168.1.101
      ansible_user: admin
      ansible_ssh_private_key_file: ~/.ssh/id_rsa
```

- **Explication** :
  - `all` : Groupe par défaut contenant tous les hôtes.
  - `server1`, `server2` : Noms des machines (tu choisis les noms).
  - `ansible_host` : Adresse IP ou nom de domaine de la machine.
  - `ansible_user` : Utilisateur pour la connexion SSH.
  - `ansible_ssh_private_key_file` : Chemin vers la clé SSH privée (optionnel si tu utilises un mot de passe).

### 2. Playbooks
Un **playbook** est un fichier YAML qui définit une série de tâches à exécuter sur les machines de l’inventaire. C’est le script principal d’Ansible.

**Exemple de playbook** (`setup.yml`) :
```yaml
---
- name: Configurer un serveur Linux
  hosts: server1
  become: yes  # Active sudo
  tasks:
    - name: Installer le package vim
      apt:
        name: vim
        state: present
```

- **Explication** :
  - `name` : Nom descriptif du playbook ou de la tâche.
  - `hosts` : Spécifie les machines cibles (par exemple, `server1` ou `all`).
  - `become: yes` : Exécute les tâches avec des privilèges root (via sudo).
  - `tasks` : Liste des actions à effectuer.
  - `apt` : Module pour gérer les packages sur Debian/Ubuntu.

### 3. Modules
Les **modules** sont des outils intégrés à Ansible qui effectuent des tâches spécifiques. Il en existe des centaines, comme :
- `apt` : Gérer les packages sur Debian/Ubuntu.
- `yum` : Gérer les packages sur Red Hat/CentOS.
- `user` : Créer ou gérer des utilisateurs.
- `file` : Créer ou modifier des fichiers/répertoires.
- `lineinfile` : Modifier une ligne dans un fichier.
- `service` : Gérer les services (démarrer, arrêter, redémarrer).
- `copy` : Copier des fichiers vers la machine cible.
- `template` : Générer des fichiers à partir de modèles dynamiques.

**Exemple** : Créer un utilisateur avec le module `user` :
```yaml
- name: Créer un utilisateur
  user:
    name: testuser
    shell: /bin/bash
    groups: sudo
    append: yes
```

### 4. Variables
Les **variables** permettent de rendre les playbooks flexibles en évitant de coder en dur des valeurs comme des adresses IP, des noms d’utilisateur, ou des mots de passe.

**Exemple avec des variables** :
```yaml
---
- name: Configurer un serveur
  hosts: server1
  become: yes
  vars:
    username: testuser
  tasks:
    - name: Créer un utilisateur
      user:
        name: "{{ username }}"
        shell: /bin/bash
```

- **Explication** :
  - `vars` : Définit des variables dans le playbook.
  - `{{ username }}` : Utilise la variable `username` dans la tâche.
  - Les variables peuvent aussi être stockées dans des fichiers séparés (par exemple, `group_vars/all.yml`).

### 5. Templates
Les **templates** sont des fichiers modèles (généralement au format Jinja2, avec l’extension `.j2`) qui permettent de générer des fichiers de configuration dynamiques.

**Exemple de template** (`motd.j2`) :
```plaintext
Bienvenue sur {{ ansible_hostname }} !
Ce serveur est géré par Ansible.
```

**Playbook utilisant un template** :
```yaml
- name: Configurer le message de bienvenue
  template:
    src: templates/motd.j2
    dest: /etc/motd
    mode: '0644'
```

- **Explication** : Le fichier `/etc/motd` est généré avec le nom d’hôte de la machine cible (`ansible_hostname` est une variable automatique fournie par Ansible).

### 6. Handlers
Les **handlers** sont des tâches spéciales exécutées uniquement si une autre tâche les déclenche (par exemple, redémarrer un service après un changement de configuration).

**Exemple** :
```yaml
---
- name: Configurer SSH
  hosts: server1
  become: yes
  tasks:
    - name: Changer le port SSH
      lineinfile:
        path: /etc/ssh/sshd_config
        regexp: '^Port'
        line: 'Port 2222'
      notify: Redémarrer SSH
  handlers:
    - name: Redémarrer SSH
      service:
        name: sshd
        state: restarted
```

- **Explication** : Si la tâche modifie le fichier `sshd_config`, le handler `Redémarrer SSH` est exécuté.

### 7. Rôles
Les **rôles** permettent d’organiser les playbooks en modules réutilisables. Un rôle regroupe des tâches, templates, fichiers, et variables pour une fonctionnalité spécifique (par exemple, configurer un serveur web).

**Structure d’un rôle** :
```
roles/
  webserver/
    tasks/main.yml
    templates/httpd.conf.j2
    files/static_file.txt
    vars/main.yml
```

**Exemple de playbook utilisant un rôle** :
```yaml
---
- name: Configurer un serveur web
  hosts: server1
  become: yes
  roles:
    - webserver
```

### 8. Faits (Facts)
Les **faits** sont des informations collectées automatiquement par Ansible sur les machines cibles (par exemple, le système d’exploitation, l’adresse IP, le nom d’hôte). Ils peuvent être utilisés dans les playbooks.

**Exemple** :
```yaml
- name: Afficher le nom d’hôte
  debug:
    msg: "Le nom d’hôte est {{ ansible_hostname }}"
```

---

## Guide d’Utilisation d’Ansible

### Étape 1 : Installer Ansible
Installe Ansible sur une **machine de contrôle** (ton PC ou une VM). Ansible est généralement exécuté depuis une machine Linux ou macOS.

**Sur Ubuntu/Debian** :
```bash
sudo apt update
sudo apt install ansible
```

**Vérifier l’installation** :
```bash
ansible --version
```

### Étape 2 : Configurer l’Accès SSH
Ansible se connecte aux machines cibles via SSH. Assure-toi que :
1. Tu as une clé SSH générée sur ta machine de contrôle :
   ```bash
   ssh-keygen -t rsa -b 4096
   ```
2. La clé publique est copiée sur le serveur cible :
   ```bash
   ssh-copy-id admin@192.168.1.100
   ```

### Étape 3 : Créer un Inventaire
Crée un fichier `inventory.yml` pour lister tes serveurs.

**Exemple** :
```yaml
all:
  hosts:
    server1:
      ansible_host: 192.168.1.100
      ansible_user: admin
      ansible_ssh_private_key_file: ~/.ssh/id_rsa
```

### Étape 4 : Tester la Connexion
Vérifie que Ansible peut se connecter au serveur :
```bash
ansible -i inventory.yml server1 -m ping
```

- **Résultat attendu** :
  ```plaintext
  server1 | SUCCESS => {
      "ansible_facts": {...},
      "changed": false,
      "ping": "pong"
  }
  ```

### Étape 5 : Écrire un Playbook
Crée un fichier `setup.yml` pour automatiser une tâche simple, comme installer un package.

**Exemple** :
```yaml
---
- name: Configurer un serveur
  hosts: server1
  become: yes
  tasks:
    - name: Installer vim
      apt:
        name: vim
        state: present
```

### Étape 6 : Exécuter le Playbook
Lance le playbook :
```bash
ansible-playbook -i inventory.yml setup.yml
```

- **Options utiles** :
  - `--check` : Simule l’exécution sans modifier le système.
  - `-v` : Affiche plus de détails (augmente avec `-vv` ou `-vvv`).
  - `--limit server1` : Limite l’exécution à un hôte spécifique.

### Étape 7 : Sécuriser les Données Sensibles avec Ansible Vault
Pour gérer des mots de passe ou clés sensibles, utilise **Ansible Vault**.

**Créer un fichier chiffré** :
```bash
ansible-vault create secrets.yml
```

**Exemple de contenu** (`secrets.yml`) :
```yaml
mysql_password: monmotdepasse
```

**Utiliser le fichier dans un playbook** :
```yaml
---
- name: Configurer MySQL
  hosts: server1
  become: yes
  vars_files:
    - secrets.yml
  tasks:
    - name: Installer MySQL
      apt:
        name: mysql-server
        state: present
```

**Exécuter avec Vault** :
```bash
ansible-playbook -i inventory.yml setup.yml --ask-vault-pass
```

### Étape 8 : Organiser avec des Rôles
Pour des projets complexes, utilise des rôles pour structurer ton code.

**Créer un rôle** :
```bash
ansible-galaxy init roles/webserver
```

**Exemple de tâche dans un rôle** (`roles/webserver/tasks/main.yml`) :
```yaml
- name: Installer Apache
  apt:
    name: apache2
    state: present
```

**Utiliser le rôle** :
```yaml
---
- name: Configurer un serveur web
  hosts: server1
  become: yes
  roles:
    - webserver
```

---

## Exemple Pratique : Configurer un Serveur Web

Voici un playbook complet pour installer et configurer un serveur Apache, en utilisant plusieurs concepts vus ci-dessus.

```yaml
---
- name: Configurer un serveur web
  hosts: server1
  become: yes
  vars:
    domain: example.com
  tasks:
    - name: Installer Apache
      apt:
        name: apache2
        state: present
    - name: Copier la page d’accueil
      copy:
        content: "<h1>Bienvenue sur {{ domain }} !</h1>"
        dest: /var/www/html/index.html
        mode: '0644'
    - name: Configurer le fichier de configuration Apache
      template:
        src: templates/vhost.conf.j2
        dest: /etc/apache2/sites-available/000-default.conf
        mode: '0644'
      notify: Redémarrer Apache
  handlers:
    - name: Redémarrer Apache
      service:
        name: apache2
        state: restarted
```

**Template** (`templates/vhost.conf.j2`) :
```plaintext
<VirtualHost *:80>
    ServerName {{ domain }}
    DocumentRoot /var/www/html
    <Directory /var/www/html>
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

**Exécuter** :
```bash
ansible-playbook -i inventory.yml webserver.yml
```

---

## Bonnes Pratiques

1. **Utiliser des Rôles** : Organise ton code en rôles pour les projets complexes.
2. **Sécuriser les Données** : Utilise Ansible Vault pour les mots de passe et clés.
3. **Tester en Mode Simulation** : Utilise `--check` pour vérifier les playbooks avant de les appliquer.
4. **Documenter** : Ajoute des commentaires dans tes playbooks pour expliquer chaque tâche.
5. **Versionner** : Stocke tes playbooks dans un système de contrôle de version (comme Git).
6. **Modularité** : Réutilise les rôles et templates pour éviter la duplication de code.

---

## Ressources pour Aller Plus Loin

- **Documentation officielle** : https://docs.ansible.com/
- **Tutoriels** : Cherche des tutoriels sur YouTube ou des sites comme DigitalOcean et Red Hat.
- **Modules courants** :
  - `apt`, `yum` : Gestion des packages.
  - `user`, `group` : Gestion des utilisateurs.
  - `file`, `copy`, `template` : Gestion des fichiers.
  - `service` : Gestion des services.
  - `cron` : Planification de tâches.
  - `ufw`, `iptables` : Configuration des pare-feu.
- **Communauté** : Forums comme Stack Overflow ou Reddit (r/ansible).

---

## Prochaines Étapes

1. **Installer Ansible** sur ta machine et configure l’accès SSH à un serveur de test.
2. **Créer un inventaire** avec une machine cible (par exemple, une VM Ubuntu).
3. **Écrire un playbook simple** pour installer un package ou créer un utilisateur.
4. **Expérimenter avec des templates** pour générer des fichiers de configuration.
5. **Explorer les rôles** pour organiser des tâches complexes.

Si tu veux des exemples spécifiques (par exemple, un playbook pour une tâche de ton projet) ou de l’aide pour configurer ton environnement, fais-moi signe !