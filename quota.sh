#!/bin/bash

USER_HOME="mercia"
USER_DATA="mercia"
GROUP_DATA="mercia"

HOME_PART="/home"
DATA_PART="/data"

HOME_SOFT=$((500*1024)) # 500 MB
HOME_HARD=$((700*1024)) # 700 MB

# Limites /data en inodes
DATA_SOFT_INODE=10000
DATA_HARD_INODE=15000

quota=$(grep CONFIG_QUOTA /boot/config-$(uname -r) | head -n 1)

if [[ "$quota" == "CONFIG_QUOTA=y" ]] ; then
    echo "Quota activé"
else
    echo "Quota non activé"
    exit 1
fi


# fichier temporaire
FSTAB="/etc/fstab"

awk '
{
    if ($2 == "/home") 
    {
        if ($4 ~ /usrquota/) 
            print $0;
        else 
        {
            $4 = $4 ",usrquota";
            print $0;
        }
    } 
    else 
        print $0;
}
' "$FSTAB" > /tmp/fstab_home


awk '
{
    if ($2 == "/data") 
    {
        if ($4 ~ /usrquota/ && $4 ~ /grpquota/) 
            print $0;
        else 
        {
            $4 = $4 ",usrquota,grpquota";
            print $0;
        }
    } 
    else 
        print $0;
}
' /tmp/fstab_home > /tmp/fstab_data

sudo cp /tmp/fstab_data /etc/fstab

sudo mount -o remount "$HOME_PART" 2>/dev/null
sudo mount -o remount "$DATA_PART" 2>/dev/null

sudo quotacheck -cum "$HOME_PART" 2>/dev/null
sudo quotacheck -cugm "$DATA_PART" 2>/dev/null

sudo quotaon "$HOME_PART" 2>/dev/null
sudo quotaon "$DATA_PART" 2>/dev/null

sudo setquota -u "$USER_HOME" $HOME_SOFT $HOME_HARD 0 0 "$HOME_PART"

sudo setquota -u "$USER_DATA" 0 0 $DATA_SOFT_INODE $DATA_HARD_INODE "$DATA_PART"
sudo setquota -g "$GROUP_DATA" 0 0 $DATA_SOFT_INODE $DATA_HARD_INODE "$DATA_PART"

