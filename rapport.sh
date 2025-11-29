#!/bin/bash

USER_HOME="mercia"
USER_DATA="mercia"

HOME_PART="/home"
DATA_PART="/data"

ADMIN="root"
USERMAIL="mercia"

RAPPORT="/var/log/rapportquota.log"
DATE=$(date +"%Y-%m-%d %H:%M:%S")

sudo touch "$RAPPORT"
sudo chmod 666 "$RAPPORT"

# ----- QUOTA /home -----
USED_HOME=$(quota -u "$USER_HOME" | awk -v part="$HOME_PART" '$1==part {print $2}')
SOFT_HOME=$(quota -u "$USER_HOME" | awk -v part="$HOME_PART" '$1==part {print $3}')
HARD_HOME=$(quota -u "$USER_HOME" | awk -v part="$HOME_PART" '$1==part {print $4}')

echo "[$DATE] /home - Utilisation : $USED_HOME / Soft:$SOFT_HOME / Hard:$HARD_HOME blocs" >> "$RAPPORT"

ALERT=0
MESSAGE=""

if (( HARD_HOME > 0 && USED_HOME >= HARD_HOME )); then
    ALERT=1
    MESSAGE="ALERTE : $USER_HOME dépasse la limite HARD sur /home ($USED_HOME / $HARD_HOME)"
elif (( SOFT_HOME > 0 && USED_HOME >= SOFT_HOME )); then
    ALERT=1
    MESSAGE="ATTENTION : $USER_HOME dépasse la limite SOFT sur /home ($USED_HOME / $SOFT_HOME)"
fi

if (( ALERT == 1 )); then
    echo "$MESSAGE" | mail -s "Alerte Quota /home" "$ADMIN"
    echo "$MESSAGE" | mail -s "Alerte Quota /home" "$USERMAIL"
    echo "[$DATE] /home - E-mails envoyés" >> "$RAPPORT"
else
    echo "[$DATE] /home - Aucun dépassement" >> "$RAPPORT"
fi


USED_DATA=$(quota -u "$USER_DATA" | awk -v part="$DATA_PART" '$1==part {print $5}')
SOFT_DATA=$(quota -u "$USER_DATA" | awk -v part="$DATA_PART" '$1==part {print $6}')
HARD_DATA=$(quota -u "$USER_DATA" | awk -v part="$DATA_PART" '$1==part {print $7}')

echo "[$DATE] /data - Utilisation : $USED_DATA / Soft:$SOFT_DATA / Hard:$HARD_DATA inodes" >> "$RAPPORT"

ALERT=0
MESSAGE=""

if (( HARD_DATA > 0 && USED_DATA >= HARD_DATA )); then
    ALERT=1
    MESSAGE="ALERTE : $USER_DATA dépasse la limite HARD sur /data ($USED_DATA / $HARD_DATA inodes)"
    
elif (( SOFT_DATA > 0 && USED_DATA >= SOFT_DATA )); then
    ALERT=1
    MESSAGE="ATTENTION : $USER_DATA dépasse la limite SOFT sur /data ($USED_DATA / $SOFT_DATA inodes)"
fi

if (( ALERT == 1 )); then
    echo "$MESSAGE" | mail -s "Alerte Quota /data" "$ADMIN"
    echo "$MESSAGE" | mail -s "Alerte Quota /data" "$USERMAIL"
    echo "[$DATE] /data - E-mails envoyés" >> "$RAPPORT"
else
    echo "[$DATE] /data - Aucun dépassement" >> "$RAPPORT"
fi

exit 0
