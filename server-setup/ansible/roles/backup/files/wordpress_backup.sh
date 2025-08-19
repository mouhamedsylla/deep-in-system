#!/bin/bash

# Configuration
DB_NAME="wordpress_db"
DB_USER="wp_user"
DB_PASS="Password1234!"
BACKUP_DIR="/backup"
LOG_FILE="/var/log/backup.log"

# Générer le nom du fichier avec la date
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="wordpress_backup_${DATE}.tar.gz"
SQL_FILE="wordpress_db_${DATE}.sql"

# Fonction pour écrire dans le log
write_log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Début du processus de sauvegarde
write_log "=== DEBUT DE LA SAUVEGARDE ==="
write_log "Début de la sauvegarde de la base de données WordPress"

# Créer le dump de la base de données
write_log "Création du dump de la base de données..."
if mysqldump -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" > "/tmp/$SQL_FILE" 2>/dev/null; then
    write_log "Dump de la base de données créé avec succès: $SQL_FILE"
else
    write_log "ERREUR: Échec de la création du dump de la base de données"
    exit 1
fi

# Créer l'archive tar.gz
write_log "Création de l'archive tar.gz..."
if tar -czf "$BACKUP_DIR/$BACKUP_FILE" -C /tmp "$SQL_FILE" 2>/dev/null; then
    write_log "Archive créée avec succès: $BACKUP_FILE"
    
    # Supprimer le fichier SQL temporaire
    rm "/tmp/$SQL_FILE"
    write_log "Fichier temporaire supprimé"
    
    # Afficher la taille du fichier de sauvegarde
    BACKUP_SIZE=$(du -h "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
    write_log "Taille de la sauvegarde: $BACKUP_SIZE"
    
    # S'assurer que nami peut accéder au fichier
    chown nami:nami "$BACKUP_DIR/$BACKUP_FILE"
    chmod 644 "$BACKUP_DIR/$BACKUP_FILE"
    write_log "Permissions définies pour l'utilisateur FTP nami"
    
    write_log "SAUVEGARDE TERMINÉE AVEC SUCCÈS!"
    write_log "Fichier de sauvegarde: $BACKUP_DIR/$BACKUP_FILE"
    
else
    write_log "ERREUR: Échec de la création de l'archive tar.gz"
    rm "/tmp/$SQL_FILE" 2>/dev/null
    exit 1
fi

# Optionnel: Nettoyer les anciennes sauvegardes (garder seulement les 7 derniers jours)
write_log "Nettoyage des anciennes sauvegardes (plus de 7 jours)..."
find "$BACKUP_DIR" -name "wordpress_backup_*.tar.gz" -mtime +7 -delete 2>/dev/null
write_log "Nettoyage terminé"

write_log "=== FIN DE LA SAUVEGARDE ==="
echo ""