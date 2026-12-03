#!/usr/bin/env bash
# Monta o .deb a partir do build do Linux.
# Uso: instaladores/linux-deb.sh <versão> <pasta do bundle> <arquivo .deb>
set -euo pipefail
versao=$1 bundle=$2 saida=$3
raiz=$(mktemp -d)
trap 'rm -rf "$raiz"' EXIT

mkdir -p "$raiz/DEBIAN" "$raiz/opt/studybuddy" "$raiz/usr/bin" \
  "$raiz/usr/share/applications" "$raiz/usr/share/icons/hicolor/256x256/apps"
cp -R "$bundle/." "$raiz/opt/studybuddy/"
ln -s /opt/studybuddy/studybuddy "$raiz/usr/bin/studybuddy"
aqui=$(dirname "$0")
cp "$aqui/studybuddy.desktop" "$raiz/usr/share/applications/xyz.gdsh.studybuddy.desktop"
cp "$aqui/../macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png" \
  "$raiz/usr/share/icons/hicolor/256x256/apps/xyz.gdsh.studybuddy.png"

cat > "$raiz/DEBIAN/control" <<CONTROLE
Package: studybuddy
Version: $versao
Section: education
Priority: optional
Architecture: amd64
Depends: libgtk-3-0 | libgtk-3-0t64
Maintainer: imgodes <52048434+imgodes@users.noreply.github.com>
Homepage: https://github.com/imgodes/StudyBuddy
Description: Organize seus estudos sem pressa e sem culpa
 Roadmap de estudos com objetivos, fontes, módulos e microtasks, planejamento
 por semana e nada que puna atraso.
CONTROLE

dpkg-deb --root-owner-group --build "$raiz" "$saida"
