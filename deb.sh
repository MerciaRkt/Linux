#!/bin/bash

DEB_SRC="/var/cache/apt/archives" # Dossier contenant les .deb
REPO_DIR="/var/www/html/replocal"   # Dépôt HTTP pour APT

sudo mkdir -p "$REPO_DIR"
sudo cp "$DEB_SRC"/*.deb "$REPO_DIR"

cd "$REPO_DIR"
dpkg-scanpackages . /dev/null | gzip -9c | sudo tee Packages.gz > /dev/null

echo " http://192.168.11.206/replocal"
