# 📄 Configuration d’un serveur FTP sécurisé (vsftpd) avec accès restreint à `/backup`

## 🎯 Objectif

Configurer un serveur FTP (`vsftpd`) pour :

* permettre à un utilisateur `nami` de se connecter via FTP,
* le faire **atterrir directement dans `/backup`**,
* restreindre son accès à **lecture seule**,
* **désactiver l’accès au shell** pour des raisons de sécurité.

---

## 🔧 Étapes de configuration

### 1. 👤 Création de l’utilisateur système `nami`

On crée l’utilisateur `nami` sans accès au shell :

```bash
sudo adduser -m -s /bin/false nami
```

Puis on lui attribue un mot de passe :

```bash
sudo passwd nami
```

On modifie ensuite son dossier personnel (`home`) pour qu’il pointe vers `/backup` :

```bash
sudo usermod -d /backup nami
```

---

### 2. 📁 Préparer le dossier `/backup` en lecture seule

```bash
sudo mkdir -p /backup

# On empêche nami d’écrire : root possède le dossier
sudo chown root:root /backup
sudo chmod 755 /backup
```

---

### 3. ⚙️ Configurer `vsftpd`

Éditer le fichier `/etc/vsftpd.conf` :

```bash
sudo nano /etc/vsftpd.conf
```

Vérifier ou ajouter les lignes suivantes :

```ini
local_enable=YES
write_enable=NO
chroot_local_user=YES

# Liste blanche des utilisateurs autorisés
userlist_enable=YES
userlist_file=/etc/vsftpd.userlistmm
userlist_deny=NO

xferlog_enable=YES
```

> ⚠️ Note : `write_enable=NO` empêche **tous** les utilisateurs d’écrire. Si tu veux permettre l’écriture à d'autres utilisateurs, tu peux gérer les droits par utilisateur avec un `chroot_list`.

---

### 4. 📜 Ajouter l’utilisateur dans la liste autorisée

```bash
echo "nami" | sudo tee -a /etc/vsftpd.userlist
```

---

### 5. 🐚 Ajouter `/bin/false` dans les shells autorisés

Si `/bin/false` n’est pas dans `/etc/shells`, il faut l’ajouter :

```bash
echo "/bin/false" | sudo tee -a /etc/shells
```

---

### 6. 🔄 Redémarrer le service FTP

```bash
sudo systemctl restart vsftpd
```

---

## ✅ Résultat

L’utilisateur `nami` peut :

* se connecter via FTP (avec FileZilla, `ftp`, etc.),
* accéder uniquement au contenu de `/backup`,
* lire les fichiers mais **ne pas en créer, modifier ou supprimer**,
* **n’a aucun accès shell** au système.

---

## 📁 Arborescence et droits

```
/backup           → root:root, 755 (nami ne peut pas écrire)
```