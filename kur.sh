#!/bin/bash
# Tek satırla kurulum: son sürümü indirir, kurulum penceresini açar, indirdiğini siler.
# curl -fsSL https://raw.githubusercontent.com/tarikoranje-alt/windows11-kde/main/kur.sh | bash
kur() {
  local t
  t=$(mktemp -d) || return 1
  trap "rm -rf '$t'" EXIT
  echo "Windows 11 indiriliyor / Downloading Windows 11"
  curl -fL --progress-bar -o "$t/kurulum" \
    "${WIN11_ADRES:-https://github.com/tarikoranje-alt/windows11-kde/releases/latest/download/Windows11-KDE.AppImage}" ||
    { echo "İndirilemedi, internet bağlantını kontrol et. / Download failed, check your connection."; return 1; }
  echo "Kurulum penceresi açılıyor / Opening the installer"
  bash "$t/kurulum" </dev/null
}
kur
